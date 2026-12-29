# Infrastructure

## Runtime

There is no server or build. The product runs inside the user's agent
harness:

- **Claude Code** loads `skills/` and `hooks/hooks.json`. On
  `startup|clear|compact`, `hooks/run-hook.cmd session-start` (a
  Windows/Unix polyglot) runs `hooks/session-start`, which injects
  `skills/zed-mode/SKILL.md` as session context.
- **Codex** loads `skills/` via `.codex-plugin/plugin.json`
  and loads `.codex-plugin/hooks.json`. The trusted `SessionStart` command runs
  `bash "${PLUGIN_ROOT}/hooks/session-start" codex` to inject `zed-mode`.

## Distribution

| Target | Mechanism |
| --- | --- |
| Claude Code | GitHub marketplace `phuongddx/text2prod`: `.claude-plugin/marketplace.json`, marketplace `text2prod`, plugin `text2prod@text2prod` |
| Codex CLI | Same repo added as a git marketplace (`codex plugin marketplace add https://github.com/phuongddx/text2prod.git`, then `codex plugin add text2prod@text2prod`) |
| Codex App portal | Archive from `scripts/package-codex-plugin.sh` (needs a prior official package as the `agents/openai.yaml` metadata seed) |

Users only receive a new release when `version` changes, so bump it
with `scripts/bump-version.sh <X.Y.Z>`.

## Guide site

The guide at https://phuongddx.github.io/text2prod/ is static files in
`site/`, with no build step. `.github/workflows/pages.yml` runs
`tests/guide-site/test-check-guide-site.sh` and
`scripts/check-guide-site.sh` on pull requests and pushes to `main` that
touch `site/`, `skills/`, or the gate, and on manual dispatch, then
deploys `site/` to GitHub Pages on push to `main` or manual dispatch. The
Pages source must be set to GitHub Actions once, after the owner's OK
(`gh api -X POST repos/phuongddx/text2prod/pages -f build_type=workflow`).
The gate fails on banned names, catalog entries that disagree with
`skills/`, broken local links, and unpinned CDN URLs, so a release that
adds or renames a playbook, skill, or principle needs a matching
`site/assets/catalog.js` edit.

## Release

1. `scripts/bump-version.sh <X.Y.Z>`, then `scripts/bump-version.sh --audit`
2. Run the targeted tests (see `docs/testing.md`)
3. Tag `vX.Y.Z` (only `v0.0.1` exists today)

No release automation is configured.

## CI

One workflow exists: `.github/workflows/pages.yml`, which checks and
deploys the guide site (see [Guide site](#guide-site)). All other tests
and evals run locally.

## Evals

- **Plugin evals:** `claude plugin eval . --eval-dir plugin-evals --allow-tools Write Edit --threshold 0.8`.
  These are real model calls billed to the runner. Results go to
  `plugin-evals/results/` (gitignored).
- **Drill harness:** lives in a separate `text2prod-evals` clone under
  `evals/` (gitignored); see `docs/testing.md`.
