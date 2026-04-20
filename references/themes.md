# Themes

Every reel used to look the same. Themes fix that. A **theme** is a bundled set of decisions (palette baseline, font pair, beat ordering, music, signature visual treatments) that makes a `cli` reel feel visibly different from a `web` reel from frame one.

The agent picks a theme in Step 2 from a short decision tree (repo metadata only — primary language, topics, README excerpt), copies the corresponding preset into `data/design.js`, then fine-tunes individual hexes if the repo has strong brand colors.

Three themes ship today: **cli**, **web**, **ml**. More can be added by dropping a preset in `references/theme-presets/` and a detection rule below.

---

## Theme: `cli`

**Applies to:** terminal tools, system software, developer utilities shipped via `brew`/`cargo`/`go install`/`npx`.

### Detection heuristics (any one triggers)

- `primaryLanguage.name` in `{Rust, Go, C, C++, Zig}`
- `topics` intersects `{cli, terminal, command-line, shell, tool, dotfiles, tui, devtools}`
- `readmeExcerpt` (first 500 chars) contains any of: `npx `, `brew install`, `cargo install`, `go install`, `curl | sh`, `$ `, `> ` (CLI prompt glyphs in a code fence)

### Palette baseline

| Role     | Hex       | Role      |
| -------- | --------- | ------------------------- |
| bg       | `#0a0d0a` | near-black with green cast |
| surface  | `#121712` | card / chip background    |
| accent   | `#9cff4f` | matrix / phosphor green   |
| accent2  | `#ff8a3c` | warm error amber          |
| text     | `#e8edde` | high-contrast off-white   |
| muted    | `#7a8a70` | olive-muted secondary     |

### Font pair

- **Display:** `JetBrains Mono` (weight 700)
- **Body:** `Inter`
- **Mono:** `JetBrains Mono`

Mono-heavy: headlines are typeset in the mono display font, not the sans body. This is the single biggest visual cue for cli.

### Beat ordering (21.5s)

| # | Beat           | Start | Dur | Why it's here |
|---|----------------|-------|-----|---------------|
| 1 | cold-open      | 0.0   | 3.0 | sets the mono tone |
| 2 | what-it-does   | 3.0   | 5.0 | devs want the pitch fast — push bullets forward |
| 3 | code-scroll    | 8.0   | 3.5 | a literal terminal prompt scroll — signature beat |
| 4 | stars          | 11.5  | 3.0 | social proof |
| 5 | languages      | 14.5  | 3.0 | cli devs care about language breakdown |
| 6 | cta            | 17.5  | 4.0 | `brew install` / `cargo install` line, prominent |

Skipped: `contributors` (cli crowd cares more about the install line than avatars).

### Music

`tense` — low synth pulse, slight urgency. Not aggressive, just deliberate.

### Signature visual treatments

Subtle **film-grain overlay** (6% opacity, animated) across every beat gives a CRT/teletype feel without crossing into kitsch. Motion is **tight and snappy**: no eases longer than 200ms, cuts instead of crossfades. Headlines render with a **type-on cursor** (`_`) that blinks on hold. Surfaces have a 1px accent-green hairline border to evoke a terminal window frame.

---

## Theme: `web`

**Applies to:** frontend frameworks, UI component libraries, design systems, SSR/SSG tools, browser-facing products.

### Detection heuristics (any one triggers)

- `primaryLanguage.name` in `{TypeScript, JavaScript, HTML, CSS, Svelte, Vue, Astro}`
- `topics` intersects `{react, vue, svelte, framework, ssr, nextjs, nuxt, astro, ui, component, design-system, frontend, tailwind, css, storybook}`
- `readmeExcerpt` (first 500 chars) contains `npm install` or `pnpm add` or `yarn add` near a package name

### Palette baseline

| Role     | Hex       | Role                     |
| -------- | --------- | ------------------------ |
| bg       | `#fbfaf7` | warm paper white         |
| surface  | `#ffffff` | pure card white          |
| accent   | `#ff5d5b` | saturated editorial coral |
| accent2  | `#6c8cff` | periwinkle / link blue   |
| text     | `#111418` | near-black               |
| muted    | `#6b7280` | neutral slate secondary  |

### Font pair

- **Display:** `Instrument Serif` (italic for headlines — one stylistic set adds editorial character)
- **Body:** `Inter`
- **Mono:** `JetBrains Mono` (used only for package names and URLs)

### Beat ordering (22s)

| # | Beat           | Start | Dur | Why it's here |
|---|----------------|-------|-----|---------------|
| 1 | cold-open      | 0.0   | 3.0 | hero with italic serif headline |
| 2 | stars          | 3.0   | 3.0 | growth is the story for web libs |
| 3 | what-it-does   | 6.0   | 5.0 | three bullets |
| 4 | contributors   | 11.0  | 3.0 | community is a web-ecosystem flex |
| 5 | languages      | 14.0  | 3.0 | |
| 6 | cta            | 17.0  | 5.0 | slightly longer — room for `npm install` + URL |

Skipped: `code-scroll` (web libs sell on hero/demo, not terminal output).

### Music

`warm` — acoustic/airy pad with light motion. Inviting, not promotional.

### Signature visual treatments

Background is a **soft multi-stop radial gradient** (coral → periwinkle → paper) at ~12% opacity over the paper base — it reads almost white but shifts subtly as beats change. Motion uses **gentle float and ease-out-expo** (450–600ms); cards scale from 0.96 with a vertical lift. Shapes are **generously rounded** (24px radius on cards, 999px on chips). One italic serif headline per beat carries the personality; everything else is Inter.

---

## Theme: `ml`

**Applies to:** AI/ML libraries, model weights, training frameworks, LLM/diffusion tooling, data-science notebooks.

### Detection heuristics (any one triggers)

- `primaryLanguage.name` in `{Python, Jupyter Notebook}`
- `topics` intersects `{ai, ml, machine-learning, deep-learning, llm, transformer, neural, neural-network, pytorch, tensorflow, jax, diffusion, stable-diffusion, rag, agent, embeddings, vector-database, nlp, computer-vision, reinforcement-learning}`
- `description` (lowercase) contains any of: `llm`, `neural`, `transformer`, `diffusion`, `model`, `training`, `inference`

### Palette baseline

| Role     | Hex       | Role                      |
| -------- | --------- | ------------------------- |
| bg       | `#07081a` | deep indigo near-black    |
| surface  | `#10132a` | raised indigo card        |
| accent   | `#22d3ee` | electric cyan             |
| accent2  | `#c084fc` | violet / magenta highlight |
| text     | `#f1f5f9` | cool white                |
| muted    | `#8792b8` | blue-slate secondary      |

### Font pair

- **Display:** `Space Grotesk` (weight 700) with **`Instrument Serif`** reserved for the single hero word (the repo name) — the serif-in-sans contrast is the ml signature.
- **Body:** `Inter`
- **Mono:** `JetBrains Mono`

### Beat ordering (23s)

| # | Beat           | Start | Dur | Why it's here |
|---|----------------|-------|-----|---------------|
| 1 | cold-open      | 0.0   | 3.5 | serif repo name floats over particle field |
| 2 | what-it-does   | 3.5   | 5.0 | model capabilities |
| 3 | stars          | 8.5   | 3.0 | |
| 4 | contributors   | 11.5  | 3.0 | ML communities are often named-researcher driven |
| 5 | languages      | 14.5  | 3.0 | |
| 6 | cta            | 17.5  | 5.5 | `pip install` + release tag, room to breathe |

### Music

`playful` — arpeggiated synth with forward motion. Curious, not serious.

### Signature visual treatments

Background runs a **geometric particle field** — small dots connected by 1px cyan lines that drift and reconnect (evokes an attention graph / neural net without being literal). A **faint chromatic-aberration shift** (~1.5px) on headline type and a very subtle **scan-line overlay** (3% opacity, 4px stripes) push the "on-screen / in-GPU" feeling. Motion has a slight **orbital drift** on card enter — elements curve in rather than translate straight.

---

## How to decide

Run this tree top-to-bottom. Stop at the first hit.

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

**Priority rationale:** `ml > cli > web`. ML repos frequently ship TypeScript tooling and publish CLIs, so the language/topic tests must check ML signals first or you'll mis-theme `langchain` or `transformers` as web/cli.

**Keyword lists** (authoritative):

- `ml keywords` = `{ai, ml, machine-learning, deep-learning, llm, transformer, neural, neural-network, pytorch, tensorflow, jax, diffusion, stable-diffusion, rag, agent, embeddings, vector-database, nlp, computer-vision, reinforcement-learning}`
- `cli keywords` = `{cli, terminal, command-line, shell, tool, dotfiles, tui, devtools}`
- `web keywords` = `{react, vue, svelte, framework, ssr, nextjs, nuxt, astro, ui, component, design-system, frontend, tailwind, css, storybook}`

After the theme resolves, copy `references/theme-presets/{theme}.js` into `data/design.js`. Only then customize individual hexes (e.g. eyedropper the logo into `accent`) — the preset is a starting point, not a ceiling.
