# CLAUDE.md — Adapter for Claude Code

Single source of truth: [`PROTOCOL.md`](PROTOCOL.md). **Read it fully before acting**; this file does not repeat its rules.

## Host notes

- Claude Code loads `CLAUDE.md` automatically every session.
- `CLAUDE.md` is **not** inherited by subagents: when delegating, pass them the path or contents of `PROTOCOL.md`.
- Plan mode and `TodoWrite` are welcome for organizing work, but the plan must respect `PROTOCOL.md` §2 invariants.
- If the project defines `AGENTS.md`, both point at the same protocol: there are not two versions to reconcile.

## Shortcuts

| Need | Read |
| :--- | :--- |
| 5-step flow | `PROTOCOL.md` §3 |
| TDD discipline | `rules/process-task-list.md` |
| Stack rules (web, Angular, .NET) | `rules/README.md` |
| Domain skills | `rules/skills-routing.md` + `skills/README.md` |
| Company standards | `rules/project/` |
