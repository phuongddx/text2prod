<div align="center">

<img src="assets/text2prod-small.svg" alt="" width="96">

# Text2Prod

**A real way of working for your coding agent. Ship with proof.**

[![Version](https://img.shields.io/github/v/release/phuongddx/text2prod?color=F2994A&label=release)](https://github.com/phuongddx/text2prod/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-4CC38A)](LICENSE)
[![Runtime dependencies: 0](https://img.shields.io/badge/runtime%20dependencies-0-4CC38A)](package.json)
[![Works with](https://img.shields.io/badge/works%20with-Claude%20Code%20%C2%B7%20Codex%20%C2%B7%20OpenCode-6EA8FE)](#install)

[Get started](docs/get-started.md) · [Visual guide](https://phuongddx.github.io/text2prod/) · [Architecture](ARCHITECTURE.md) · [Install](#install)

<a href="docs/media/text2prod-intro.mp4">
  <img alt="Watch the one-minute introduction to Text2Prod" src="assets/intro-video-poster.jpg" width="720">
</a>

▶ [Watch the one-minute introduction](docs/media/text2prod-intro.mp4) · [video credits](docs/media/CREDITS.md)

</div>

---

Your coding agent says "done". Did it plan? Did it test? Can you prove it?

Text2Prod gives the agent **19 product skills**, the **`zed-mode` router**, **26 playbooks** and **24 principles**. It follows the [AI-native SDLC](https://claude.com/blog/the-ai-native-sdlc-playbook): the agent writes the design, the plan, the code and the review record, and you approve the decisions that matter. Everything it does leaves evidence in your repository.

| | |
| --- | --- |
| 🧭 **Routes every request** | `zed-mode` checks for a matching skill and playbook before the agent answers. |
| 📝 **Writes it down** | Feature work leaves `spec.md`, `plan.md` and `review.md` in `docs/features/<slug>/`. |
| 🧪 **Tests first** | The agent must show test output or another direct check before it says a task is done. |
| ✋ **Keeps you in charge** | You approve the spec before planning starts and the merge at the end. |

## How it works

<img alt="Text2Prod workflow: your goal goes to zed-mode, which picks a playbook and skills. Skills write spec.md; after you approve it, plan.md drives test-driven implementation. Code review findings and the verdict are recorded in review.md, you approve the merge, and production findings become the next request." src="assets/how-it-works-light.png">

```text
request ─▶ zed-mode ─▶ spec.md ─▶ plan.md ─▶ code, test first ─▶ review.md ─▶ merge
                       (you approve)                                       (you approve)
```

1. **Route.** Your request reaches `zed-mode`. It reads the matching playbook before invoking the skills for its steps.
2. **Plan the steps.** The playbook copies its steps into the agent's task list. Each step names the skill that owns it.
3. **Build test first.** Implementation is test driven, with a direct check before any "done".
4. **Leave a record.** Feature-sized work writes its artifacts in `docs/features/<slug>/`. Smaller bounded changes skip `plan.md` and go straight to test-driven implementation. Production findings can start a new spec.

The diagram source is [`assets/how-it-works.drawio`](assets/how-it-works.drawio). Open it in [draw.io](https://www.drawio.com/) to edit it, then export the light PNG.

<details>
<summary>How <code>zed-mode</code> loads in each application</summary>

| Application | How `zed-mode` loads |
| --- | --- |
| Claude Code | `hooks/hooks.json` injects it on session start, `/clear`, and compaction. |
| OpenCode | The plugin injects it through a context hook on each model call. |
| Codex | After you trust the plugin’s `SessionStart` hook, Codex loads `zed-mode` on startup, resume, clear, compaction and fork. Native skill discovery also works with the hook disabled. |

</details>

## Install

Install Text2Prod separately in each coding agent you use.

### Claude Code

Run these commands in Claude Code:

```text
/plugin marketplace add phuongddx/text2prod
/plugin install text2prod@text2prod
```

Start a new session so the session-start hook runs.

### Codex CLI

Add this repository as a Git marketplace, then install the plugin:

```bash
codex plugin marketplace add https://github.com/phuongddx/text2prod.git
codex plugin add text2prod@text2prod
```

You can also open `/plugins`, search for `text2prod`, and select `Install Plugin`. For automatic routing, [review the Bash startup hook](https://developers.openai.com/codex/hooks#review-and-trust-hooks) in `/hooks` (CLI) or Settings → Hooks (app), trust it and start a fresh session.

### Codex App

Build an archive with `scripts/package-codex-plugin.sh`, then upload it through the Codex portal. The script needs a prior official package as its metadata seed.

### OpenCode

Text2Prod supports OpenCode V2:

```bash
opencode plugin add github:phuongddx/text2prod
```

Or add the plugin to the `plugins` array:

```jsonc
{
  "plugins": ["github:phuongddx/text2prod"]
}
```

See the [OpenCode guide](docs/README.opencode.md) for details.

<details>
<summary><b>Update</b></summary>


Claude Code:

```bash
claude plugin marketplace update text2prod
claude plugin update text2prod@text2prod
```

Codex CLI:

```bash
codex plugin marketplace upgrade text2prod
```

OpenCode:

```bash
opencode plugin update
```

A new release arrives only when the plugin version changes.

</details>

## When to use it

Describe the task in your own words. You can also name a playbook to choose it explicitly. Give the agent a goal, the first check to run, and a done condition that can fail.

| Situation | Prompt to copy |
| --- | --- |
| A reported bug | `Use the bug-fix playbook. The CSV export drops the last row after the Tuesday deploy. Reproduce it first. Done means the 60,000-row fixture exports every row.` |
| A new feature | `Let's add a dark mode toggle. Show me a design before you edit code. Done means the toggle follows the system theme and the existing tests still pass.` |
| A structural cleanup | `Use the refactoring playbook. Split invoice parsing into one module without changing output. Pin behavior with an equivalence check first.` |
| A diagnosis | `Use the investigation playbook. Read the incident thread and identify the root cause. Do not edit code yet.` |

The [getting-started guide](docs/get-started.md) walks through a first feature, the files Text2Prod writes, and the prompts for every workflow.

### All 26 playbooks

| Area | Playbooks |
| --- | --- |
| Everyday work | `feature` · `bug-fix` · `refactoring` · `investigation` |
| Risky changes | `dependency-upgrade` · `incident` · `data-migration` · `perf-issue` · `prototype` |
| Big or long work | `multi-phase-plan` · `orchestrate` · `autonomous-run` · `autopilot-full` · `autopilot-stack` |
| Pull requests and shipping | `opening-a-pr` · `babysit` · `shipping` · `worktree-cleanup` |
| Hand-offs | `session-pickup` · `pause-safely` |
| Diagnosis | `runtime-forensics` · `trace-forensics` · `visual-parity` |
| Skills and metrics | `authoring-a-skill` · `eval` · `hillclimb` |

## A real case

The public [Text2Prod guide](https://phuongddx.github.io/text2prod/) came from a feature in this repository. Its artifact chain is committed with the code.

| Artifact | What it records |
| --- | --- |
| [spec.md](docs/features/guide-site/spec.md) | The reader problem, goals, constraints, and non-goals. |
| [plan.md](docs/features/guide-site/plan.md) | The ordered implementation tasks and verification steps. |
| [review.md](docs/features/guide-site/review.md) | Review findings, decisions, evidence, and the final verdict. |

The spec is marked `Status: shipped`. The review records the issues found and fixed before the guide deployed. The same chain works for application features, infrastructure changes, migrations, and skill edits.

## What you get

| Part | Count | Purpose |
| --- | ---: | --- |
| Product skills | 19 | Written procedures for design, planning, TDD, debugging, delegation, review, and delivery. |
| Router | 1 | `zed-mode` checks for a matching skill before the agent responds. |
| Playbooks | 26 | Step lists for work such as bug fixes, refactors, investigations, shipping, and long autonomous runs. |
| Principles | 24 | The 24 principles are named rules that redirect design, debugging, delegation, and verification decisions. |

Feature-sized work writes one folder:

```text
docs/features/<feature>/
├── spec.md     the approved design
├── plan.md     ordered tasks and checks
└── review.md   findings, decisions, and evidence
```

The durable layout and repository rules are documented in [ARCHITECTURE.md](ARCHITECTURE.md). The full artifact contract is in [docs/feature-workflow.md](docs/feature-workflow.md).

## Development

This repository has no runtime dependencies. `package.json` contains metadata and the OpenCode plugin entry point.

Useful local checks include:

```bash
scripts/lint-shell.sh
tests/claude-code/run-skill-tests.sh
tests/feature-artifacts/run-all.sh
tests/codex/test-marketplace-manifest.sh
scripts/check-guide-site.sh
```

Run the suite that covers the files you changed. [docs/testing.md](docs/testing.md) lists the plugin tests and the separate real-agent evaluation setup.

See [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request. Pull requests target `main`, keep the plugin dependency free, and solve one experienced problem.

## Owner and license

Text2Prod is maintained by [PhuongDoan](https://github.com/phuongddx).

The optional brainstorming companion renders its branding as local text. The repository tests reject remote brand assets.

This project uses the [MIT License](LICENSE).
