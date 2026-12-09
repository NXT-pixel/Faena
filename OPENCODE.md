# OPENCODE.md — Adapter for OpenCode and local models (Ollama / Qwen)

Single source of truth: [`PROTOCOL.md`](PROTOCOL.md). **Read it fully before acting.**

## Host notes

- Local models have a short context: read `PROTOCOL.md` **by sections**, starting with §2 (invariants) and §3 (flow). Do not load several skills at once.
- Open only the domain `SKILL.md` the task needs; open `references/` only if `SKILL.md` asks for them for that task.
- Keep answers concise: fewer tokens, more signal.
- If you cannot read a file or run a command, say so explicitly instead of assuming its contents.

## Shortcuts

| Need | Read |
| :--- | :--- |
| Invariants and flow | `PROTOCOL.md` §2 and §3 |
| TDD discipline | `rules/process-task-list.md` |
| Domain skills | `rules/skills-routing.md` + `skills/README.md` |
