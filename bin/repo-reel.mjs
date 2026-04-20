#!/usr/bin/env node
// repo-reel — one command: npx repo-reel <owner/name>
//
// Clones the template, fetches repo data (requires `gh auth login`), auto-picks
// a theme, and renders a 25-second vertical MP4. No AI calls. No API keys.
//
// Usage:
//   npx repo-reel vercel/next.js
//   npx repo-reel https://github.com/vercel/next.js
//   npx repo-reel vercel/next.js --quality draft
//   npx repo-reel vercel/next.js -o ./my-reel-dir
//
// Requirements: Node 22+, FFmpeg, gh CLI (authenticated), jq, curl.

import { execSync, spawnSync } from "node:child_process";
import {
  existsSync, mkdirSync, readdirSync, statSync,
  copyFileSync, readFileSync, writeFileSync,
} from "node:fs";
import { join, resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const PKG_ROOT = resolve(__dirname, "..");
const TEMPLATE_DIR = join(PKG_ROOT, "template");
const FETCH_REPO_SCRIPT = join(PKG_ROOT, "scripts", "fetch-repo.sh");

// ── CLI parsing ─────────────────────────────────────────────────────────────

const args = process.argv.slice(2);
if (args.length === 0 || args.includes("--help") || args.includes("-h")) {
  console.log(`Usage: npx repo-reel <owner/name> [options]

Generate a 25-second vertical MP4 trailer for any GitHub repo.

Arguments:
  <owner/name>         GitHub slug or URL (e.g. vercel/next.js)

Options:
  -o, --out <dir>      Output directory (default: ./reel-<name>)
  -q, --quality <q>    Render quality: draft | standard | high (default: high)
  --theme <id>         Force theme: cli | web | ml (default: auto-detect)
  --keep               Keep the project directory after render (default: true)
  -h, --help           Show this

Examples:
  npx repo-reel vercel/next.js
  npx repo-reel BurntSushi/ripgrep --theme cli --quality draft
  npx repo-reel huggingface/transformers -o ./hf-reel

Requires: gh CLI logged in, Node 22+, FFmpeg, jq, curl.`);
  process.exit(0);
}

function pickArg(flags, def) {
  for (const f of flags) {
    const i = args.indexOf(f);
    if (i !== -1 && args[i + 1]) return args[i + 1];
  }
  return def;
}

let slug = args[0];
slug = slug.replace(/^https?:\/\/github\.com\//, "").replace(/\.git$/, "").replace(/\/$/, "");
if (!/^[^/]+\/[^/]+$/.test(slug)) {
  console.error(`✗ Expected <owner/name>, got: ${slug}`);
  process.exit(1);
}

const outDir   = resolve(pickArg(["-o", "--out"], `./reel-${slug.split("/")[1]}`));
const quality  = pickArg(["-q", "--quality"], "high");
const themeForced = pickArg(["--theme"], null);

if (!["draft", "standard", "high"].includes(quality)) {
  console.error(`✗ --quality must be one of: draft | standard | high (got "${quality}")`);
  process.exit(1);
}

// ── Prereq checks ───────────────────────────────────────────────────────────

function checkBin(name, hint) {
  try {
    execSync(`command -v ${name}`, { stdio: "ignore" });
  } catch {
    console.error(`✗ Missing binary: ${name}${hint ? "\n  " + hint : ""}`);
    process.exit(1);
  }
}

checkBin("gh",     "Install from https://cli.github.com, then run `gh auth login`.");
checkBin("jq",     "macOS: `brew install jq`. Debian: `apt install jq`.");
checkBin("curl");
checkBin("ffmpeg", "macOS: `brew install ffmpeg`. See https://ffmpeg.org/download.html.");
checkBin("bash");

try {
  execSync("gh auth status", { stdio: "ignore" });
} catch {
  console.error(`✗ gh is not authenticated. Run: gh auth login`);
  process.exit(1);
}

// ── Set up project ──────────────────────────────────────────────────────────

console.log(`▸ repo-reel · ${slug}`);
console.log(`  output:     ${outDir}`);
console.log(`  quality:    ${quality}`);
if (themeForced) console.log(`  theme:      ${themeForced} (forced)`);

if (!existsSync(outDir)) mkdirSync(outDir, { recursive: true });

// Copy template contents (preserving directory structure) into outDir.
function copyRecursive(src, dst) {
  if (!existsSync(dst)) mkdirSync(dst, { recursive: true });
  for (const entry of readdirSync(src)) {
    const s = join(src, entry);
    const d = join(dst, entry);
    if (statSync(s).isDirectory()) copyRecursive(s, d);
    else copyFileSync(s, d);
  }
}
copyRecursive(TEMPLATE_DIR, outDir);
console.log(`✓ Template copied`);

// ── Fetch repo data (runs the existing shell script) ────────────────────────

const fetchResult = spawnSync("bash", [FETCH_REPO_SCRIPT, slug], {
  cwd: outDir,
  stdio: "inherit",
});
if (fetchResult.status !== 0) {
  console.error(`✗ fetch-repo.sh failed (exit ${fetchResult.status})`);
  process.exit(fetchResult.status ?? 1);
}

// ── Apply forced theme if requested ─────────────────────────────────────────

if (themeForced) {
  if (!["cli", "web", "ml"].includes(themeForced)) {
    console.error(`✗ --theme must be one of: cli, web, ml`);
    process.exit(1);
  }
  const presetFile = join(PKG_ROOT, "references", "theme-presets", `${themeForced}.js`);
  if (!existsSync(presetFile)) {
    console.error(`✗ Preset not found: ${presetFile}`);
    process.exit(1);
  }
  copyFileSync(presetFile, join(outDir, "data", "design.js"));
  console.log(`✓ Forced theme: ${themeForced}`);
}

// ── Drop code-scroll beat from index.html if no code block found ────────────

const codeJsonPath = join(outDir, "data", "code.json");
let hasCode = false;
if (existsSync(codeJsonPath)) {
  try {
    const { code } = JSON.parse(readFileSync(codeJsonPath, "utf8"));
    hasCode = typeof code === "string" && code.trim().length > 0;
  } catch { /* ignore */ }
}

if (!hasCode) {
  // Re-time index.html: drop code-scroll beat, shift trailing beats back 5s, master 25→20.
  console.log(`▸ No code block found — removing code-scroll beat`);
  const indexPath = join(outDir, "index.html");
  let html = readFileSync(indexPath, "utf8");
  // Strip the code-scroll composition block (simple regex between its marker comments)
  html = html.replace(/\s*<!-- BEAT 4 — CODE SCROLL[^]*?code-scroll\.html[^]*?<\/div>\s*/, "\n\n");
  // Shift starts on contributors/languages/cta
  html = html.replace(/id="c-contributors"[^>]*data-start="16"/, 'id="c-contributors" data-start="11"');
  html = html.replace(/id="c-languages"[^>]*data-start="19"/,    'id="c-languages" data-start="14"');
  html = html.replace(/id="c-cta"[^>]*data-start="22"/,          'id="c-cta" data-start="17"');
  // Shift trailing SFX + music duration
  html = html.replace(/id="a-music"[^>]*data-duration="25"/, 'id="a-music" data-duration="20"');
  html = html.replace(/<audio\s+data-composition-id="sfx-whoosh-code"[\s\S]*?<\/audio>\s*/, "");
  html = html.replace(/"sfx-whoosh-contr"\s+data-start="16.0"/, '"sfx-whoosh-contr" data-start="11.0"');
  html = html.replace(/"sfx-whoosh-lang"\s+data-start="19.0"/,  '"sfx-whoosh-lang" data-start="14.0"');
  html = html.replace(/"sfx-whoosh-cta"\s+data-start="22.0"/,   '"sfx-whoosh-cta" data-start="17.0"');
  html = html.replace(/"sfx-chime-cta"\s+data-start="22.0"/,    '"sfx-chime-cta" data-start="17.0"');
  html = html.replace(/data-duration="25"\s*>\s*\n\s*<!-- BEAT 1/, 'data-duration="20">\n      <!-- BEAT 1');
  // Fix the master duration attribute (it appears once in the master div opening)
  html = html.replace(/id="master-root"([\s\S]*?)data-duration="25"/, 'id="master-root"$1data-duration="20"');
  // Write back
  writeFileSync(indexPath, html);
}

// ── Render ──────────────────────────────────────────────────────────────────

console.log(`▸ Rendering… (this takes ~1–4 minutes)`);
const renderResult = spawnSync(
  "npx",
  ["--yes", "hyperframes@latest", "render", "--quality", quality],
  { cwd: outDir, stdio: "inherit" },
);

if (renderResult.status !== 0) {
  console.error(`✗ Render failed (exit ${renderResult.status})`);
  process.exit(renderResult.status ?? 1);
}

// ── Find the MP4 and print a share caption ──────────────────────────────────

const rendersDir = join(outDir, "renders");
const mp4s = existsSync(rendersDir)
  ? readdirSync(rendersDir).filter((n) => n.endsWith(".mp4")).sort().reverse()
  : [];
if (mp4s.length === 0) {
  console.error(`✗ Render completed but no MP4 found in ${rendersDir}`);
  process.exit(1);
}

const mp4Path = join(rendersDir, mp4s[0]);
const repo = JSON.parse(readFileSync(join(outDir, "data", "repo.json"), "utf8"));
const design = readFileSync(join(outDir, "data", "design.js"), "utf8");
const musicMatch = /music:\s*"([^"]+)"/.exec(design);
const music = musicMatch ? musicMatch[1] : "warm";
const trackName = { warm: "Majestic Hills", tense: "Exhilarate", playful: "Chipper Doodle" }[music] || "Majestic Hills";

console.log("");
console.log(`✓ Done — ${mp4Path}`);
console.log("");
console.log(`── Share caption ────────────────────────────────────────────────`);
console.log(`${repo.name} in 25 seconds. ${repo.description || ""}`);
console.log("");
console.log(`⭐ github.com/${repo.nameWithOwner}`);
console.log("");
console.log(`Made with repo-reel + HyperFrames. Music: "${trackName}" by Kevin`);
console.log(`MacLeod (incompetech.com) — CC-BY 3.0.`);
console.log(`─────────────────────────────────────────────────────────────────`);
