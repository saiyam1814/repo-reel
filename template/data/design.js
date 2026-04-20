// design.js — visual + audio identity for this RepoReel.
// FIRST try a theme preset: copy references/theme-presets/{cli,web,ml}.js into this file.
// Then customize individual hexes if the repo has strong brand colors.
// The `music` field picks a bundled background track — see references/audio.md
// for the mapping and heuristic.
// The agent writes this file in Step 2. See references/themes.md for theme details.
//
// This is the DEFAULT (dark canvas, TypeScript blue, warm music). Agent should overwrite.
window.__DESIGN__ = {
  bg:          "#0a0a0a",   // canvas background
  surface:     "#141414",   // secondary surface (cards, chips)
  accent:      "#3178c6",   // primary accent — language color or brand
  accent2:     "#f1e05a",   // secondary accent for highlights
  text:        "#f5f5f5",   // primary text
  muted:       "#9a9a9a",   // secondary text
  displayFont: "'Outfit', Inter, system-ui, sans-serif",
  bodyFont:    "Inter, system-ui, sans-serif",
  monoFont:    "'JetBrains Mono', ui-monospace, monospace",
  music:       "warm",      // "warm" | "tense" | "playful" — see references/audio.md
};
