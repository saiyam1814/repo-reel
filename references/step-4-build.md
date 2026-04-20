# Step 4: Build compositions

## What you're copying

The `template/` directory is the starting point. Copy these files into the project root so HyperFrames can find them:

```bash
cp template/index.html ./
cp -R template/compositions ./
cp -R template/data ./          # merges with the data/ dir fetch-repo already created
cp -R template/assets ./ 2>/dev/null || mkdir -p assets
```

**Order matters:** `template/data/` has the placeholder `design.js` and `bullets.js`. Don't let it overwrite `repo.json`/`repo.js` that fetch-repo.sh wrote. The commands above preserve files because `cp -R` merges. If in doubt, copy file-by-file.

Then confirm your own Step 2 `design.js` and Step 3 `bullets.js` are in place under `./data/`.

## What the templates already do

Each composition:

- Reads `window.__REPO__`, `window.__DESIGN__`, `window.__BULLETS__`
- Wires colors via CSS custom properties
- Populates text/avatars from data at runtime

You should **only need to touch individual beat files** if the user asks for a specific tweak, or if a repo's data has an edge case (e.g. 0 stars, no contributors, no release).

## Common tweaks

### Repo has 0 stars (new project)

Open `compositions/stars.html`. Replace `"STARS"` label with `"DAY 1"` and the count with a static string. Or skip the beat entirely by removing the `<div id="c-stars">` block in `index.html` and re-timing the rest.

### No `latestRelease`

`cta.html` already handles this — the release chip only renders if `R.latestRelease.tagName` exists. No change needed.

### Fewer than 5 contributors

`contributors.html` hides empty slots. No change needed. But if there's only 1 contributor, consider swapping the title from `"BUILT BY"` to `"MAINTAINED BY"` for tone.

### Very long repo name (>16 chars)

`cold-open.html` uses `word-break: break-word` on a 180px font size. Names like `deep-learning-transformers-pytorch` will wrap ugly. Reduce `.co-name font-size` to 120px in that file's CSS.

### README has a killer one-liner you want to quote

Consider turning Beat 3 from 3 bullets into a single big pull-quote. Edit `what-it-does.html`: reduce the `.wi-stack` to one `.wi-row`, increase `.wi-text` to 120px, center it.

## Orientation

The template is vertical (1080×1920). For landscape:

```bash
# In index.html and every compositions/*.html, change:
#   data-width="1080"  →  data-width="1920"
#   data-height="1920" →  data-height="1080"
# And in the root CSS of each composition, swap width/height too.
```

Then re-check layouts — some (stars counter, languages stack) will need spacing adjustments.

## Audio is already wired

Music + SFX are pre-wired in `index.html` (see [audio.md](audio.md)). You control which track plays via `window.__DESIGN__.music` = `"warm"` | `"tense"` | `"playful"` — set in Step 2 when you copied the theme preset. The music `src` auto-swaps at runtime.

**If audio files are missing** on first run: `bash scripts/fetch-audio.sh`.

## Code-scroll beat: remove if no code

Check `data/code.json`:

- `{ "language": "...", "code": "..." }` → keep the code-scroll beat.
- `{ "language": null, "code": null }` → **remove the code-scroll block** from `index.html` and re-time:
  - Delete the `<div id="c-code-scroll" ...>` block.
  - Shift contributors from `data-start="16"` to `data-start="11"`.
  - Shift languages from `data-start="19"` to `data-start="14"`.
  - Shift cta from `data-start="22"` to `data-start="17"`.
  - Change master `data-duration="25"` to `data-duration="20"`.
  - Update `#a-music data-duration="25"` → `"20"`.
  - Delete `sfx-whoosh-code` tag, shift the trailing whoosh/chime tags by -5s.

## Validate the build

```bash
npx hyperframes lint
```

Lint should pass with zero errors. Common issues:

- **`data-duration` missing** on a `<div>` with `data-composition-id`.
- **`data-track-index` missing** on a timed element.
- **`data-start` outside the master duration** — the master is 20s; nothing should start at >= 20.

Fix errors before proceeding to Step 5.

## Gate

- `index.html` exists at project root.
- `compositions/` has all 6 beat files.
- `data/design.js` and `data/bullets.js` reflect Step 2 and 3 decisions (not the template placeholders).
- `npx hyperframes lint` exits 0.
