# Audio — music + SFX for RepoReel

Every RepoReel has a 20-second music bed plus 8 SFX hits layered on top of the
visuals. This reference covers: (1) how to fetch the audio files, (2) how the
skill picks a music track based on theme, and (3) the SFX timing map and the
exact HTML block to paste into `template/index.html`.

---

## 1. Fetch the audio files

Binary audio is **not** committed to the repo (see `.gitignore`). On a fresh
clone, run:

```bash
bash scripts/fetch-audio.sh
```

This downloads:

```
template/assets/music/warm.mp3      (≈8.2 MB — "Majestic Hills", Kevin MacLeod)
template/assets/music/tense.mp3     (≈5.9 MB — "Exhilarate",     Kevin MacLeod)
template/assets/music/playful.mp3   (≈7.0 MB — "Chipper Doodle", Kevin MacLeod)
template/assets/sfx/whoosh.mp3      (≈38 KB  — CC-0)
template/assets/sfx/tick.mp3        (≈1.7 KB — CC-0)
template/assets/sfx/chime.mp3       (≈70 KB  — CC-0)
template/assets/sfx/pop.mp3         (≈14 KB  — CC-0)
```

The script is idempotent — re-running it is a no-op when files already exist.
Licensing and attribution live in `template/assets/music/LICENSE.md`.

---

## 2. Picking the music track

The music track is driven by `window.__DESIGN__.music`, which the agent sets
in Step 2 (design pass) based on the repo's vibe:

| Value       | File                             | When to use                                                                 |
| ----------- | -------------------------------- | --------------------------------------------------------------------------- |
| `"warm"`    | `assets/music/warm.mp3`          | Default. Web frameworks, design tools, docs, creative apps.                 |
| `"tense"`   | `assets/music/tense.mp3`         | CLI tools, systems/infra, security, anything that should feel "load-bearing". |
| `"playful"` | `assets/music/playful.mp3`       | ML/AI toys, games, bots, anything whimsical.                                |

Agents should overwrite the default in `template/data/design.js`:

```js
window.__DESIGN__ = {
  // ...
  music: "tense",  // pick one of: "warm" | "tense" | "playful"
};
```

The audio block below reads `__DESIGN__.music` at runtime and swaps the `src`.

### Rough heuristic (use in Step 2)

- Primary language is `Rust`, `Go`, `C`, `C++`, `Zig`, or topics include `cli`,
  `devops`, `security`, `kernel`, `systems` → **tense**.
- Primary language is `Python` + topics `ml`/`ai`/`game`, or `JavaScript`
  + topic `bot`/`game`, or repo name contains "fun"/"toy" → **playful**.
- Everything else, and especially `TypeScript`/`JavaScript`/`CSS` front-end
  and tooling repos → **warm**.

---

## 3. SFX timing map (default 20s timeline)

Eight SFX hits land on the exact frame boundaries of the 6-beat template:

| Time  | SFX      | Purpose                         |
| ----- | -------- | ------------------------------- |
| 0.2s  | whoosh   | Cold-open entry                 |
| 3.0s  | whoosh   | Stars beat enter                |
| 3.6s  | tick     | Start of counter animation      |
| 6.0s  | whoosh   | "What it does" bullets enter    |
| 6.3s  | pop      | Bullet 1 dot                    |
| 7.8s  | pop      | Bullet 2 dot (6.3 + 1.5)        |
| 9.0s  | pop      | Bullet 3 dot (6.3 + 2.7)        |
| 11.0s | whoosh   | Contributors enter              |
| 14.0s | whoosh   | Languages enter                 |
| 17.0s | whoosh   | CTA land (layered)              |
| 17.0s | chime    | CTA land (layered)              |

If you change a beat's timing in `index.html`, update the `data-start` on the
corresponding `<audio>` tag to match.

---

## 4. Drop-in HTML block (paste into `template/index.html`)

Add this block **inside** the `#master-root` div, just before the closing
`</div>` and before the `<script>` tag — right where the existing comment
says "Background music goes here". Tracks 2 + 3 are audio-only; they don't
collide with visuals on track 1.

```html
<!-- ──────────────────────────────────────────────────────────────
     AUDIO — music bed (track 2) + 8 SFX hits (track 3).
     Music source is picked from window.__DESIGN__.music by the
     inline script at the bottom of this block. SFX timings track
     the 6-beat structure; see references/audio.md for the map.
     ────────────────────────────────────────────────────────────── -->

<audio
  id="a-music"
  data-composition-id="music"
  data-start="0"
  data-duration="20"
  data-track-index="2"
  data-volume="0.45"
  src="assets/music/warm.mp3"
  preload="auto"
></audio>

<audio data-composition-id="sfx-whoosh-open"   data-start="0.2"  data-duration="0.8" data-track-index="3" data-volume="0.7" src="assets/sfx/whoosh.mp3" preload="auto"></audio>
<audio data-composition-id="sfx-whoosh-stars"  data-start="3.0"  data-duration="0.8" data-track-index="3" data-volume="0.7" src="assets/sfx/whoosh.mp3" preload="auto"></audio>
<audio data-composition-id="sfx-tick"          data-start="3.6"  data-duration="0.3" data-track-index="3" data-volume="0.6" src="assets/sfx/tick.mp3"   preload="auto"></audio>
<audio data-composition-id="sfx-whoosh-bullet" data-start="6.0"  data-duration="0.8" data-track-index="3" data-volume="0.7" src="assets/sfx/whoosh.mp3" preload="auto"></audio>
<audio data-composition-id="sfx-pop-1"         data-start="6.3"  data-duration="0.4" data-track-index="3" data-volume="0.6" src="assets/sfx/pop.mp3"    preload="auto"></audio>
<audio data-composition-id="sfx-pop-2"         data-start="7.8"  data-duration="0.4" data-track-index="3" data-volume="0.6" src="assets/sfx/pop.mp3"    preload="auto"></audio>
<audio data-composition-id="sfx-pop-3"         data-start="9.0"  data-duration="0.4" data-track-index="3" data-volume="0.6" src="assets/sfx/pop.mp3"    preload="auto"></audio>
<audio data-composition-id="sfx-whoosh-contr"  data-start="11.0" data-duration="0.8" data-track-index="3" data-volume="0.7" src="assets/sfx/whoosh.mp3" preload="auto"></audio>
<audio data-composition-id="sfx-whoosh-lang"   data-start="14.0" data-duration="0.8" data-track-index="3" data-volume="0.7" src="assets/sfx/whoosh.mp3" preload="auto"></audio>
<audio data-composition-id="sfx-whoosh-cta"    data-start="17.0" data-duration="0.8" data-track-index="3" data-volume="0.7" src="assets/sfx/whoosh.mp3" preload="auto"></audio>
<audio data-composition-id="sfx-chime-cta"     data-start="17.0" data-duration="1.2" data-track-index="3" data-volume="0.8" src="assets/sfx/chime.mp3"  preload="auto"></audio>

<script>
  // Swap music source based on __DESIGN__.music (warm | tense | playful).
  // Runs before HyperFrames binds the audio to its timeline.
  (function () {
    var pick = (window.__DESIGN__ && window.__DESIGN__.music) || "warm";
    if (pick !== "warm" && pick !== "tense" && pick !== "playful") pick = "warm";
    var el = document.getElementById("a-music");
    if (el) el.src = "assets/music/" + pick + ".mp3";
  })();
</script>
```

### Why this layout

- **Track 2** holds the music bed — one file, full 20s, 45% volume so it
  ducks under the SFX.
- **Track 3** holds every SFX hit. Each is a separate `<audio>` element
  because HyperFrames treats each node as its own timeline clip — reusing
  one element for multiple starts would only play the last one.
- **Volumes:** music 0.45, whoosh 0.7, pop 0.6, tick 0.6, chime 0.8. Chime
  is the loudest because it's the "landing" note on the CTA.
- **Preload `auto`:** HyperFrames' Puppeteer renderer decodes audio before
  rolling frames, so buffering is never an issue at render time. In
  preview it just means hits fire on the exact beat without jitter.

---

## 5. Common mistakes

- **Don't commit the MP3s.** They're in `.gitignore`. Run the fetch script.
- **Don't reuse one `<audio>` element for multiple hits.** Each firing needs
  its own node with its own `data-start`.
- **Don't crank music above 0.5.** Captions and SFX get buried fast. Use
  0.4–0.5 for the bed; if music still dominates, trim with `data-offset` in
  the audio element (first 4s of most tracks are the strongest intro).
- **Attribution:** all three music tracks are CC-BY 3.0 — Kevin MacLeod via
  incompetech.com. The Share step (Step 6) appends the attribution line to
  the generated caption automatically.
