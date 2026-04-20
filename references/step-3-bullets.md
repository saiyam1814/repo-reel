# Step 3: Write 3 bullets (data/bullets.js)

Beat 3 holds for 5 seconds — the longest beat. It carries the "what does this thing actually do" message. Nail it.

## The rules

1. **Exactly 3 bullets.** No fewer, no more — the composition has 3 slots.
2. **≤6 words each.** Test it: say it out loud in one breath. If you can't, it's too long.
3. **Active voice. Present tense.** "Renders video locally." not "Videos will be rendered." not "Can render video."
4. **No marketing hedging.** Cut words like *beautifully*, *seamlessly*, *blazingly*, *magical*, *powerful*. If you catch yourself typing those, delete the whole bullet and start over.
5. **Pull verbs from the README itself.** If the README says "capture", don't paraphrase to "record". The repo's own voice is the best voice.
6. **The three bullets together should say something non-obvious.** The repo name already tells them it's a framework. The bullets add information — what it renders, how it does it, what's unique.

## Source material

Read `data/repo.json.readmeExcerpt`. It's the first ~800 chars of the README with markdown stripped. Skim for:

- The headline sentence (usually the first non-title paragraph).
- Any bullet list of features near the top.
- A "What it does" / "Why" / "Features" section.

## Good examples

**For HyperFrames:**
```js
window.__BULLETS__ = [
  "Write HTML. Render video.",
  "Deterministic, pixel-perfect output.",
  "Built for AI agents.",
];
```

**For a Rust CLI (ripgrep):**
```js
window.__BULLETS__ = [
  "Recursive search. Regex. Fast.",
  "Respects your .gitignore.",
  "Written in Rust.",
];
```

**For a UI library (shadcn/ui):**
```js
window.__BULLETS__ = [
  "Copy in. Own the code.",
  "Accessible by default.",
  "Built on Radix + Tailwind.",
];
```

## Bad examples (don't ship these)

- ❌ "A beautifully crafted component library for building modern React applications" — ad copy, not bullets.
- ❌ "It's a framework" — too vague, wastes a slot.
- ❌ "Open source" — already implied; save for Beat 6 CTA area if anywhere.
- ❌ "Supports TypeScript, JavaScript, Python, and Rust" — 8 words, and list ≠ bullet.

## Write data/bullets.js

```js
window.__BULLETS__ = [
  "First bullet here.",
  "Second bullet here.",
  "Third bullet here.",
];
```

## Gate

`template/data/bullets.js` contains exactly 3 strings, each 6 words or fewer, in the repo's own voice.
