---
name: create-tenant
description: Initializes a new tenant (company, client, or isolated project) under tenants/<name>/ with its own context, rules, tasks, and isolated Proyecto/ repository space.
agent: agents/design/project-context-analyst.md
tools: Read, Write, Bash, LS
---

# 🏢 Command: create-tenant (Initialize New Tenant)

Use this command to create a fully isolated workspace for a new client or project without cloning another Faena repository.

---

## 🎯 Instructions for the Assistant

When the user invokes `@commands/create-tenant.md <tenant-name>`:

1. **Name validation:**
   - Convert the name to a lowercase slug (e.g. `fintech-corp`, `ecommerce-v2`).
2. **Run or create:**
   - Run the initialization script:
     ```powershell
     powershell -NoProfile -ExecutionPolicy Bypass -File scripts/create-tenant.ps1 -TenantName "<tenant-name>"
     ```
   - Or create the structure directly under `tenants/<tenant-name>/`:
     - `context/` (`team-context.md`, `tech-context.md`, `project-structure.md`, `learnings.md`, `progress.md`, `system-patterns.md`)
     - `context/artifacts/` (loose `.md` documents created by agents, `PROTOCOL.md` §2 invariant 10)
     - `rules/` (`company-standards.md`)
     - `tasks/`
     - `Proyecto/`
3. **Response to the user:**
   - Report paths created under `tenants/<tenant-name>/`.
   - Remind them to clone client repositories into `tenants/<tenant-name>/Proyecto/<repo>/`.
   - Give the command to activate it: `@commands/switch-tenant.md <tenant-name>`.