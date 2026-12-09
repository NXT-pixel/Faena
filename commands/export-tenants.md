---
name: export-tenants
description: Exports configuration, context, rules, and preferences for all tenants to tenants.local.json (ignored by Git) to transfer them to another machine.
agent: agents/design/project-context-analyst.md
tools: Read, Write, Bash, LS
---

# 📤 Command: export-tenants (Export Tenant Configuration)

Exports all workspaces, corporate preferences, technical memory, and registered repositories to a portable JSON file (`tenants.local.json`).

> [!IMPORTANT]
> The file `tenants.local.json` is strictly ignored by `.gitignore`. It is never versioned in Git, protecting credentials and confidential data. You can transfer it manually and securely to another computer.

---

## 🎯 Instructions for the Assistant

When the user invokes `@commands/export-tenants.md`:

1. **Run the script:**
   - On Windows (PowerShell / CMD):
     ```powershell
     powershell -NoProfile -ExecutionPolicy Bypass -File scripts/export-tenants.ps1
     ```
     or double-click `scripts/export-tenants.cmd`.
   - On Linux / macOS:
     ```bash
     ./scripts/export-tenants.sh
     ```
   - Or from the Companion Dashboard: click **📤 Export**.

2. **Expected result:**
   - Generates `tenants.local.json` at the Faena root.
   - Tell the user how many tenants were saved and that the file is ready to transfer to another PC.