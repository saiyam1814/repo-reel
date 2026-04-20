# Step 1: Fetch repo data

## Run the fetcher

```bash
./scripts/fetch-repo.sh <owner/name>
```

Accepts either a full URL (`https://github.com/vercel/next.js`) or a slug (`vercel/next.js`). Writes `data/repo.json` + `data/repo.js` and downloads up to 5 contributor avatars into `data/avatars/`.

## Prerequisites

- `gh` authenticated: run `gh auth status`. If not logged in, **ask the user to run `gh auth login`** — do not proceed without it.
- `jq` and `curl` on PATH.

## What's in repo.json

```jsonc
{
  "name": "next.js",
  "nameWithOwner": "vercel/next.js",
  "description": "The React Framework",
  "url": "https://github.com/vercel/next.js",
  "homepageUrl": "https://nextjs.org",
  "stargazerCount": 124567,
  "forkCount": 26890,
  "primaryLanguage": { "name": "JavaScript", "color": "#f1e05a" },
  "topics": ["react", "nextjs", "ssr", ...],
  "latestRelease": { "tagName": "v15.0.3", "name": "v15.0.3" },
  "languages": { "JavaScript": 12345678, "TypeScript": 5432100, ... },
  "contributors": [{ "login": "...", "avatarUrl": "...", "contributions": 123 }, ...],
  "avatars":      [{ "login": "...", "path": "data/avatars/login.png" }, ...],
  "readmeExcerpt": "First ~800 chars of README text, markdown stripped..."
}
```

## Sanity check

Print a 1-line summary:

> `{name} · {stars} stars · {primaryLanguage} · {contributors.length} contributors · latest {latestRelease.tagName}`

If any of the critical fields are empty (`description`, `stargazerCount === 0`, no contributors), flag it before moving on — these edge cases need extra agent creativity in later steps (e.g. for a brand-new repo with 0 stars, rewrite the stars beat to emphasize "day 1 on GitHub" instead of a count).

## Gate

- `data/repo.json` exists and has non-empty `name` and `nameWithOwner`.
- `data/repo.js` exists (sibling JS file — compositions load it as a script tag).
- At least 1 avatar downloaded to `data/avatars/` (if `contributors.length > 0`).
