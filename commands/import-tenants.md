---
name: import-tenants
description: Restores tenant configuration, corporate context, rules, and preferences from tenants.local.json after cloning Faena on a new machine.
agent: agents/design/project-context-analyst.md
tools: Read, Write, Bash, LS
---

# 📥 Command: import-tenants (Restore Tenant Configuration)

Restores all your tenants, contexts, corporate standards, and workspaces from a previously exported `tenants.local.json` file.

Lets you clone Faena on a new machine and resume work immediately without reconfiguring anything and without uploading confidential information to the Git repository.

---

## 🎯 Instructions for the Assistant

When the user invokes `@commands/import-tenants.md`:

1. **Run the script:**
   - On Windows (PowerShell / CMD):
     ```powershell
     powershell -NoProfile -ExecutionPolicy Bypass -File scripts/import-tenants.ps1
     ```
     or double-click `scripts/import-tenants.cmd`.
   - On Linux / macOS:
     ```bash
     ./scripts/import-tenants.sh
     ```
   - Or from the Companion Dashboard: click **📥 Import** (you can drag the file or restore from the root).

2. **Optional parameter (-CloneRepos):**
   - If `-CloneRepos` is added, the script will try to automatically clone repositories that have `remote_url`.

3. **Result:**
   - Restores `tenants/<slug>/context/` (including `adrs/` and `artifacts/`), `rules/`, `tasks/`, `Proyecto/`.
   - Activates the last selected tenant in `.active-tenant`.
   - Tell the user that all tenants are ready.