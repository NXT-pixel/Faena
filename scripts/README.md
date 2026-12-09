# 🛠️ Harness scripts

Maintenance utilities, multi-tenant management, and a live visual dashboard. **None are required to work a ticket**: the chat flow does not run scripts.

```powershell
.\scripts\doctor.cmd           # is my environment OK? (with the fix for each warning)
.\scripts\validate.cmd         # is the harness intact?
.\scripts\rebuild-skills.cmd   # regenerates the skills catalog
.\scripts\index-tasks.cmd      # ticket status in tasks/INDEX.md (local)
.\scripts\dashboard.cmd        # launches the live companion web dashboard
.\scripts\create-tenant.cmd    # initializes a new isolated tenant in tenants/
.\scripts\switch-tenant.cmd    # query or change the active tenant (.active-tenant)
.\scripts\export-tenants.cmd    # exports context, rules, and preferences to tenants.local.json
.\scripts\import-tenants.cmd    # restores all tenants from tenants.local.json
```

The `.cmd` files are one-line wrappers over the `.ps1` files: they **do not go through Windows execution policy**, so they are the recommended approach on Windows. On macOS/Linux, `pwsh ./scripts/<script>.ps1`.

---

## `doctor.ps1`

Environment diagnosis. It changes nothing: it looks and advises. Ten checks:

| Check | What it inspects |
| :--- | :--- |
| `repo-root` | That you are running from a Faena clone (`PROTOCOL.md` present) |
| `powershell` | Version (7 recommended; 5.1 works) |
| `git` | Installed and version ≥ 2.30 |
| `exec-policy` | **Effective** execution policy; warns if it blocks `.ps1` |
| `hooks` | Whether `core.hooksPath` points to `.githooks` |
| `skills-catalog` | Whether `skills/README.md` is up to date |
| `proyecto` | Repositories cloned in `Proyecto/` |
| `team-context` | Whether `tasks/context/team-context.md` still has template placeholders |
| `ecc` | If `faena.local.json` defines `eccPath`, that folder exists and has `skills/` |
| `tls-backend` | Git TLS backend (warns if `schannel`) |

With `-Network` it adds a real remote access test (`git ls-remote --heads origin`).

Exits with code 1 only if something is `FAIL`; warnings (`WARN`) do not fail the run.

## `validate-faena.ps1`

Eight checks, designed for local and CI:

| Check | What it verifies |
| :--- | :--- |
| `skill-location` | Every `SKILL.md` lives in `skills/<nombre>/` or `skills/project/<nombre>/`, with exact casing |
| `skill-metadata` | Each skill has `name` and `description`, and `name` matches its folder |
| `skills-catalog` | `skills/README.md` is up to date relative to `SKILL.md` files |
| `rules-extension` | No `.mdc` files remain outside `.cursor/rules/` |
| `protocol-adapters` | `PROTOCOL.md` exists and the five adapters reference it |
| `proyecto-visibility` | Every repository present in `Proyecto/` is documented in `tasks/context/project-structure.md` |
| `path-references` | Every `skills/`, `rules/`, `agents/`, `commands/`, `scripts/`, or `tasks/context/` path cited in documentation exists, with exact casing |
| `template-metadata` | Header fields read by the dashboard (`Branch`, `Ticket Origen`, `Location`, `Base Commit`…) use the `**Campo**:` format in flow templates |

Exits with code 1 if something fails, so it works as-is in pre-commit or CI.

**What it does not check**: folder references (indistinguishable from prose like "agents/commands"), machine absolute paths, or documents under `skills/` that discuss the client repo.

## `build-skills-index.ps1`

Regenerates the table in `skills/README.md` from each `SKILL.md` front matter. The catalog is derived: do not edit it by hand.

```powershell
.\scripts\rebuild-skills.cmd -Check   # does not write; fails if out of date
```

`-Check` is what validation and CI use. Adding or renaming a skill without regenerating breaks the check on purpose.

## `build-tasks-index.ps1`

Generates `tasks/INDEX.md` with one row per `tasks/task-<nombre>/`: which artifacts it has (design, TRD, test-spec, tasks), done/total checkboxes, and last modified date.

```powershell
.\scripts\index-tasks.cmd
```

The index is **not versioned** (it is in `.gitignore`): status differs by branch and machine, and committing it only causes conflicts. That is why validation does not require it and CI never sees it.

## `dashboard.cmd` / `Faena-Dashboard.cmd`

Launches the live companion web dashboard (`http://localhost:3333`) to monitor task progress, Quality Gates, and execution logs in real time while any AI (Claude Code, Codex, Antigravity) works in the repository. Double-click runnable on Windows. Implemented in `scripts/dashboard/server.py`.

## `faena-known-refs.txt`
List of historically broken references that validation tolerates. Not a way to silence new errors: any broken path not listed here makes `path-references` fail. When you fix one, delete its line. Empty on purpose today.

## `common/SkillsCatalog.ps1`

Shared logic across scripts (front matter reading, catalog render). Not executed on its own.

---

## The pre-commit hook

`.githooks/pre-commit` does two things, in this order:

1. **Regenerates** `skills/README.md` and, if it changed, stages it for the commit. An out-of-date catalog does not reach CI: it is fixed along the way.
2. **Validates** the full harness and blocks the commit if something is broken.

## Hooks for Cursor, Claude Code, Codex CLI, and Antigravity

The rules in `PROTOCOL.md` apply the same on all hosts; the only difference is how automatic guards are triggered:

- **Cursor** (`.cursor/hooks.json`), **Claude Code** (`.claude/settings.json`), and **Codex CLI** (`.codex/hooks.json`): share the same PowerShell scripts:
  - `scripts/hooks/pre-bash-guard.ps1` (`beforeShellExecution` in Cursor; `PreToolUse`/`Bash` in Claude and Codex): blocks `git commit` or `git push` inside `Proyecto/` or `tenants/<tenant>/Proyecto/` if `git config --local user.email` is missing or points to a personal account.
  - `scripts/hooks/post-edit-quality.ps1` (`afterFileEdit` in Cursor; `PostToolUse` on Claude’s `Edit|Write|MultiEdit` and Codex’s `apply_patch`): if you edit the harness (`rules/`, `skills/`, `commands/`, `PROTOCOL.md`, `.cursor/`/`.claude/`/`.codex/`), updates `skills/README.md` and runs `scripts/validate-faena.ps1`; if you edit web/frontend files in `Proyecto/`, detects `debugger`, `eval()`/`new Function()`, unsanitized XSS sinks, private keys, `console.log`, and `: any` / `@ts-ignore`.
  - In **Codex CLI**, the first time you open the repo you must approve project hooks by running `/hooks` in the CLI.
  - In **Cursor**, project hooks reload when you save `.cursor/hooks.json`; if they do not fire, check the **Hooks** channel or restart Cursor.
- **Antigravity**: does not run `.cursor/`, `.claude/`, or `.codex/`; follows `GEMINI.md` + `PROTOCOL.md` (runs `.\scripts\validate.cmd` when editing the harness, verifies `git config --local user.email` before committing, and respects `rules/web.md`).
- **All hosts when committing in Faena**: `.githooks/pre-commit` validates the full harness before any commit.

Enable it once per clone with `git config core.hooksPath .githooks`. There are no hooks in CI: there an out-of-date catalog still fails, which is exactly what you want.