#!/usr/bin/env bash
# fetch-repo.sh — pull everything a RepoReel needs from a GitHub repo.
# Usage: scripts/fetch-repo.sh <owner/name>
# Writes: data/repo.json, data/avatars/*.png, data/assets/og.png, data/assets/logo.*

set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <owner/name>  (e.g. vercel/next.js)" >&2
  exit 1
fi

SLUG="$1"
# Normalize a URL like https://github.com/owner/name → owner/name
SLUG="${SLUG#https://github.com/}"
SLUG="${SLUG#http://github.com/}"
SLUG="${SLUG%.git}"
SLUG="${SLUG%/}"

if [[ ! "$SLUG" =~ ^[^/]+/[^/]+$ ]]; then
  echo "Error: expected <owner/name>, got: $SLUG" >&2
  exit 1
fi

OWNER="${SLUG%%/*}"
NAME="${SLUG##*/}"

for bin in gh jq curl base64; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "Error: '$bin' not found on PATH" >&2
    exit 1
  fi
done

if ! gh auth status >/dev/null 2>&1; then
  echo "Error: gh is not authenticated. Run: gh auth login" >&2
  exit 1
fi

DATA_DIR="data"
AVATAR_DIR="$DATA_DIR/avatars"
ASSET_DIR="$DATA_DIR/assets"
mkdir -p "$AVATAR_DIR" "$ASSET_DIR"

# --- helpers for image discovery ---------------------------------------------

# Extract the best candidate logo URL from a markdown/HTML README blob.
# Echoes the URL on success, empty string on failure.
# Prefers URLs containing logo|banner|hero|icon|brand; falls back to first image.
# Skips shields.io/badge-style URLs.
extract_logo_url() {
  local readme="$1"
  local candidates url u lower priority picked
  # Collect candidates: <img src="..."> and ![alt](url)
  candidates="$(
    {
      printf '%s' "$readme" | grep -oiE '<img[^>]+src=("[^"]+"|'"'"'[^'"'"']+'"'"')' \
        | sed -E 's/.*src=("([^"]+)"|'"'"'([^'"'"']+)'"'"').*/\2\3/'
      printf '%s' "$readme" | grep -oE '!\[[^]]*\]\(([^) ]+)[^)]*\)' \
        | sed -E 's/!\[[^]]*\]\(([^) ]+).*/\1/'
    } 2>/dev/null || true
  )"

  picked=""
  # First pass: prefer logo|banner|hero|icon|brand in URL (skip badges)
  while IFS= read -r url; do
    [ -z "$url" ] && continue
    lower="$(printf '%s' "$url" | tr '[:upper:]' '[:lower:]')"
    case "$lower" in
      *shields.io*|*img.shields*|*badgen.net*|*badge*) continue ;;
    esac
    case "$lower" in
      *logo*|*banner*|*hero*|*icon*|*brand*)
        picked="$url"; break ;;
    esac
  done <<< "$candidates"

  # Second pass: first image that isn't a badge
  if [ -z "$picked" ]; then
    while IFS= read -r url; do
      [ -z "$url" ] && continue
      lower="$(printf '%s' "$url" | tr '[:upper:]' '[:lower:]')"
      case "$lower" in
        *shields.io*|*img.shields*|*badgen.net*|*badge*) continue ;;
      esac
      case "$lower" in
        http://*|https://*|/*|*.png|*.jpg|*.jpeg|*.svg|*.webp|*.gif)
          picked="$url"; break ;;
      esac
    done <<< "$candidates"
  fi

  printf '%s' "$picked"
}

# Resolve a (possibly relative) image URL against the repo's raw content root.
resolve_image_url() {
  local url="$1" owner="$2" name="$3"
  case "$url" in
    http://*|https://*)
      printf '%s' "$url" ;;
    //*)
      printf 'https:%s' "$url" ;;
    /*)
      # Rewrite GitHub "blob" paths to raw.githubusercontent.com
      if [[ "$url" == /"$owner"/"$name"/blob/* ]]; then
        printf 'https://raw.githubusercontent.com%s' "${url//\/blob\//\/}"
      else
        printf 'https://raw.githubusercontent.com/%s/%s/HEAD%s' "$owner" "$name" "$url"
      fi ;;
    *)
      printf 'https://raw.githubusercontent.com/%s/%s/HEAD/%s' "$owner" "$name" "$url" ;;
  esac
}

# Pick the extension for a URL. Defaults to .png if unclear.
ext_for_url() {
  local url="$1" lower
  lower="$(printf '%s' "$url" | tr '[:upper:]' '[:lower:]')"
  case "$lower" in
    *.svg*)  printf 'svg' ;;
    *.webp*) printf 'webp' ;;
    *.jpg*|*.jpeg*) printf 'jpg' ;;
    *.gif*)  printf 'gif' ;;
    *)       printf 'png' ;;
  esac
}

echo "▸ Fetching $SLUG..."

# Core repo metadata
REPO_JSON="$(gh repo view "$SLUG" --json \
  name,nameWithOwner,description,stargazerCount,forkCount,primaryLanguage,latestRelease,repositoryTopics,url,homepageUrl,owner)"

# Languages (bytes per language)
LANGS_JSON="$(gh api "repos/$SLUG/languages")"

# Top contributors — request 10, then filter out bots, keep first 5
CONTRIB_JSON="$(gh api "repos/$SLUG/contributors?per_page=10" 2>/dev/null || echo '[]')"
CONTRIB_JSON="$(printf '%s' "$CONTRIB_JSON" \
  | jq '[.[] | select(
      (.login | ascii_downcase) as $l
      | ($l | test("\\[bot\\]|-bot$|^bot-|^actions-user$|^github-actions$|^dependabot|^renovate|^snyk-bot$|^codecov-") | not)
      and (.type == "User" or .type == null)
    )] | .[0:5]')"

# Total contributor count — use pagination Link header at per_page=1.
# The "last" page number equals the total count. If no Link header (rare,
# means <=1 contributor or small repo with no pagination), fall back to length.
CONTRIBUTOR_COUNT=""
CONTRIB_HEADERS="$(gh api -i "repos/$SLUG/contributors?per_page=1&anon=1" 2>/dev/null || true)"
if [ -n "$CONTRIB_HEADERS" ]; then
  CONTRIBUTOR_COUNT="$(printf '%s' "$CONTRIB_HEADERS" \
    | grep -iE '^link: ' \
    | head -1 \
    | sed -nE 's/.*[?&]page=([0-9]+)[^>]*>; rel="last".*/\1/p')"
fi
if [ -z "$CONTRIBUTOR_COUNT" ]; then
  # Count the response body directly — single page
  BODY_COUNT="$(gh api "repos/$SLUG/contributors?per_page=100&anon=1" 2>/dev/null | jq 'length' 2>/dev/null || echo '0')"
  CONTRIBUTOR_COUNT="$BODY_COUNT"
fi

# README — decode, strip to first ~400 chars of plain text
README_RAW=""
if README_B64="$(gh api "repos/$SLUG/readme" --jq '.content' 2>/dev/null)"; then
  README_RAW="$(printf '%s' "$README_B64" | base64 -d 2>/dev/null || true)"
fi
# Strip markdown badges, images, headings markers, html tags — keep text.
README_EXCERPT="$(printf '%s' "$README_RAW" \
  | sed -E 's/!\[[^]]*\]\([^)]*\)//g' \
  | sed -E 's/\[([^]]+)\]\([^)]*\)/\1/g' \
  | sed -E 's/<[^>]+>//g' \
  | sed -E 's/^#+ *//g' \
  | tr '\n' ' ' \
  | tr -s ' ' \
  | cut -c1-800)"

# First fenced code block (```lang ... ```). Capture language + up to 600 chars.
# Python3 is the robust path (gh brings it in on macOS & most CI). Fallback to awk.
CODE_JSON='{"language":null,"code":null}'
if command -v python3 >/dev/null 2>&1; then
  CODE_JSON="$(printf '%s' "$README_RAW" | python3 -c '
import sys, json, re
raw = sys.stdin.read()
lang = None
buf = []
in_block = False
for line in raw.split("\n"):
    stripped = line.rstrip("\r")
    if not in_block:
        m = re.match(r"^```([A-Za-z0-9_+\-]*)\s*$", stripped)
        if m:
            lang = (m.group(1) or "").lower() or None
            in_block = True
            continue
    else:
        if re.match(r"^```\s*$", stripped):
            break
        buf.append(line)
code = "\n".join(buf).strip()
if not code:
    print(json.dumps({"language": None, "code": None}))
else:
    if len(code) > 600:
        code = code[:600]
    print(json.dumps({"language": lang, "code": code}))
' 2>/dev/null || echo '{"language":null,"code":null}')"
else
  CODE_JSON="$(printf '%s' "$README_RAW" | awk '
    BEGIN { lang=""; code=""; state=0 }
    state==0 && /^```[A-Za-z0-9_+\-]*[[:space:]]*$/ {
      line=$0
      sub(/^```/, "", line)
      sub(/[[:space:]]+$/, "", line)
      lang = tolower(line)
      state = 1
      next
    }
    state==1 && /^```[[:space:]]*$/ { state=2; next }
    state==1 { code = code $0 "\n" }
    END {
      sub(/^\n+/, "", code); sub(/\n+$/, "", code)
      if (length(code) > 600) { code = substr(code, 1, 600) }
      gsub(/\\/, "\\\\", code)
      gsub(/"/, "\\\"", code)
      gsub(/\n/, "\\n", code)
      gsub(/\r/, "\\r", code)
      gsub(/\t/, "\\t", code)
      if (code == "") {
        print "{\"language\":null,\"code\":null}"
      } else if (lang == "") {
        printf "{\"language\":null,\"code\":\"%s\"}\n", code
      } else {
        printf "{\"language\":\"%s\",\"code\":\"%s\"}\n", lang, code
      }
    }' 2>/dev/null || echo '{"language":null,"code":null}')"
fi
# Validate JSON; if broken for any reason, reset to null sentinel.
if ! printf '%s' "$CODE_JSON" | jq -e . >/dev/null 2>&1; then
  CODE_JSON='{"language":null,"code":null}'
fi

# Download contributor avatars (up to 5)
AVATARS=()
i=0
while IFS= read -r line; do
  login="$(printf '%s' "$line" | jq -r '.login')"
  avatar_url="$(printf '%s' "$line" | jq -r '.avatar_url')"
  [ -z "$avatar_url" ] || [ "$avatar_url" = "null" ] && continue
  out="$AVATAR_DIR/$login.png"
  if ! [ -s "$out" ]; then
    curl -sSL -o "$out" "${avatar_url}&s=256" || curl -sSL -o "$out" "${avatar_url}?s=256" || true
  fi
  if [ -s "$out" ]; then
    AVATARS+=("{\"login\":\"$login\",\"path\":\"$out\"}")
    i=$((i+1))
  fi
done < <(printf '%s' "$CONTRIB_JSON" | jq -c '.[]?' 2>/dev/null | head -5)

AVATAR_ARRAY="[$(IFS=,; echo "${AVATARS[*]:-}")]"

# --- Hero (GitHub social-preview / OG image) --------------------------------
HERO_OUT="$ASSET_DIR/og.png"
HERO_IMAGE_PATH=""
if [ ! -s "$HERO_OUT" ]; then
  if curl -sSL -f -o "$HERO_OUT" "https://opengraph.githubassets.com/1/$OWNER/$NAME" 2>/dev/null; then
    :
  else
    rm -f "$HERO_OUT" 2>/dev/null || true
  fi
fi
if [ -s "$HERO_OUT" ]; then
  HERO_IMAGE_PATH="$HERO_OUT"
fi

# --- Logo (best image from README) ------------------------------------------
LOGO_IMAGE_PATH=""
if [ -n "$README_RAW" ]; then
  LOGO_URL_RAW="$(extract_logo_url "$README_RAW" || true)"
  if [ -n "${LOGO_URL_RAW:-}" ]; then
    LOGO_URL="$(resolve_image_url "$LOGO_URL_RAW" "$OWNER" "$NAME")"
    LOGO_EXT="$(ext_for_url "$LOGO_URL")"
    LOGO_OUT="$ASSET_DIR/logo.$LOGO_EXT"
    # Clean any stale logo from previous run with different ext
    rm -f "$ASSET_DIR"/logo.png "$ASSET_DIR"/logo.svg "$ASSET_DIR"/logo.webp "$ASSET_DIR"/logo.jpg "$ASSET_DIR"/logo.gif 2>/dev/null || true
    if curl -sSL -f -A "Mozilla/5.0 repo-reel" -o "$LOGO_OUT" "$LOGO_URL" 2>/dev/null; then
      if [ -s "$LOGO_OUT" ]; then
        LOGO_IMAGE_PATH="$LOGO_OUT"
      else
        rm -f "$LOGO_OUT" 2>/dev/null || true
      fi
    else
      rm -f "$LOGO_OUT" 2>/dev/null || true
    fi
  fi
fi

# Merge everything into data/repo.json
jq -n \
  --argjson repo "$REPO_JSON" \
  --argjson langs "$LANGS_JSON" \
  --argjson contribs "$CONTRIB_JSON" \
  --argjson avatars "$AVATAR_ARRAY" \
  --arg readme "$README_EXCERPT" \
  --arg heroImage "$HERO_IMAGE_PATH" \
  --arg logoImage "$LOGO_IMAGE_PATH" \
  --arg contribCount "$CONTRIBUTOR_COUNT" \
  '{
    name:           $repo.name,
    nameWithOwner:  $repo.nameWithOwner,
    description:    ($repo.description // ""),
    url:            $repo.url,
    homepageUrl:    ($repo.homepageUrl // ""),
    stargazerCount: $repo.stargazerCount,
    forkCount:      $repo.forkCount,
    primaryLanguage: {
      name:  ($repo.primaryLanguage.name // "Code"),
      color: (
        ($repo.primaryLanguage.name // "") as $ln
        | {
            "TypeScript":"#3178c6","JavaScript":"#f1e05a","Python":"#3572A5","Go":"#00ADD8",
            "Rust":"#dea584","Java":"#b07219","Kotlin":"#A97BFF","Swift":"#F05138","Ruby":"#701516",
            "C":"#555555","C++":"#f34b7d","C#":"#178600","PHP":"#4F5D95","Shell":"#89e051",
            "HTML":"#e34c26","CSS":"#563d7c","Vue":"#41b883","Svelte":"#ff3e00","Dart":"#00B4AB",
            "Elixir":"#6e4a7e","Clojure":"#db5855","Haskell":"#5e5086","Lua":"#000080","Zig":"#ec915c",
            "Julia":"#a270ba","Scala":"#c22d40","R":"#198CE7","Solidity":"#AA6746","Nim":"#ffc200",
            "OCaml":"#3be133","Erlang":"#B83998","Objective-C":"#438eff","Perl":"#0298c3",
            "V":"#4f87c4","Crystal":"#000100","Jupyter Notebook":"#DA5B0B","MDX":"#fcb32c"
          }[$ln] // "#6b6b6b"
      )
    },
    topics: [ ($repo.repositoryTopics // [])[] | .name ],
    latestRelease: (
      if $repo.latestRelease
      then { tagName: $repo.latestRelease.tagName, name: ($repo.latestRelease.name // "") }
      else null
      end
    ),
    languages:  $langs,
    contributors: [ $contribs[]? | {login: .login, avatarUrl: .avatar_url, contributions: .contributions} ],
    contributorCount: ($contribCount | tonumber? // 0),
    avatars:    $avatars,
    readmeExcerpt: $readme,
    ownerAvatarUrl: ($repo.owner.avatarUrl // ""),
    heroImage: (if $heroImage == "" then null else $heroImage end),
    logoImage: (if $logoImage == "" then null else $logoImage end)
  }' > "$DATA_DIR/repo.json"

# Summary
STARS="$(jq -r '.stargazerCount' "$DATA_DIR/repo.json")"
LANG="$(jq -r '.primaryLanguage.name' "$DATA_DIR/repo.json")"
NCONTRIB="$(jq '.contributors | length' "$DATA_DIR/repo.json")"
NAVATARS="$(jq '.avatars | length' "$DATA_DIR/repo.json")"
HERO_OUT_REPORT="$(jq -r '.heroImage // "null"' "$DATA_DIR/repo.json")"
LOGO_OUT_REPORT="$(jq -r '.logoImage // "null"' "$DATA_DIR/repo.json")"

# Also emit data/repo.js so compositions can load it via <script> (Puppeteer-friendly, no fetch/CORS)
{
  printf 'window.__REPO__ = '
  cat "$DATA_DIR/repo.json"
  printf ';\n'
} > "$DATA_DIR/repo.js"

# Write data/code.json + data/code.js (first fenced code block from README).
printf '%s\n' "$CODE_JSON" | jq '.' > "$DATA_DIR/code.json"
{
  printf 'window.__CODE__ = '
  cat "$DATA_DIR/code.json"
  printf ';\n'
} > "$DATA_DIR/code.js"

CODE_LANG_REPORT="$(jq -r '.language // "null"' "$DATA_DIR/code.json")"
CODE_LEN_REPORT="$(jq -r '(.code // "") | length' "$DATA_DIR/code.json")"

# Auto-generate default data/bullets.js from description (agent path overwrites this in Step 3).
# Heuristic: split description on ". " / " — " / " | ". Take up to 3 parts. Fall back to 1 bullet.
DESC="$(jq -r '.description // ""' "$DATA_DIR/repo.json")"
if [ -n "$DESC" ]; then
  BULLETS_JS="$(python3 -c '
import sys, json, re
desc = sys.stdin.read().strip()
if not desc:
    print("window.__BULLETS__ = [];")
    sys.exit(0)
parts = re.split(r"\.\s+|\s+—\s+|\s+\|\s+|\s+·\s+", desc)
parts = [p.strip().rstrip(".") for p in parts if p.strip()]
parts = [p for p in parts if 2 <= len(p.split()) <= 10][:3]
if not parts:
    parts = [desc.rstrip(".")]
print("window.__BULLETS__ = " + json.dumps(parts) + ";")
' <<< "$DESC" 2>/dev/null || echo "window.__BULLETS__ = [\"$DESC\"];")"
  printf '%s\n' "$BULLETS_JS" > "$DATA_DIR/bullets.js"
fi

# Auto-pick theme preset via decision tree, copy into data/design.js.
# Writes if design.js is missing OR if it's still the unmodified template placeholder.
IS_PLACEHOLDER=0
if [ ! -s "$DATA_DIR/design.js" ]; then
  IS_PLACEHOLDER=1
elif grep -q 'DEFAULT (dark canvas, TypeScript blue, warm music)' "$DATA_DIR/design.js" 2>/dev/null; then
  IS_PLACEHOLDER=1
fi
if [ "$IS_PLACEHOLDER" = "1" ]; then
  THEME="web"  # default
  TOPICS_LC="$(jq -r '(.topics // []) | map(ascii_downcase) | join(",")' "$DATA_DIR/repo.json")"
  LANG_NAME="$(jq -r '.primaryLanguage.name // ""' "$DATA_DIR/repo.json")"
  README_HEAD_LC="$(printf '%s' "$README_EXCERPT" | tr '[:upper:]' '[:lower:]' | cut -c1-500)"
  # Priority: ml > cli > web
  # ML: require specific ML topics (not just "ai" — too ambiguous with "built for agents")
  if printf ',%s,' "$TOPICS_LC" | grep -qE ',(ml|machine-learning|deep-learning|llm|transformer|neural|pytorch|tensorflow|diffusion|stable-diffusion|rag|embeddings),'; then
    THEME="ml"
  elif [ "$LANG_NAME" = "Jupyter Notebook" ]; then
    THEME="ml"
  elif printf ',%s,' "$TOPICS_LC" | grep -qE ',(cli|terminal|command-line|shell|tool|devops|kernel|systems),'; then
    THEME="cli"
  elif printf ',%s,' "$TOPICS_LC" | grep -qE ',(framework|library|video|animation|rendering|web|frontend|ui|component|design-system),'; then
    # Web signal wins even if lang is Rust/Go — e.g. a Rust-backed web framework.
    THEME="web"
  elif printf '%s' "$LANG_NAME" | grep -qE '^(Rust|Go|C|C\+\+|Zig)$'; then
    THEME="cli"
  elif printf '%s' "$README_HEAD_LC" | grep -qE '(brew install|cargo install|go install|apt install)'; then
    THEME="cli"
  fi

  # Find the preset file. Works whether script is run from project root or via absolute path.
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  PRESET_FILE="$SCRIPT_DIR/../references/theme-presets/$THEME.js"
  if [ -f "$PRESET_FILE" ]; then
    cp "$PRESET_FILE" "$DATA_DIR/design.js"
    echo "  theme:        $THEME (auto)"
  fi
fi

echo "✓ Wrote $DATA_DIR/repo.json + $DATA_DIR/repo.js"
echo "  repo:         $SLUG"
echo "  stars:        $STARS"
echo "  primary lang: $LANG"
TOTAL_CONTRIB_REPORT="$(jq -r '.contributorCount' "$DATA_DIR/repo.json")"
echo "  contributors: $NCONTRIB displayed / $TOTAL_CONTRIB_REPORT total (avatars downloaded: $NAVATARS)"
echo "  readme chars: ${#README_EXCERPT}"
echo "  hero image:   $HERO_OUT_REPORT"
echo "  logo image:   $LOGO_OUT_REPORT"
echo "  code block:   lang=$CODE_LANG_REPORT, ${CODE_LEN_REPORT} chars"
