---
name: switch-tenant
description: Queries or changes the active Faena tenant to direct context and ticket execution to the selected client.
agent: agents/design/project-context-analyst.md
tools: Read, Write, Bash, LS
---

# 🔄 Command: switch-tenant (Change Active Tenant)

Use this command to switch between isolated companies or projects within Faena.

---

## 🎯 Instructions for the Assistant

When the user invokes `@commands/switch-tenant.md [tenant-name]`:

1. **If no name is provided:**
   - List existing tenants under `tenants/` and show which is active per `.active-tenant`.
2. **If a name is provided:**
   - Verify that `tenants/<tenant-name>/` exists.
   - Update the `.active-tenant` file at the root with the selected tenant name.
   - Confirm the change by stating that the orchestrator and dashboard now operate on:
     - `tenants/<tenant-name>/context/`
     - `tenants/<tenant-name>/Proyecto/`
     - `tenants/<tenant-name>/tasks/`