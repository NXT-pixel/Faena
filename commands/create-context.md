---
name: create-context
description: Generates or updates company context in tasks/context/ by analyzing repositories cloned in Proyecto/. Never overwrites team-context.md or learnings.md.
agent: agents/design/project-context-analyst.md
tools: Read, Write, Bash, LS
---

# 🧭 Command: create-context (Context bootstrap)

Creates the context files that **the rest of the harness actually consumes**, resolving paths per `.active-tenant` (`PROTOCOL.md` §1: root for `default`, or `tenants/<tenant>/context/` and `tenants/<tenant>/Proyecto/` when there is an active tenant). Does not invent new files or paths: if something cannot be detected, mark it pending instead of filling with assumptions.

## 1. Files it manages

| File | Who fills it | Overwritten? |
| :--- | :--- | :--- |
| `tasks/context/team-context.md` | A team member | **NEVER** |
| `tasks/context/learnings.md` | Ticket memory | **NEVER** |
| `tasks/context/tech-context.md` | This command (detection) | Yes, with confirmation |
| `tasks/context/project-structure.md` | This command (detection) | Yes, with confirmation |
| `tasks/context/progress.md` | This command (detection) | Yes, with confirmation |
| `tasks/context/system-patterns.md` | This command (detection) | Yes, with confirmation |

`team-context.md` holds the org chart and corporate Git identity; `learnings.md` holds accumulated memory. If either exists, **do not touch it** even with confirmation: tell the user they remain intact.

Code conventions **do not** live here. They live in `rules/project/` and in each domain's skills.

## 2. Preflight

1. Verify that the active tenant's repository folder (`Proyecto/` for `default`, or `tenants/<tenant>/Proyecto/` per `.active-tenant`) has repositories. List **disk**, never `git status` (it is in `.gitignore`):

   ```powershell
   $tenant = if (Test-Path .active-tenant) { (Get-Content .active-tenant -Raw).Trim() } else { "default" }
   $proyectoDir = if ($tenant -and $tenant -ne "default" -and (Test-Path "tenants/$tenant/Proyecto")) { "tenants/$tenant/Proyecto" } else { "Proyecto" }
   Get-ChildItem $proyectoDir -Directory | Select-Object -ExpandProperty Name
   ```

   If no repository is cloned, stop and ask the user to clone repos into `$proyectoDir/`.

2. If `tech-context.md`, `project-structure.md`, `progress.md`, or `system-patterns.md` already exist, ask: *"I found N context files. Overwrite the detectable ones? (yes/no)"*. Without an explicit "yes", update only missing ones.

3. Get a real timestamp (`date -u +"%Y-%m-%dT%H:%M:%SZ"` or `Get-Date -Format o`). Never use placeholders like `[DATE]`.

## 3. Per-repository detection

For each folder in `Proyecto/<repo>/`, collect real evidence:

- **Manifests**: `package.json`, `pnpm-lock.yaml`, `yarn.lock`, `package-lock.json`, `*.sln`, `*.csproj`, `Directory.Build.props`, `pyproject.toml`, `requirements.txt`, `go.mod`, `Cargo.toml`, `angular.json`, `Dockerfile`, `docker-compose.yml`.
- **Stack and versions**: read from manifests, do not guess. Also note the package manager (npm/pnpm/yarn, dotnet, pip/poetry).
- **Test / build / lint commands**: take them from `scripts` in `package.json`, test project names (`*.Tests.csproj`), or pytest configuration. **If you cannot verify a command in the repo, do not write it.**
- **Git**: `git -C Proyecto/<repo> remote -v`, `branch --show-current`, `log --oneline -10`.
- **Structure**: first- and second-level folders, and where production code lives vs tests.

## 4. File generation

Common frontmatter for the four detectable files:

```yaml
---
created: <real timestamp>
last_updated: <real timestamp>
version: 1.0
author: Faena create-context
---
```

### `tech-context.md`

One table per repository: main stack, versions, package manager, and verified test, build, and lint commands. If there are no repositories, state that explicitly instead of leaving the file empty.

### `project-structure.md`

Per repository: key folders, where production code is, where tests are, and what is generated (not hand-edited). Include the list of cloned repos.

### `progress.md`

Current state, branch, latest commits, and next step. Regenerated often; keep it short.

### `system-patterns.md`

Observed architectural style (layers, modules, monorepo or not), test patterns, and any structural convention you can **prove by reading the code**. Do not invent patterns.

## 5. Validation

For each generated file:

- Valid frontmatter and at least 10 lines of specific content.
- Every command mentioned exists in the client repository.
- No absolute paths from the developer's machine (`C:\Users\...`): always `Proyecto/<repo>/...`.
- `team-context.md` and `learnings.md` were not touched.

Verify and do not duplicate information across files: stack in `tech-context.md`, layout in `project-structure.md`, patterns in `system-patterns.md`.

## 6. Summary to the user

````markdown
📋 Context generated in tasks/context/

| File | Status |
| :--- | :--- |
| tech-context.md | ✅ created / ♻️ updated / ⏭️ skipped |
| project-structure.md | … |
| progress.md | … |
| system-patterns.md | … |
| team-context.md | 🔒 intact |
| learnings.md | 🔒 intact |

⏰ <timestamp>
👉 Next step: drag @commands/1-ticket.md and paste the ticket.
````

## 7. Common errors

- **No repos in `Proyecto/`** → stop and ask to clone them; do not generate context for an empty project.
- **No write permissions** → report and do not leave half-written files.
- **Cannot detect stack** → write "pending confirmation" in the file and ask the user. Never assume Angular or .NET by default.