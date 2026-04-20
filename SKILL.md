---
name: repo-reel
description: |
  Make a 25-second vertical social-video trailer from a GitHub repo. Use when: (1) a user provides a GitHub URL or `owner/name` and asks for a trailer, reel, promo, teaser, or social video; (2) someone says "make a video for this repo", "promote my repo", "trailer for X", "RepoReel for X"; (3) a maintainer wants shareable launch content for their project. The output is an MP4 with music + SFX ready to post on X, LinkedIn, Instagram, TikTok. This skill never calls an LLM API — the agent (you) does all creative work locally and HyperFrames renders to MP4.
---

# RepoReel

Turn any GitHub repo into a 25-second vertical (1080×1920) social trailer — with music, SFX, the repo's own logo, and a typed-in code snippet from the README. Deterministic local rendering via HyperFrames. Zero API keys.

You, the agent, own the creative work: detect the theme, extract the hook from the README, pick a palette that matches the repo's vibe, adapt the 7-beat template. The skill gives you the structure, the rules, and three opinionated theme presets so you don't start from a blank canvas.

## Inputs you accept

- A full GitHub URL: `https://github.com/owner/name`
- A slug: `owner/name`
- A local repo path — resolve to its origin via `git remote get-url origin`

## Workflow (7 steps, each gates the next)

### Step 0: One-time audio fetch (per clone)

**Read:** [references/audio.md](references/audio.md)

If `template/assets/music/warm.mp3` doesn't exist, run once:

```bash
bash scripts/fetch-audio.sh
```

This downloads 3 music tracks + 4 SFX. Idempotent — re-running is a no-op when files already exist. **Skip this step if audio is already fetched.**

### Step 1: Fetch repo data

**Read:** [references/step-1-fetch.md](references/step-1-fetch.md)

Run `scripts/fetch-repo.sh <owner/name>`. It calls `gh` and writes `data/repo.json`, `data/repo.js`, `data/code.json`, `data/code.js`. Downloads contributor avatars to `data/avatars/`, and the repo's OG image + README logo to `data/assets/`.

**Gate:** `data/repo.json` exists with `name`, `nameWithOwner`, and `stargazerCount`. `data/code.json` exists (may have null fields if README has no code block).

### Step 2: Detect theme and write visual identity

**Read:** [references/themes.md](references/themes.md) first (3 themes: cli / web / ml).
**Then:** [references/step-2-design.md](references/step-2-design.md) for fine-tuning.

Run the theme decision tree against `data/repo.json` (topics + primary language + README). Copy `references/theme-presets/{theme-id}.js` verbatim into `data/design.js`. Customize individual hexes only if the repo has strong brand colors (e.g. eye-dropper the logo → override `accent`).

**Gate:** `data/design.js` is overwritten with theme preset + any tweaks. Contains a `theme` and a `music` field.

### Step 3: Extract the 3 "what it does" bullets

**Read:** [references/step-3-bullets.md](references/step-3-bullets.md)

Read `repo.json.readmeExcerpt` and write 3 punchy bullets (≤6 words each) to `data/bullets.js`.

**Gate:** `data/bullets.js` contains exactly 3 strings.

### Step 4: Build compositions

**Read:** [references/step-4-build.md](references/step-4-build.md)
**Also read:** the `hyperframes` skill (load it — every rule matters).

Copy `template/` files into the project root. The 7 beats are data-driven — usually no per-file edits needed. Customize a beat only if the repo has an edge case (e.g. 0 stars, very long name, no code block).

Beat ordering is theme-dependent (see `themes.md`). The default order in `index.html` is: cold-open → stars → what-it-does → code-scroll → contributors → languages → cta. CLI theme may reorder (pitch before stars); ML theme may drop code-scroll if no code found. If `data/code.json.code` is null, **remove the code-scroll beat block** from `index.html` and re-time the rest.

**Gate:** `index.html` and all `compositions/*.html` files exist. `npx hyperframes lint` passes.

### Step 5: Preview

**Read:** [references/step-5-preview.md](references/step-5-preview.md)

Run `npx hyperframes preview`. Watch once. Hand the URL to the user and wait for approval.

**Gate:** User approves ("render it" / "ship it" / "looks good").

### Step 6: Render & hand off

**Read:** [references/step-6-render.md](references/step-6-render.md)

`npx hyperframes render --quality high` → `renders/*.mp4`. Print a share caption that includes the music attribution (CC-BY Kevin MacLeod — pulled automatically from `template/assets/music/LICENSE.md`).

**Gate:** MP4 exists. Caption printed.

## The 7 beats

| # | Composition           | Start | Dur  | Data source                                          |
|---|-----------------------|-------|------|------------------------------------------------------|
| 1 | `cold-open.html`      | 0.00  | 3.0  | logo/OG image + name + description + primaryLanguage |
| 2 | `stars.html`          | 3.00  | 3.0  | `stargazerCount`, `forkCount`                        |
| 3 | `what-it-does.html`   | 6.00  | 5.0  | `data/bullets.js`                                    |
| 4 | `code-scroll.html`    | 11.00 | 5.0  | `data/code.js` — first fenced block from README      |
| 5 | `contributors.html`   | 16.00 | 3.0  | Top 5 contributor avatars                            |
| 6 | `languages.html`      | 19.00 | 3.0  | Language breakdown                                   |
| 7 | `cta.html`            | 22.00 | 3.0  | `nameWithOwner` + `latestRelease.tagName`            |

Total: 25.0s. Vertical 1080×1920. Track 1: visuals. Track 2: music (25s). Track 3: SFX hits (whoosh × 7, pop × 3, tick, chime).

## Themes at a glance

| Theme | Accent          | Music     | Mood                                   |
|-------|-----------------|-----------|----------------------------------------|
| `cli` | matrix green    | tense     | Terminal grain, mono display, sharp cuts. |
| `web` | editorial coral | warm      | Soft gradient, serif italic display, float motion. |
| `ml`  | electric cyan   | playful   | Deep indigo, geometric sans, orbital particles. |

See [references/themes.md](references/themes.md) for full palettes and beat ordering per theme.

## Reference files

| File | When to read |
|---|---|
| [references/audio.md](references/audio.md)            | Step 0 — fetching audio + SFX timing map                 |
| [references/step-1-fetch.md](references/step-1-fetch.md)   | Step 1 — fetching repo data via `gh`                     |
| [references/themes.md](references/themes.md)          | Step 2 — theme decision tree + palettes                  |
| [references/step-2-design.md](references/step-2-design.md) | Step 2 — theme detection, preset copy, fine-tune         |
| [references/step-3-bullets.md](references/step-3-bullets.md) | Step 3 — writing 3 bullets from the README               |
| [references/step-4-build.md](references/step-4-build.md)   | Step 4 — per-beat build rules, edge cases, beat ordering |
| [references/step-5-preview.md](references/step-5-preview.md) | Step 5 — previewing and iterating                        |
| [references/step-6-render.md](references/step-6-render.md) | Step 6 — rendering and writing the share caption         |

## Common failure modes (avoid)

- **Using generic colors.** Copy the theme preset first. Then customize. Never ship the default `#3b82f6` / `#0a0a0a`.
- **Paraphrasing the README.** Beat 3 bullets should feel like the repo's own voice. Pull verbs from the README itself.
- **Shipping a silent video.** Run `bash scripts/fetch-audio.sh` in Step 0. Silent reels die on muted social feeds.
- **Rendering before preview approval.** Render is the expensive step. Always preview first.
- **Leaving the code-scroll beat in with null code.** If `data/code.json.code` is null, remove the code-scroll block from `index.html` and re-time the rest (contributors → 11, languages → 14, cta → 17, master duration → 20).
- **Skipping `gh` auth.** If `gh auth status` fails, tell the user to run `gh auth login` before Step 1.
