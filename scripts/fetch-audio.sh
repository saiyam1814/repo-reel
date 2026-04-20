#!/usr/bin/env bash
# fetch-audio.sh — download royalty-free music + SFX for RepoReel.
# Usage:  bash scripts/fetch-audio.sh
# Sources: Internet Archive (Kevin MacLeod, CC-BY 3.0) for music,
#          github.com/rse/soundfx (MIT repo, CC-0 / CC-BY 3.0 per-file) for SFX.
# Idempotent: already-downloaded files are skipped.
# Binary audio is .gitignored — run this on each fresh clone.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MUSIC_DIR="$ROOT/template/assets/music"
SFX_DIR="$ROOT/template/assets/sfx"
mkdir -p "$MUSIC_DIR" "$SFX_DIR"

if ! command -v curl >/dev/null 2>&1; then
  echo "Error: curl is required" >&2
  exit 1
fi

UA="Mozilla/5.0 (repo-reel fetch-audio)"

# Download with fallback list: tries each URL until one yields a non-empty file.
# Args: out_path  url1  [url2 ...]
fetch() {
  local out="$1"; shift
  if [ -s "$out" ]; then
    echo "  skip (exists): $(basename "$out") — $(stat -f%z "$out" 2>/dev/null || stat -c%s "$out") bytes"
    return 0
  fi
  local tmp="${out}.part"
  local url
  for url in "$@"; do
    echo "  GET $url"
    if curl -fsSL -A "$UA" --connect-timeout 15 --max-time 120 -o "$tmp" "$url" 2>/dev/null; then
      if [ -s "$tmp" ]; then
        mv "$tmp" "$out"
        echo "  ok:  $(basename "$out") — $(stat -f%z "$out" 2>/dev/null || stat -c%s "$out") bytes"
        return 0
      fi
    fi
    rm -f "$tmp"
  done
  echo "  FAIL: $(basename "$out") — every URL failed" >&2
  return 1
}

echo "▸ Music (3 tracks) → $MUSIC_DIR"

# warm.mp3 — gentle, uplifting (default for web / design / creative tools)
# Kevin MacLeod, "Majestic Hills" (Aspiring, 2014), CC-BY 3.0
fetch "$MUSIC_DIR/warm.mp3" \
  "https://archive.org/download/Kevin-Macleod_Aspiring_2014_FullAlbum/Aspiring/Kevin%20MacLeod%20-%2006%20-%20Majestic%20Hills.mp3" \
  "https://archive.org/download/Kevin-Macleod_Aspiring_2014_FullAlbum/Aspiring/Kevin%20MacLeod%20-%2003%20-%20Eternal%20Hope.mp3" \
  "https://archive.org/download/kevin-macleod-mf/Kevin%20MacLeod%20-%20Move%20Forward.mp3"

# tense.mp3 — tight, driving (default for CLI / systems / security tools)
# Kevin MacLeod, "Exhilarate" (Exhilarate, 2014), CC-BY 3.0
fetch "$MUSIC_DIR/tense.mp3" \
  "https://archive.org/download/Kevin-MacLeod_Exhilarate_2014_FullAlbum/Exhilarate/Kevin%20MacLeod%20-%2006%20-%20Exhilarate.mp3" \
  "https://archive.org/download/Kevin-MacLeod_Exhilarate_2014_FullAlbum/Exhilarate/Kevin%20MacLeod%20-%2010%20-%20Pulse.mp3" \
  "https://archive.org/download/Kevin-MacLeod_Exhilarate_2014_FullAlbum/Exhilarate/Kevin%20MacLeod%20-%2013%20-%20Tech%20Talk.mp3"

# playful.mp3 — upbeat, energetic (default for ML / games / anything fun)
# Kevin MacLeod, "Chipper Doodle" (Light Electronic, 2014), CC-BY 3.0
fetch "$MUSIC_DIR/playful.mp3" \
  "https://archive.org/download/Kevin-MacLeod_Light-Electronic_2014_FullAlbum/Light%20Electronic/Kevin%20MacLeod%20-%2001%20-%20Chipper%20Doodle.mp3" \
  "https://archive.org/download/Kevin-MacLeod_Light-Electronic_2014_FullAlbum/Light%20Electronic/Kevin%20MacLeod%20-%2003%20-%20Electrodoodle.mp3" \
  "https://archive.org/download/Kevin-MacLeod_Light-Electronic_2014_FullAlbum/Light%20Electronic/Kevin%20MacLeod%20-%2006%20-%20New%20Friendly.mp3"

echo ""
echo "▸ SFX (4 effects) → $SFX_DIR"

# All SFX from rse/soundfx on GitHub (MIT wrapper, original audio CC-0 or CC-BY 3.0).
# The mp3s we chose below are all CC-0 (public domain) per soundfx.d/*.txt metadata.
SFX_BASE="https://raw.githubusercontent.com/rse/soundfx/master/soundfx.d"

# whoosh.mp3 — beat transitions (CC-0, freesound.org/s/425696)
fetch "$SFX_DIR/whoosh.mp3" \
  "$SFX_BASE/whoosh2.mp3" \
  "$SFX_BASE/whoosh3.mp3" \
  "$SFX_BASE/whoosh4.mp3"

# tick.mp3 — counter tick in stars beat (CC-0, freesound.org/s/185611)
fetch "$SFX_DIR/tick.mp3" \
  "$SFX_BASE/click3.mp3" \
  "$SFX_BASE/click4.mp3" \
  "$SFX_BASE/click6.mp3"

# chime.mp3 — CTA land (CC-0, freesound.org/s/161316)
fetch "$SFX_DIR/chime.mp3" \
  "$SFX_BASE/chime1.mp3" \
  "$SFX_BASE/chime2.mp3"

# pop.mp3 — bullet dot pop (CC-0, freesound.org/s/323420)
fetch "$SFX_DIR/pop.mp3" \
  "$SFX_BASE/slide1.mp3" \
  "$SFX_BASE/slide4.mp3" \
  "$SFX_BASE/slide5.mp3"

echo ""
echo "✓ Done. Final sizes:"
for f in "$MUSIC_DIR"/*.mp3 "$SFX_DIR"/*.mp3; do
  [ -s "$f" ] && printf "    %-40s  %s bytes\n" "${f#$ROOT/}" "$(stat -f%z "$f" 2>/dev/null || stat -c%s "$f")"
done

echo ""
echo "License notes: see template/assets/music/LICENSE.md"
echo "If any track feels too long, trim in a composition or use <audio> start/end offsets."
