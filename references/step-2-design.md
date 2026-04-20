# Step 2: Pick a visual identity (write data/design.js)

The template ships with a dark-canvas default. **Do not ship that default.** Every RepoReel must reflect the repo's own vibe — this is the "Visual Identity Gate" from the `hyperframes` skill. Generic `#3b82f6` is a red flag that you skipped this step.

You don't start from a blank canvas anymore: **themes give you a sensible baseline**. Run the theme decision tree first, copy the preset into `data/design.js`, then customize individual hexes only if the repo has strong brand colors. See [themes.md](themes.md) for palette, font pair, beat ordering, and signature motion rules per theme.

## Decide these 7 things

1. **Canvas**: light or dark?
2. **Background hex** (`bg`).
3. **Surface hex** (`surface`) — cards, chips. Slightly offset from bg.
4. **Accent hex** (`accent`) — the hero color.
5. **Secondary accent** (`accent2`) — used sparingly.
6. **Text hex** (`text`) — high contrast vs. bg.
7. **Muted hex** (`muted`) — secondary text, ~60% contrast.

## How to pick

### Step 2a: Detect theme

**First action.** Run the decision tree below against `data/repo.json`. Stop at the first hit — this resolves the repo to one of `cli`, `web`, `ml`.

```
if topics contain ml keywords                                              → ml
else if primary language is Python or Jupyter Notebook                     → ml
else if topics contain cli keywords                                        → cli
else if primary language in {Rust, Go, C, C++, Zig}                        → cli
else if README first 500 chars contains "npx", "brew install",
        "cargo install", or "go install"                                   → cli
else if topics contain web keywords                                        → web
else if primary language in {TypeScript, JavaScript, HTML, CSS, Svelte, Vue} → web
else                                                                       → web  (default)
```

Keyword lists live in [themes.md](themes.md). Priority is `ml > cli > web` because ML repos frequently ship TypeScript tooling and publish CLIs.

Once resolved, **copy `references/theme-presets/{theme-id}.js` verbatim into `data/design.js`**. That preset sets `bg`, `surface`, `accent`, `accent2`, `text`, `muted`, the three font families, a `music` choice, and a `theme` tag the compositions read to toggle signature treatments (grain for cli, gradient for web, particles for ml).

**Then** — and only then — customize individual hexes if the repo has strong brand colors. An eyedropper hit on the logo overrides `accent`. A brand color in `primaryLanguage.color` can replace `accent2`. Don't change the font pair or music unless you're overriding the theme on purpose.

### Step 2b: Fine-tune with repo signals

If the theme preset already fits, skip this. Otherwise, work through this list in order — stop when you hit a signal:

| Signal | Action |
|---|---|
| Repo has a logo/OG image in its README | Eye-dropper the logo. Use the dominant color as `accent`. |
| Repo's topics include a known framework with a brand color (react, svelte, tailwind, vue, rust, etc.) | Use that brand's canonical color. |
| `primaryLanguage.color` is not generic gray | Use it as `accent`. |
| None of the above | Pick a palette from the vibe of `description` + `topics` (security → dark + neon green; design tools → light + saturated coral; ML → deep indigo + electric violet). |

## Example palettes (reference, not copy-paste)

**Rust system tool (dark, warm)**
```
bg: #0e0b08, surface: #1a140e, accent: #dea584, accent2: #f0a05a,
text: #f4ead8, muted: #8a7860
```

**React/JS library (light, playful)**
```
bg: #fdfcfa, surface: #ffffff, accent: #f1e05a, accent2: #61dafb,
text: #0a0a0a, muted: #6a6a6a
```

**AI/ML (dark, electric)**
```
bg: #07070b, surface: #11111a, accent: #8b5cf6, accent2: #22d3ee,
text: #f1f5f9, muted: #94a3b8
```

## Pick a font pair

Match the repo's tone:

| Vibe | Display font | Body font |
|---|---|---|
| Technical / systems | **JetBrains Mono** or **IBM Plex Mono** | Inter |
| Modern product | **Space Grotesk** | Inter |
| Editorial / serious | **Instrument Serif** | Inter |
| Playful | **Fraunces** or **Archivo** | Inter |

Add the chosen font family to the Google Fonts link in `index.html` if it isn't already there (Inter, Space Grotesk, and JetBrains Mono ship preloaded).

## Write data/design.js

Replace the placeholder file with your picks:

```js
window.__DESIGN__ = {
  bg:          "#...",
  surface:     "#...",
  accent:      "#...",
  accent2:     "#...",
  text:        "#...",
  muted:       "#...",
  displayFont: "'Space Grotesk', Inter, system-ui, sans-serif",
  bodyFont:    "Inter, system-ui, sans-serif",
  monoFont:    "'JetBrains Mono', ui-monospace, monospace",
};
```

## What NOT to do

- **Don't** default to `#3b82f6` / `#0a0a0a` / Inter for every repo. That's the template default; the whole point is to move off it.
- **Don't** pick two accent colors that clash (red + green, unless it's a Christmas-themed repo — which we've never seen).
- **Don't** pick text/bg with contrast ratio under 4.5:1. Run the numbers in your head.
- **Don't** write a DESIGN.md in addition to design.js — one source of truth.

## Gate

`template/data/design.js` is overwritten with repo-specific values. `bg`, `accent`, and `text` are **not** the default hexes.
