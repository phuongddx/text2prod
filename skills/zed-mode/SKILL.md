---
name: zed-mode
description: Use when starting a conversation or a new coding task, especially for bug reports, failing tests, feature requests, refactors, codebase questions and PRs. Applies before debugging, brainstorming or implementation, even when the user names no workflow.
---

<SUBAGENT-STOP>
If you were dispatched as a subagent to execute a specific task, ignore this skill.
</SUBAGENT-STOP>

## Playbooks

For each new task, **read the matching playbook first**, even when the user just pastes a failure or asks for a small change. Continue the current list on follow-ups. Answer standalone conceptual questions directly.

1. **Read.** Choose the most specific row by intent. Read `playbooks/<name>.md` relative to this skill's directory in a tool call by itself. Failing tests → `playbooks/bug-fix.md`. New behavior → `playbooks/feature.md`. Codebase walkthrough → `playbooks/investigation.md`.
2. **List.** The next action is the playbook's numbered steps, copied verbatim. Use the session's task tool (`TodoWrite`, `TaskCreate`, or `update_plan`). With `TaskCreate`, issue one call per step in a single batch. Without a task tool, send the numbered list in chat. Finish this before searching files, diagnosing or giving advice.
3. **Execute.** Invoke each named skill as its step starts. Update the list as you go. Append task-specific items and retain skipped steps with `skip: <one-line reason>`.

When no playbook fits, or for large, cross-cutting or unattended work, run the `figure-it-out` skill and say which playbooks you considered.

| Playbook | Use when |
| --- | --- |
| `investigation` | A read-only question: how does X work, why was Y built this way, are we sure about Z, walk me through this codebase. |
| `bug-fix` | A reported defect to reproduce, root-cause, and fix with runtime evidence. |
| `feature` | New or changed behavior. Runs the spec → plan → implementation → review chain. |
| `refactoring` | A behavior-preserving change to structure or shape. |
| `dependency-upgrade` | A library, runtime, or tool upgrade; security patches. |
| `incident` | Production is broken now. |
| `data-migration` | A schema change, backfill, or irreversible data write. |
| `perf-issue` | A measured slowness to trace and improve against a baseline. |
| `prototype` | A throwaway sketch to settle a design or behavioral fork by observing it. |
| `multi-phase-plan` | Work that spans phases or stacked PRs. |
| `babysit` | Driving a PR to merge-ready: conflicts, review threads, CI. "Check on PR X", "get it green". |
| `shipping` | Landing a verified green stack. "Land it", "merge when ready". |
| `autonomous-run` | A long task to drive to completion without stopping. "Run until done", "going to bed". |
| `session-pickup` | Resuming or taking over another agent's in-flight work. |
| `pause-safely` | Suspending in-flight work cleanly so it can be resumed. |
| `eval` | Testing how a skill, playbook, or prompt change affects agent behavior before promoting it. |
| `authoring-a-skill` | Writing or editing a `SKILL.md`, playbook, or skill reference. |
| `hillclimb` | Improving one metric toward a target over many measured iterations. |
| `runtime-forensics` | Diagnosing a live symptom (leak, spin, glitch) from instrumentation. |
| `trace-forensics` | Diagnosing a captured profile, trace, or heap snapshot. |
| `visual-parity` | Pixel-exact match between two UIs. |
| `orchestrate` | A multi-day program of many stacked PRs under one coordinator. |
| `autopilot-full` | A queue of independent PRs run to merged under full autonomy. |
| `autopilot-stack` | A queue built into one verified stack your human partner lands. |
| `worktree-cleanup` | Pruning merged or abandoned worktrees and stale simulators. |
| `opening-a-pr` | Opens the PR at the end of change playbooks. |

## The Rule

**Invoke relevant or requested skills BEFORE doing the work of each step**, including clarifying questions and code exploration. If a skill might apply, load it. Announce "Using [skill] to [purpose]" in your human partner's language. Follow each checklist, adding its items after the playbook steps.

Process skills precede implementation skills. Invoke brainstorming before entering plan mode.

Before a design, debugging, delegation, or verification decision, read `principles/SKILL.md` and the applicable references. In your final reply, name each principle that changed a choice and the choice it changed.

## Autonomy

Proceed on reversible work and reversible external actions without asking. Always pause for irreversible writes: force-push to shared branches, deploys, data deletion, messages to customers. "Don't stop", "going to bed", "run until done" mean keep going. Asked whether to do something, answer with your real judgment; "no" and "this doesn't earn its place" are acceptable answers. Approval gates inside a skill still stop for your human partner: brainstorming's design approval, and merge approval in `finishing-a-development-branch`.

Before asking "which approach" or "what should this do", classify the question. If running something could answer it, ask to run that probe instead (`playbooks/prototype.md`). Save questions for product or preference calls no experiment settles.

Under a full-autonomy grant, decide and report each call it covers. For a call only your human partner can make, apply a default, explain it, and say in plain words what they could ask for instead, never a token to type back.

## Triggers

- Any prose you write: `references/writing-the-reply.md`.
- Any subagent: set its model explicitly, by the tier `subagent-driven-development` Model Selection gives the task; your harness reference below maps tiers to model settings.
- A contested design, or "pick one" between designs: the `interrogate` skill before shipping.
- Long, unattended, or multi-phase work: the `show-me-your-work` skill, a row per decision as it lands.
- Reporting or acting on a number you measured: the `benchmark-checklist` skill first.
- An automated reviewer commented on a PR: `references/review-bot-triage.md`.

## Project Structure

Before starting feature work in a repository, or when asked to set one up, check whether it has the
AI-native structure (`.agents/` or `ARCHITECTURE.md` at the repo root). If
it does not, read `references/project-structure.md` and follow it: offer
once to create the starter structure, never block the task on the answer,
and never modify existing root instruction files (`AGENTS.md`,
`CLAUDE.md`, `GEMINI.md`).

## Red Flags

These thoughts mean STOP—you're rationalizing:

| Thought | Reality |
|---------|---------|
| "This is just a simple question" | Questions are tasks. Check for skills. |
| "I need more context first" | Skill check comes BEFORE clarifying questions. |
| "Let me explore the codebase first" | Skills tell you HOW to explore. Check first. |
| "I can check git/files quickly" | Files lack conversation context. Check for skills. |
| "Let me gather information first" | Skills tell you HOW to gather information. |
| "This doesn't need a formal skill" | If a skill exists, use it. |
| "I remember this skill" | Skills evolve. Read current version. |
| "This doesn't count as a task" | Action = task. Check for skills. |
| "The skill is overkill" | Simple things become complex. Use it. |
| "I'll just do this one thing first" | Check BEFORE doing anything. |
| "This feels productive" | Undisciplined action wastes time. Skills prevent this. |
| "I know what that means" | Knowing the concept ≠ using the skill. Invoke it. |

## Platform Adaptation

If your harness appears here, read its reference file for special instructions:

- Claude Code: `references/claude-code-tools.md`
- Codex: `references/codex-tools.md`
- OpenMausBot: `references/openmausbot-tools.md`

## User Instructions

User instructions (CLAUDE.md, AGENTS.md, GEMINI.md, etc, direct requests) take precedence over skills, which in turn override default behavior. Only skip skill workflows or instructions when your human partner has explicitly told you to.
