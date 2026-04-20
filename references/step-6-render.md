# Step 6: Render & hand off

## Render

```bash
npx hyperframes render --quality high
```

Default output: `renders/repo-reel.mp4` (1080×1920, 30fps).

- First render takes ~2–4 minutes depending on the machine. Subsequent renders cache.
- For quick iteration use `--quality draft`.
- For video-heavy compositions add `--workers 1` (sequential capture is more stable).

## Verify the output

Open the MP4, check:

- File size is reasonable (typically 3–10 MB for 20s at 1080×1920).
- First frame isn't black.
- Audio track (if you added music) plays and isn't clipped.

If the first frame is black, it usually means the capture started before the first composition mounted — increase the initial wait via `--start-delay 0.3` on the render command (or investigate the engine logs).

## Print the share caption

Print something the user can paste into a social post. Use the repo's actual tagline — never make up claims about it. **Include the music attribution** (CC-BY requires it).

Template:

> **{NAME} in 25 seconds.** {DESCRIPTION}
>
> ⭐ {URL}
>
> _Made with [HyperFrames](https://github.com/heygen-com/hyperframes) via `/repo-reel`. Music: "{TRACK_NAME}" by Kevin MacLeod (incompetech.com) — CC-BY 3.0._

`{TRACK_NAME}` maps to:

- `warm`    → "Majestic Hills"
- `tense`   → "Exhilarate"
- `playful` → "Chipper Doodle"

Example (HyperFrames itself, warm theme):

> **HyperFrames in 25 seconds.** Write HTML. Render video. Built for agents.
>
> ⭐ github.com/heygen-com/hyperframes
>
> _Made with HyperFrames via `/repo-reel`. Music: "Majestic Hills" by Kevin MacLeod (incompetech.com) — CC-BY 3.0._

## Gate

- `renders/repo-reel.mp4` exists and is >1 MB.
- Caption is printed to the user.

## Optional: upload targets

Format is already right for:

- **X/Twitter**: native upload, vertical plays in-feed.
- **LinkedIn**: upload as a video post.
- **Instagram Reels / TikTok / YouTube Shorts**: direct upload.

No conversion needed. Do NOT post on behalf of the user unless they explicitly ask.
