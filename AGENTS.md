# 🏭 Faena — Agent adapter (`AGENTS.md`)

This repository has **one protocol**: [`PROTOCOL.md`](PROTOCOL.md), at the root.

**Before acting, read `PROTOCOL.md` fully.** It holds the repo map, non-negotiable invariants (`Proyecto/` isolation, TDD, Git identity, skills), the 5-step flow, and the full command surface.

## Rule for this file

Do not copy rules here. This file is an **adapter**: if the flow changes, edit `PROTOCOL.md` and leave this file alone. `scripts/validate-faena.ps1` fails if this adapter stops pointing at `PROTOCOL.md`.

## Host notes

- `AGENTS.md` is loaded automatically by Cursor, Claude Code, Codex, Gemini CLI, OpenCode, and DeepSeek Harness.
- Subagents and delegates do **not** inherit this file: pass them the path (or contents) of `PROTOCOL.md`.
- Commands are dragged into chat: `@commands/...`, `@tasks/task-.../...`.

## Shortcuts

| Need | Read |
| :--- | :--- |
| Flow, phases, and invariants | `PROTOCOL.md` |
| TDD discipline (RED-GREEN-VERIFY) | `rules/process-task-list.md` |
| Stack rules (web, Angular, .NET) | `rules/README.md` |
| Which skill to use before writing code | `rules/skills-routing.md` + `skills/README.md` |
| Company standards | `rules/project/` |
| Org chart and handoffs | `tasks/context/team-context.md` |
