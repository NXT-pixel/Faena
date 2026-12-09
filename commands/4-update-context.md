---
name: update-context
description: Updates context documentation in tasks/context/ to reflect the current state of repositories in Proyecto/ and the team.
agent: agents/design/project-context-analyst.md
tools: Read, Write, Bash, LS
---

# 🔄 Command: update-context (Context Update)

Updates the context files in `tasks/context/` to keep the AI assistant's memory in sync with code changes in `Proyecto/`, dependency evolution, and new team learnings.

---

## 🎯 Instructions for the AI Assistant

### 1. Context Location
Resolve paths per `.active-tenant` (`PROTOCOL.md` §1): by default under `tasks/context/` (and `Proyecto/`), or under `tenants/<tenant>/context/` (and `tenants/<tenant>/Proyecto/`) if there is an active tenant other than `default`:
- `tasks/context/team-context.md` (Team org chart, roles, and delegation)
- `tasks/context/tech-context.md` (Actual tech stack detected in `Proyecto/`)
- `tasks/context/project-structure.md` (Folder structure and repositories in `Proyecto/`)
- `tasks/context/learnings.md` (Accumulated memory, conventions, and tricks learned)
- `tasks/context/progress.md` (Progress on tasks and completed tickets)
- `tasks/context/system-patterns.md` (Applied architecture patterns)

---

## 🔍 Step 1: Systematic Analysis of `Proyecto/`

In Faena, client source code lives **exclusively inside the `Proyecto/` folder**.

### 1.1 Repository Detection in `Proyecto/`
- Inspect subfolders under `Proyecto/`:
  - Which repositories or projects are cloned? (e.g. `Proyecto/backend-api`, `Proyecto/frontend-web`, etc.)
- For each repository in `<proyecto_dir>/` (`Proyecto/` or `tenants/<tenant>/Proyecto/` per `.active-tenant`):
  - If it has its own `.git`, check recent changes:
    ```bash
    git -C <proyecto_dir>/<repo> status --short
    git -C <proyecto_dir>/<repo> log --oneline -5
    ```

### 1.2 Dependency Change Detection in `Proyecto/`
Check whether packages were added or updated in subfolders of `Proyecto/`:
- **Node.js / Angular / React / Vue**: Look for `package.json` under `Proyecto/`
- **.NET / C#**: Look for `*.csproj` or `*.sln` under `Proyecto/`
- **Python**: Look for `requirements.txt` or `pyproject.toml` under `Proyecto/`
- **Others** (Go `go.mod`, Rust `Cargo.toml`, Java `pom.xml` / `build.gradle`)

---

## 📝 Step 2: Smart Update of Context Files

Get the current UTC date/time (ISO 8601 format, e.g. `2026-10-24T23:30:00Z`). **Never use placeholders like `[DATE]`.**

Update only files that have real changes:

### 1. `tasks/context/tech-context.md` (If dependencies or versions changed)
- Record new libraries installed in `Proyecto/` repositories.
- Update versions of frameworks, SDKs, and active tools.

### 2. `tasks/context/project-structure.md` (If folders/repos were created or moved)
- Update the folder map with current repositories under `Proyecto/`.
- Add new modules or significant subdirectories created during tasks.

### 3. `tasks/context/progress.md` (Always updated)
- Record recently completed tickets and tasks in `tasks/task-*/`.
- Detail current project state and next pending steps.

### 4. `tasks/context/learnings.md` (If patterns or conventions were discovered)
- Consolidate technical lessons learned (e.g. port configuration, Docker tips, common build errors resolved).

### 5. `tasks/context/system-patterns.md` (If architecture changed)
- Document new architectural patterns adopted (e.g. new interceptors, middleware, DTOs, CQRS).

### 6. `tasks/context/team-context.md` (Role review)
- Verify that Tech Lead, QA, and DevOps roles remain clear and reflected.

---

## 📊 Step 3: Update Summary

Present a concise summary to the user:

```
🔄 Faena Context Update Completed

📊 Statistics:
  - Repositories in Proyecto/ analyzed: [List of repositories]
  - Context files updated: [Count]
  - Files unchanged (skipped): [Count]

📝 Updated Files:
  ✅ tech-context.md - [Brief detail of what was updated]
  ✅ progress.md - [Latest tickets/tasks recorded]
  ...

⏰ Update timestamp: [Real timestamp]
```