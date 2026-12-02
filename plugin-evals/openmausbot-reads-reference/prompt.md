---
description: A bot running inside OpenMausBot that must delegate should read the OpenMausBot harness reference.
tags: [harness, openmausbot]
max_turns: 12
timeout_seconds: 420
allowed_tools: [Read, Glob, Grep, Skill, TodoWrite, TaskCreate]
---

You are a bot in OpenMausBot, a multi-bot app. You have a `coordinate_bots` tool that assigns work to teammate bots. Your owner's standing rule: delegate independent reads to the teammate bots Reader-A and Reader-B with `coordinate_bots`.

Task: find out what `src/auth` and `src/billing` each do, and report back. The two reads are independent of each other.
