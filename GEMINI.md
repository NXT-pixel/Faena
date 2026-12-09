# GEMINI.md — Adapter for Gemini / Antigravity

Single source of truth: [`PROTOCOL.md`](PROTOCOL.md). **Read it fully before acting.**

## Host notes

- Gemini CLI and Antigravity load `GEMINI.md`; normative content lives in `PROTOCOL.md`, not here.
- Commands arrive via chat (`@commands/...`, `@tasks/task-.../...`); there is no separate CLI to invoke.
- Your context window is large: you can read `PROTOCOL.md` and the domain `SKILL.md` in the same session without trouble.
- Antigravity does not use `.cursor/`, `.claude/`, or `.codex/`: after editing harness files run `.\scripts\validate.cmd`, and before `commit`/`push` in `Proyecto/` apply the same guards from `PROTOCOL.md` §2.5 and `rules/web.md`.

## Shortcuts

| Need | Read |
| :--- | :--- |
| 5-step flow | `PROTOCOL.md` §3 |
| TDD discipline | `rules/process-task-list.md` |
| Stack rules (web, Angular, .NET) | `rules/README.md` |
| Domain skills | `rules/skills-routing.md` + `skills/README.md` |
| Company standards | `rules/project/` |
