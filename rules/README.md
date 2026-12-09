# 📏 Harness rules

Rules are **operational instructions**, not domain knowledge—that lives in [`skills/`](../skills/). `PROTOCOL.md` §2 invokes them as the source of invariants; this index says which applies and when to read it.

> **Note for Claude Code, Codex, Gemini CLI, and OpenCode:** these hosts ignore Cursor's `globs:` frontmatter. **Do not expect auto-load by glob**: before designing or editing code, consult the tables below and explicitly read the rules that match the repository stack.

## Core (used by the ticket flow)

| Rule | What it enforces | When to read |
| :--- | :--- | :--- |
| [`process-task-list.md`](process-task-list.md) | RED → GREEN → VERIFY, repo-defined gates, and prohibitions (do not weaken tests) | When executing each `taskNN-*.md` |
| [`skills-routing.md`](skills-routing.md) | Open the domain `SKILL.md` before writing code | Before implementing |
| [`project/`](project/) | Company standards. Highest priority; `company-standards.md` is the starting point | Before designing the TRD |
| [`security/`](security/) | OWASP, secrets, and pre-commit checklist (`security.md`, `angular-security.md`, `csharp-security.md`) | Before commit or review |
| [`code-review/code-review.md`](code-review/code-review.md) | Code review criteria | In step 5 |

## By stack (apply according to the client repo)

| Rule | When to read |
| :--- | :--- |
| [`web.md`](web.md) | Any web/frontend code (HTML, CSS/SCSS, TS/JS, React, Next.js, Angular, Vue) |
| [`angular.md`](angular.md) | Angular repos (combine with `web.md` and `security/angular-security.md`) |
| [`dotnet.md`](dotnet.md) | .NET / C# repos (combine with `security/csharp-security.md`) |
| [`abp.md`](abp.md) | Projects on ABP Framework |
| [`python-maf-azurefunctions.md`](python-maf-azurefunctions.md) | Python MAF on Azure Functions |
| [`local-dev-docker.md`](local-dev-docker.md) | Running client repo containers in `Proyecto/` |

## Cross-cutting

| Rule | When to read |
| :--- | :--- |
| [`no-meta-commentary.md`](no-meta-commentary.md) | When writing documentation or comments: usage value, not creation history |

## How to add a rule

1. A `.md` in `rules/` — or in `rules/project/` if company-specific.
2. If it applies only to certain paths, note the glob in front matter (`globs:`). Document the intent even if hosts without glob rely on this index.
3. Add it to the table above. If it is not in this index, nobody will read it.

> Short-lived style rules with no reference from any command are debt: either index them here or delete them.