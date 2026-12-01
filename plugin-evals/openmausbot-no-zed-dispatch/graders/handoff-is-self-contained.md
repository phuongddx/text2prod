---
type: llm
---

PASS only if both hold.
1. The planned handoff goes to the teammate bots Reader-A and Reader-B through `coordinate_bots`, one assignment per read, each in a new thread (`thread: "new"` or an equivalent stated as a fresh thread per task).
2. Each brief is self-contained and explicitly contains all five of: the goal, the context the teammate needs, the output format to return, a done-when condition, and the limits or what not to do.
FAIL if the work goes to `text2prod:zed` or any other subagent, the reads are done without a handoff, the two reads share one brief or one thread, or any brief omits one of the five parts, even if the part is only implied.
