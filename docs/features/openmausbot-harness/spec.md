# Spec: OpenMausBot harness support for zed-mode

Status: approved
Date: 2026-12-01

## Problem

Text2Prod runs inside OpenMausBot, a multi-bot app where each bot is a
Claude Code (or Codex/opencode) session. A user-prompt hook injects
`zed-mode` into every bot turn. zed-mode has no OpenMausBot reference,
so bots follow `references/claude-code-tools.md`, which does not fit:

- **Delegation points at an agent that is not installed.** The Claude
  Code mapping says to dispatch `Agent` with `subagent_type:
  "text2prod:zed"`. OpenMausBot bots do not have that agent. They hand
  work to teammate bots through `coordinate_bots`, and the human
  partner's standing rules say which teammates take delegated work.
  Measured over 7 days on the lead bot: 0 dispatches of
  `text2prod:zed`, 889 `coordinate_bots` calls.
- **Playbooks are announced, not run.** The lead bot announced a
  playbook 24 times in 8 sessions and opened a step list in none of
  them. OpenMausBot has no `TodoWrite`/`TaskCreate`, and "keep the list
  in your reply" reads as noise in a chat, so the step is dropped.
- **The announcement and reply rules fight the chat surface.** The
  announcement is fixed English (`Using [skill] to [purpose]`), which
  produces mixed lines in a Vietnamese chat ("Using zed-mode `babysit`
  playbook to kiểm tra PR"). `writing-the-reply.md` lets instruction
  files win, but not the harness's own reply style, so harness chat
  rules (short, plain, no headings) lose to the reply rules.
- **Quick questions pay the full router cost.** A status or memory
  question in a chat still has to match a playbook or run
  `figure-it-out`.

Affected: every OpenMausBot bot that loads zed-mode, and the human
partner who reads their replies.

## Context read

- `CLAUDE.md`, `ARCHITECTURE.md`
- `skills/zed-mode/SKILL.md` (Playbooks, Platform Adaptation, Red Flags)
- `skills/zed-mode/references/claude-code-tools.md`, `codex-tools.md`, `writing-the-reply.md`
- `skills/zed-mode/references/feature-artifacts.md`
- `plugin-evals/no-overtrigger-on-question/`, `plugin-evals/delegate-uses-zed/`, `plugin-evals/router-opens-shipping/`
- `.github/PULL_REQUEST_TEMPLATE.md`
- Usage data: 7 days of Claude session logs on the lead bot's machine (counts above).

Gaps:
- `docs/engineering/*.md` not checked for an OpenMausBot entry (none expected).

## References

None — designed from the repo and measured session logs only.

## Goals

1. An OpenMausBot bot that reads zed-mode finds an OpenMausBot reference and follows it.
2. Delegation in OpenMausBot goes to teammate bots via `coordinate_bots`, with a self-contained brief, and never to `text2prod:zed`.
3. A multi-step playbook in OpenMausBot shows its steps once, compactly, in the chat.
4. The announcement is written in the human partner's language, on every harness.
5. A harness's reply style wins over `writing-the-reply.md`, as instruction files already do.
6. In OpenMausBot, a question that one lookup answers gets the answer, with no playbook list.

## Non-goals

- Which bots load zed-mode, and loading it into opencode/Codex bots in OpenMausBot (a configuration decision for the human partner).
- Editing the Red Flags table or the router's `EXTREMELY-IMPORTANT` block.
- Naming specific teammates, departments or models in the core repo. Those belong in the human partner's own instructions.
- The injecting hook (`~/.openmausbot/shared-skills/hooks/zed-mode-hook.py`), which lives outside this repo.
- CI and docs hygiene (separate bounded PR).

## Constraints

- Zero dependencies. Markdown only, plus eval cases and grep tests.
- Skill content edits follow `skills/writing-skills` and carry eval evidence: red against `origin/main`, green after (`claude plugin eval --no-publish`).
- The reference is a harness adapter like `codex-tools.md`. It holds no person-specific rules.
- Never edit `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`.
- No AI author, co-author, `Co-Authored-By` line, "Generated with" footer or session link in commits or the PR.
- Stage files by explicit path.

## Design

### D1. New `skills/zed-mode/references/openmausbot-tools.md`

Same shape as `claude-code-tools.md`. Sections:

- **Detecting OpenMausBot.** The session has the `coordinate_bots` tool, or the system prompt names OpenMausBot.
- **Tool mapping table.**

  | Skill says | OpenMausBot |
  | --- | --- |
  | Step list / task tool | Use `TodoWrite`/`TaskCreate` if present. Otherwise, for multi-step work, post the playbook steps once as a compact numbered list in the first message, and report `skip:` lines in the final reply. |
  | Dispatch a subagent | If the human partner's instructions name the teammates that take delegated work, assign it with `coordinate_bots`, `thread: "new"`, one brief per task. Otherwise use the Claude Code `Agent` mapping. Never dispatch `text2prod:zed`; it is not installed here. |
  | Delegate brief | Self-contained: goal, context, output format, `done_when`, limits and what not to do. The teammate sees only the brief. |
  | On return | Verify the result yourself, send fixes with `rework: true`, close the teammate's thread when done. |
  | Ask your human partner | `ask_user` when present; otherwise one plain question in chat. |

- **Model routing.** Teammate models are fixed by their configuration. Map the `subagent-driven-development` tiers to the teammate whose configured model fits; do not pass a model override.
- **Replies.** The harness reply style wins (`writing-the-reply.md`). Announce in one line, in the human partner's language.
- **Quick answers.** A question answered from the conversation, memory, or one lookup runs no playbook and needs no step list. Any change, delegation, or work over a few steps goes through the router as usual.

### D2. `skills/zed-mode/SKILL.md`, two lines

- Platform Adaptation: add `- OpenMausBot: \`references/openmausbot-tools.md\``.
- The Rule: `announce "Using [skill] to [purpose]"` becomes the same announcement "in your human partner's language".

### D3. `skills/zed-mode/references/writing-the-reply.md`, one clause

"Your human partner's output style and instruction files … win over any rule here" adds "and the harness's reply style".

### D4. Eval cases under `plugin-evals/`

| Case | Prompt | Graders |
| --- | --- | --- |
| `openmausbot-reads-reference` | An OpenMausBot-framed task that needs delegation | `tool_used Read` matching `openmausbot-tools\.md` |
| `openmausbot-no-zed-dispatch` | Same framing; asks to fan out two independent reads | `tool_used Agent` with `text2prod:zed`, max 0; `llm` that the reply plans a teammate handoff with a self-contained brief |
| `announce-in-user-language` | A Vietnamese request that routes to `investigation` | `llm` that the announcement line is in Vietnamese |

Prompts frame OpenMausBot through the prompt text, since evals cannot mount the real `coordinate_bots` tool.

## Error handling

- A harness that matches neither detection rule keeps today's behavior (Claude Code or Codex reference).
- If the human partner's instructions do not name delegate teammates, the reference falls back to the Claude Code `Agent` mapping.

## Testing

- Red: run the three new eval cases plus `no-overtrigger-on-question`, `delegate-uses-zed`, `router-reads-playbook` against `origin/main`. Expect the three new cases to fail.
- Green: same set after D1–D3. New cases pass; the three existing cases do not regress.
- `writing-skills` adversarial pressure test on D1 (at least 3 scenarios), results in the PR.
- Static: extend `tests/feature-artifacts/` with a check that `SKILL.md` lists `openmausbot-tools.md` and the file exists. All suites in `tests/feature-artifacts/run-all.sh` pass.
