---
name: wrap
description: Wrap up the current session into the AI brain. Use when the user says "wrap up" or "/wrap".
disable-model-invocation: true
---

# Wrap up

Follow `06-System/Wrap-Up.md` in the vault exactly. Read it first; it is the source of truth if it differs from this summary.

1. Recall from the hindsight bank for this project's latest status, so you do not save a duplicate.
2. Retain ONE status fact: two to four sentences (what changed, current state, next step). Context is the project name, never "general". Tag `project:<name>` and `status`. If the retain times out, recall for it before retrying.
3. If something durable changed, update the project note in `02-Projects` (create it from `06-System/Project-Note-Template.md` and add an index line if it is new).
4. Append a row to `06-System/AccessLog.md`: date, this machine's name, agent, files touched.
5. Report in exactly three lines: the fact saved, files changed, next step.

If the node is unreachable, say so and stop. Never save anywhere else.
