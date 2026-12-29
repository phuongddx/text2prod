# Testing Text2Prod

Text2Prod has two distinct kinds of tests, each in its own directory:

- **`tests/`** — does the plugin's non-LLM code work? Bash + node + python integration tests for brainstorm-server JS, Codex packaging, and analysis utilities.
- **`evals/`** — do agents behave correctly on real LLM sessions? Python harness driving real tmux sessions of Claude Code / Codex, with an LLM actor and verifier judging skill compliance.

## Plugin tests

Live in `tests/`. Currently:

- `tests/agents/` — static checks on the Claude agent definitions and their Codex role counterparts.
- `tests/brainstorm-server/` — node test suite for the brainstorm server JS code.
- `tests/codex/` — Codex marketplace manifest and package archive verification, including generated `agents/openai.yaml` for skills absent from the metadata seed.
- `tests/claude-code/test-helpers.sh`, `analyze-token-usage.py` — utilities used by remaining bash tests.
- `tests/claude-code/test-principles-index.sh` — principles index wiring.
- `tests/claude-code/test-playbooks.sh` — router table to playbook files, skill/playbook/principle references, forbidden tokens.
- `tests/claude-code/test-subagent-driven-development.sh` — agent-can-describe-SDD test (no drill counterpart; tests description-recall, not behavior).
- `tests/claude-code/test-subagent-driven-development-integration.sh` — extended SDD integration with token analysis (drill covers the YAGNI subset; bash adds commit-count, Claude Code task-tracking, and token telemetry assertions).
- `tests/claude-code/test-worktree-native-preference.sh` — RED-GREEN-REFACTOR validation for worktree skill (drill covers the PRESSURE phase; bash also covers RED/GREEN baselines).
- `tests/explicit-skill-requests/` — Haiku-specific, multi-turn, and skill-name-prompted tests not covered by drill.
- `tests/feature-artifacts/` — static wiring checks that skills use the shared feature-artifacts contract, the delegate brief contract (`test-delegate-brief.sh`); `run-all.sh` runs them.
- `tests/guide-site/`: the guide site's pre-deploy gate; `test-check-guide-site.sh` exercises `scripts/check-guide-site.sh` on fixtures.

Run plugin tests via the relevant directory's `run-*.sh`. CI (`.github/workflows/tests.yml`) runs the offline suites on every PR and on pushes to `main`:

```bash
bash tests/feature-artifacts/run-all.sh
bash tests/version-bump/test-bump-version.sh
bash tests/opencode/run-tests.sh
bash scripts/check-guide-site.sh
```

## Skill behavior evals

Live in `evals/`. Drill is the harness; scenarios live at `evals/scenarios/*.yaml`. See `evals/README.md` for setup. Quick start:

```bash
cd evals
uv sync --extra dev
export ANTHROPIC_API_KEY=sk-...
uv run drill run triggering-test-driven-development -b claude
```

Drill scenarios are slow (3-30+ minutes each) and run real LLM sessions. They are not part of CI today; the natural follow-up is a tiered model (fast subset on PR, full sweep nightly + on-demand).

In-repo `claude plugin eval` cases live in `plugin-evals/<case>/` (`prompt.md` plus `graders/*.md`). Word-bound cue words in `input_match` regexes (`\b(?:[Ss]top|[Aa]sk)\b`): a bare `ask` matches inside `task`. Before acting on a pass count that decides whether a change ships, rerun once with `--keep-temp` and read the matched lines in the traces.

### Automatic routing

```sh
claude plugin eval . --eval-dir plugin-evals --case router-opens-playbook --runs 5 --keep-temp --no-publish
```

The plain bug report scores a read of `bug-fix.md`, six ordered task markers in assistant output, and a `systematic-debugging` invocation separately. The trace regex covers `TaskCreate`, `TodoWrite` and an in-chat list. A playbook read alone can put the entire checklist in a tool result. If the task wording changes, update the markers and run `bash tests/claude-code/test-playbooks.sh`. Inspect the retained trace to check when the list appeared relative to the skill invocation.

Use `brainstorm-before-building` for a feature, `router-reads-playbook` for an explicit request, and `no-overtrigger-on-question` for a standalone question. For Codex and OpenCode, run the same prompt bodies in fresh projects and inspect the file reads, skill loads and messages. Check for an existing global bootstrap before interpreting a control run.
