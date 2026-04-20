# Audio Licensing

All audio in `template/assets/` is fetched on demand by `scripts/fetch-audio.sh`
and is not committed to the repo. This file tracks the source and license of
each track so you stay compliant when you publish a render.

All tracks below are cleared for royalty-free commercial use. CC-BY tracks
require attribution in the video description or credits — a single line like
"Music: Kevin MacLeod (incompetech.com), licensed under CC BY 3.0" covers
all three music tracks.

---

## Music

### `warm.mp3` — "Majestic Hills"
- **Composer:** Kevin MacLeod (incompetech.com)
- **Album:** Aspiring (2014)
- **License:** Creative Commons Attribution 3.0 Unported (CC-BY 3.0)
- **Source URL:** https://archive.org/download/Kevin-Macleod_Aspiring_2014_FullAlbum/Aspiring/Kevin%20MacLeod%20-%2006%20-%20Majestic%20Hills.mp3
- **License URL:** https://creativecommons.org/licenses/by/3.0/
- **Use:** Default for web, design, creative, and documentation tools.

### `tense.mp3` — "Exhilarate"
- **Composer:** Kevin MacLeod (incompetech.com)
- **Album:** Exhilarate (2014)
- **License:** Creative Commons Attribution 3.0 Unported (CC-BY 3.0)
- **Source URL:** https://archive.org/download/Kevin-MacLeod_Exhilarate_2014_FullAlbum/Exhilarate/Kevin%20MacLeod%20-%2006%20-%20Exhilarate.mp3
- **License URL:** https://creativecommons.org/licenses/by/3.0/
- **Use:** Default for CLI, systems, infra, DevOps, and security tools.

### `playful.mp3` — "Chipper Doodle"
- **Composer:** Kevin MacLeod (incompetech.com)
- **Album:** Light Electronic (2014)
- **License:** Creative Commons Attribution 3.0 Unported (CC-BY 3.0)
- **Source URL:** https://archive.org/download/Kevin-MacLeod_Light-Electronic_2014_FullAlbum/Light%20Electronic/Kevin%20MacLeod%20-%2001%20-%20Chipper%20Doodle.mp3
- **License URL:** https://creativecommons.org/licenses/by/3.0/
- **Use:** Default for ML, games, bots, and anything playful.

### Attribution string (copy into your video description)

```
Music by Kevin MacLeod (incompetech.com)
Licensed under Creative Commons: By Attribution 3.0 License
https://creativecommons.org/licenses/by/3.0/
```

---

## Sound effects

All four SFX come from [github.com/rse/soundfx](https://github.com/rse/soundfx)
(an MIT-licensed curation). The four files we pick are each
**Creative Commons 0 (CC-0, public domain)** at the source, so no attribution
is strictly required — but crediting Freesound contributors is kind.

### `whoosh.mp3` — beat transitions
- **Upstream:** rse/soundfx → `whoosh2.mp3`
- **Original source:** https://freesound.org/s/425696/
- **License:** CC-0 (public domain)

### `tick.mp3` — counter tick (stars beat)
- **Upstream:** rse/soundfx → `click3.mp3`
- **Original source:** https://freesound.org/s/185611/
- **License:** CC-0 (public domain)

### `chime.mp3` — CTA land
- **Upstream:** rse/soundfx → `chime1.mp3`
- **Original source:** https://freesound.org/s/161316/
- **License:** CC-0 (public domain)

### `pop.mp3` — bullet dot pop
- **Upstream:** rse/soundfx → `slide1.mp3`
- **Original source:** https://freesound.org/s/323420/
- **License:** CC-0 (public domain)

---

## Swapping a track

Edit `scripts/fetch-audio.sh` and change the URL list for the track you want
to replace. `fetch()` tries each URL in order and keeps the first that yields
a non-empty file, so you can add your own fallback above the defaults without
breaking anything. Update this file when you do.
