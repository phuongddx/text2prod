### Bug fix

Before searching files or giving a fix, put these six tasks in the task tool or show them in chat. Even for a self-contained snippet, invoke the `systematic-debugging` skill before diagnosing it.

1. Reproduce it yourself on the user's surface.
2. Run the `systematic-debugging` skill to confirm the root cause.
3. Capture a failing regression case.
4. Plan and implement the fix.
5. Recheck the original failure on the same surface.
6. Run the `verification-before-completion` skill, then `playbooks/opening-a-pr.md`.

**How to work the list**

Be scientific. Every shipped line traces to runtime evidence. A belt-and-suspenders change that "might help" is a hypothesis, not a fix, and does not ship. When evidence refutes a hypothesis, revert what it motivated. The smallest change the evidence justifies ships (`principles/references/laziness-protocol.md`).

- **Reproduce.** Use the test runner, CLI, browser or simulator. Synthesize the trigger, tighten conditions or instrument until it fires. Ask the user to reproduce only after exhausting the available options and explaining what blocked you.
- **Diagnose.** Delegate large investigations while staying in the lead. Pick the observation that eliminates the most hypotheses. Add logging when state is unclear. Confirm the surviving mechanism with runtime evidence before planning the fix (`principles/references/fix-root-causes.md`).
- **Capture.** Use the `test-driven-development` skill or, when no cheap test path exists, a one-off script that fails on the bug. Commit the failing case before the fix. Skipping it needs your human partner's OK (`principles/references/sequence-verifiable-units.md`).
- **Implement.** If the fix crosses a function boundary, run the `brainstorming` skill first. Make fixes of a few lines yourself. For larger fixes, give a `zed` subagent the file paths, named data shape and success criteria. Where unavailable, tell the default subagent to read the `test-driven-development` and `verification-before-completion` skills first.
- **Recheck.** The original repro must pass. Flag inconclusive results and checks on the wrong surface. Unit tests alone establish only the branch behavior they exercise (`principles/references/prove-it-works.md`).

**Reply:** what was broken, root cause, fix, how you verified. Paste failing-then-passing repro output verbatim.
