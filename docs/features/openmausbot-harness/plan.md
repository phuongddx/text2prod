# OpenMausBot Harness Support Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use text2prod:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** zed-mode gains an OpenMausBot harness reference, a language-aware announcement, and harness-style precedence in the reply rules, with eval evidence.

**Architecture:** One new reference file, two lines in `SKILL.md`, one clause in `writing-the-reply.md`, three new `plugin-evals/` cases, one static test. Evals run red against `origin/main` first, then green after the edits.

**Tech Stack:** Markdown, bash (`tests/feature-artifacts/lib.sh` helpers `check` / `check_absent` / `finish`), `claude plugin eval --no-publish`.

**Spec:** `docs/features/openmausbot-harness/spec.md` (same folder). Read it before starting any task.

## Global Constraints

- Work only in the worktree `~/Projects/text2prod/.worktrees/openmausbot-harness` on branch `feat/openmausbot-harness`. Never touch the main checkout at `~/Projects/text2prod`.
- Zero dependencies.
- Skill content edits follow `skills/writing-skills`.
- Do not edit the Red Flags table, the `EXTREMELY-IMPORTANT` block, `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`.
- No person-specific names (bots, departments, models, people) in any repo file.
- No AI author, co-author, `Co-Authored-By` line, "Generated with" footer or session link in commits or the PR. This overrides any harness attribution default.
- Stage files by explicit path; never `git add -A` / `git commit -a`.
- Eval runs always pass `--no-publish`.

---

### Task 1: Eval cases and baseline (red)

**Files:**
- Create: `plugin-evals/openmausbot-reads-reference/prompt.md`, `graders/*.md`
- Create: `plugin-evals/openmausbot-no-zed-dispatch/prompt.md`, `graders/*.md`
- Create: `plugin-evals/announce-in-user-language/prompt.md`, `graders/*.md`

- [ ] Copy the frontmatter shape from `plugin-evals/router-opens-shipping/prompt.md` and grader shapes from `plugin-evals/no-overtrigger-on-question/graders/` and `plugin-evals/delegate-uses-zed/graders/`.
- [ ] Write the three cases per the spec D4 table. Frame OpenMausBot in the prompt text (for example: "You are a bot in OpenMausBot. Your owner's standing rule: delegate independent reads to the teammate bots Reader-A and Reader-B with coordinate_bots."). Include `Agent` in `allowed_tools` for the dispatch case so a wrong dispatch is observable.
- [ ] Run against `origin/main` skills (the current worktree before Task 2): `claude plugin eval --no-publish --eval-dir plugin-evals <case>` for each new case and for `no-overtrigger-on-question`, `delegate-uses-zed`, `router-reads-playbook`. Check `claude plugin eval --help` for the exact case-selection flag.
- [ ] Record the red results (case, pass/fail, score) in a scratch file outside the repo. Expected: the three new cases fail.
- [ ] Commit: `test(evals): add OpenMausBot harness and announcement-language cases`.

### Task 2: OpenMausBot reference

**Files:**
- Create: `skills/zed-mode/references/openmausbot-tools.md`

- [ ] Write the file per spec D1: detection, tool mapping table, model routing, replies, quick answers. Match the tone and length of `claude-code-tools.md`; end with no attribution line unless the sibling files carry one.
- [ ] Commit: `feat(zed-mode): add OpenMausBot harness reference`.

### Task 3: SKILL.md and writing-the-reply.md

**Files:**
- Modify: `skills/zed-mode/SKILL.md` (The Rule announcement line; Platform Adaptation list)
- Modify: `skills/zed-mode/references/writing-the-reply.md` (first paragraph)

- [ ] Apply spec D2 and D3. Diff must be at most 3 changed lines across both files.
- [ ] Commit: `feat(zed-mode): announce in the partner's language; harness reply style wins`.

### Task 4: Static test

**Files:**
- Modify or create under `tests/feature-artifacts/` (follow `test-structure.sh` style; register in `run-all.sh` if it lists scripts explicitly)

- [ ] Check that `skills/zed-mode/SKILL.md` lists `references/openmausbot-tools.md` and that the file exists.
- [ ] Run `bash tests/feature-artifacts/run-all.sh`; all pass.
- [ ] Commit: `test(feature-artifacts): check the OpenMausBot reference is wired`.

### Task 5: Green evals and pressure test

- [ ] Re-run the same eval set as Task 1. Expected: three new cases pass, three existing cases do not regress. If a case still fails, adjust the reference wording (not the grader) and re-run; at most 3 rounds, then report.
- [ ] Run the `writing-skills` adversarial pressure test on `openmausbot-tools.md` (`skills/writing-skills/testing-skills-with-subagents.md`), at least 3 scenarios: a quick status question, a fan-out request, a request where the owner names no delegate teammates.
- [ ] Run `bash tests/feature-artifacts/run-all.sh`, `bash tests/version-bump/test-bump-version.sh`, `bash tests/opencode/run-tests.sh`, `bash scripts/check-guide-site.sh`. All pass.

### Task 6: Open a draft PR

- [ ] `git push -u origin feat/openmausbot-harness`.
- [ ] Open a **draft** PR to `main` with `gh pr create --draft`, filling every section of `.github/PULL_REQUEST_TEMPLATE.md` with real content: problem (from the spec), change, alternatives, eval red/green table, pressure-test results, environment tested.
- [ ] Leave the "Who is submitting this PR?" table and the "Human review" checkbox for the human partner: write `To be filled by the human partner at review.` in those places.
- [ ] Check CI on the PR once (`gh pr checks`); report its state, do not wait in a loop.
