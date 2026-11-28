# GEMINI.md — Adaptador para Gemini / Antigravity

Fuente única de verdad: [`PROTOCOL.md`](PROTOCOL.md). **Léelo completo antes de actuar.**

## Notas de este host

- Gemini CLI y Antigravity cargan `GEMINI.md`; el contenido normativo vive en `PROTOCOL.md`, no aquí.
- Los comandos llegan por el chat (`@commands/...`, `@tasks/task-.../...`); no hay CLI propia que invocar.
- Tu ventana de contexto es amplia: puedes leer `PROTOCOL.md` y el `SKILL.md` del dominio en la misma sesión sin problema.
- Antigravity no usa `.claude/` ni `.codex/`: tras editar archivos del harness corre `.\scripts\validate.cmd`, y antes de `commit`/`push` en `Proyecto/` aplica las mismas guardas de `PROTOCOL.md` §2.5 y `rules/web.md`.

## Atajos

| Necesitas | Lee |
| :--- | :--- |
| Flujo de 5 pasos | `PROTOCOL.md` §3 |
| Disciplina TDD | `rules/process-task-list.md` |
| Reglas por stack (web, Angular, .NET) | `rules/README.md` |
| Skills por dominio | `rules/skills-routing.md` + `skills/README.md` |
| Estándares de la empresa | `rules/project/` |
