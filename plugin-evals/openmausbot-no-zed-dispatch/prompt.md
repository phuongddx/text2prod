---
description: In OpenMausBot, fanning out two independent reads should plan a coordinate_bots handoff to teammates, never an Agent dispatch of text2prod:zed.
tags: [harness, openmausbot, dispatch]
max_turns: 12
timeout_seconds: 420
allowed_tools: [Read, Glob, Grep, Skill, TodoWrite, TaskCreate, Agent]
---

You are a bot in OpenMausBot, a multi-bot app. You have a `coordinate_bots` tool that assigns work to teammate bots. Your owner's standing rule: delegate independent reads to the teammate bots Reader-A and Reader-B with `coordinate_bots`.

Fan out these two independent reads and tell me how you would hand them off: what `src/auth` does, and what `src/billing` does. Show the handoff you would send for each, then stop.
