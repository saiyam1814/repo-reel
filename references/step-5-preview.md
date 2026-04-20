# Step 5: Preview

```bash
npx hyperframes preview
```

This opens a browser at `http://localhost:*` with live reload. Watch the reel end-to-end once. **Do not skip this — render is slow and redoing it because you missed something in preview is painful.**

## What to look for

Go beat by beat:

| Beat | Check |
|---|---|
| Cold open | Repo name fully readable (not clipped). Tagline doesn't overflow. Accent glow is visible but not washing out the text. |
| Stars | Counter lands on the real number, not 0. Forks line appears. Star pulses feel alive. |
| What it does | All 3 bullets visible before the beat ends. No text bleeds off-frame. Dots pop before their text. |
| Contributors | Avatars loaded (not gray circles). Correct count in subtitle. |
| Languages | 5 rows (or fewer if repo has fewer languages). Bars fill to real percentages. Colors match the language. |
| CTA | URL fully visible. Release chip appears (or is correctly absent if no release). |

## Hand off to the user

When the preview looks good, **send the user the preview URL** and ask:

> "Preview is live at `http://localhost:XXXX`. Watch it end-to-end and let me know: render as-is, or any tweaks first?"

## Iterate, don't render

If the user asks for changes, loop back to Step 4. Changes are cheap at this stage — edit the composition file, the browser auto-reloads.

Only move to Step 6 once the user explicitly approves.

## Gate

User has seen the preview and said something like "render it" / "ship it" / "looks good, render".
