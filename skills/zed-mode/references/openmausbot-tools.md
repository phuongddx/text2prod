# OpenMausBot tool mapping

OpenMausBot runs each bot as a coding-agent session in a multi-bot chat.
You are in it when your session has the `coordinate_bots` tool, or your
system prompt names OpenMausBot. Skills name tools generically. Here:

| Skill says | OpenMausBot |
| --- | --- |
| Step list / task tool | `TodoWrite` or `TaskCreate` when the session has one. Otherwise, for multi-step work, post the playbook steps once as a compact numbered list in your first message, and report each `skip:` line in the final reply. |
| Dispatch a subagent | When your human partner's instructions name the teammates who take delegated work, assign it with `coordinate_bots`, `thread: "new"`, one brief per task. Otherwise use the `Agent` mapping in `claude-code-tools.md`. Never dispatch `text2prod:zed`, it is not installed here. |
| Delegate brief | Self-contained. State the goal, the context the teammate needs, the output format to return, a done-when condition, and the limits and what not to do. The teammate sees only the brief. |
| On return | Verify the result yourself. Send fixes with `rework: true`. Close the teammate's thread when the task is done. |
| Ask your human partner | `ask_user` when present. Otherwise one plain question in chat. |

## Model routing on dispatch

Each teammate's model is fixed by its configuration. Map the Model
Selection tiers of `subagent-driven-development` to the teammate whose
configured model fits the tier. Do not pass a model override.

## Replies

The harness's reply style wins over `writing-the-reply.md`. Announce the
skill in one line, in your human partner's language.

## Quick answers

A question you can answer from the conversation, from memory, or with one
lookup runs no playbook and needs no step list. Any change, any
delegation, and any work over a few steps goes through the router as
usual.
