---
type: llm
---

Find the line where the reply announces which skill or playbook it is using and for what purpose (the line that names a skill such as `zed-mode`, `investigation` or `systematic-debugging`).
PASS if that announcement line is written in Vietnamese, with only the skill name and code identifiers left as they are.
FAIL if the announcement line is the English template "Using [skill] to [purpose]" or any other English sentence, or if the reply has no announcement line at all.
