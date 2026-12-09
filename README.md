# 🏭 Faena — Context harness for AI-assisted development

> Paste the ticket in the chat and the assistant works with your company’s real context: who decides what, which stack you use, which rules must not be broken, and which tests must pass.
> One repository that turns Cursor, Claude Code, Gemini, OpenCode, or any agent that reads `AGENTS.md` into an engineer who knows the organization and respects the team’s discipline.

---

## ⚡ Quick start (5 minutes)

```bash
git clone https://github.com/tu-usuario/Faena.git Mi-Empresa
cd Mi-Empresa
git clone git@github.com:empresa/backend-api.git Proyecto/backend-api   # one or more client repos

# Windows (.cmd wrappers bypass execution policy)
.\scripts\doctor.cmd
.\scripts\validate.cmd
# macOS / Linux
pwsh ./scripts/doctor.ps1
pwsh ./scripts/validate-faena.ps1
```

1. Fill in `tasks/context/team-context.md` (org chart **and** corporate Git identity).
2. Optional: `git config core.hooksPath .githooks` to validate —and auto-repair the catalog— on every commit.
3. Drag `@commands/0-verify-agent.md` into the chat: confirm the agent loaded the protocol.
4. Drag `@commands/1-ticket.md` into the chat and paste the ticket.

If `doctor` reports no failures and the smoke test returns `PROTOCOLO CARGADO: SÍ`, you’re up and running.

---

## 🎯 What Faena is

A **context harness**: the client’s code lives in `Proyecto/`, and everything else is the context the model needs to work like someone on the team.

- **One protocol, five adapters.** Policy (invariants, flow, commands) lives in [`PROTOCOL.md`](PROTOCOL.md). `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `OPENCODE.md`, and `.cursorrules` are ~20-line files that point there and add host-specific notes. When the flow changes, you edit a single file.
- **Multi-client isolation.** One tenant per company within the same clone (`tenants/<empresa>/`, with its context, rules, tasks, and `Proyecto/`), or one Faena clone per company if you prefer full separation. Client repos live in `Proyecto/` (or `tenants/<empresa>/Proyecto/`) and are in `.gitignore`. The client keeps its branches, remotes, and rules; Faena never mixes them.
- **Strict TDD.** Each ticket breaks down into tests that fail first (**RED**), minimal implementation (**GREEN**), and quality gates (**VERIFY**). Operational detail is in [`rules/process-task-list.md`](rules/process-task-list.md).
- **Domain knowledge.** 29 skills in [`skills/`](skills/), indexed by a generated catalog: the agent opens the right one before writing code.
- **Memory across tickets.** Conventions, pitfalls, and decisions accumulate in `tasks/context/learnings.md`, not in whoever closed the previous ticket.
- **Security review and handoff.** Before closing, the agent audits the `git diff`, verifies corporate Git identity, and delivers the test package for QA.

## 🚫 What it is NOT

- **Not a runtime or autonomous agent.** There is no server, proprietary SDK, or background process: the engine is the model you already use, in your editor or chat.
- **It does not run work on its own.** A person drags the commands; the agent does not start tickets alone.
- **It does not replace** your CI/CD, your linter, or your QA. Gates come from the client repo.
- **No Docker, database, or dependencies required.** The two scripts under `scripts/` maintain the harness, not part of a ticket’s flow.

---

## ✅ Requirements

| You need | Detail |
| :--- | :--- |
| **git** | 2.30 or newer |
| **Shell** | PowerShell 5.1+ (Windows) or `pwsh`/bash (macOS, Linux). Only for validation and catalog regeneration. |
| **An AI host** | Any from the table below. |
| **Docker** | Only if the client repository requires it. Faena does not use it. |

### Supported hosts

| Host | File it reads | How it gets the protocol |
| :--- | :--- | :--- |
| Cursor | `.cursorrules` (+ `AGENTS.md`) | automatic |
| Claude Code | `CLAUDE.md` (+ `AGENTS.md`) | automatic |
| Gemini CLI / Antigravity | `GEMINI.md` | automatic |
| OpenCode / local Ollama | `OPENCODE.md` | automatic |
| Codex, DeepSeek Harness, and other agents | `AGENTS.md` | automatic |
| ChatGPT, Windsurf, Copilot (web or without rules support) | — | **paste the contents of `PROTOCOL.md`** at the start of the chat |

---

## 🛠️ 5-minute setup

### 1. Clone Faena and the client repos

```bash
git clone https://github.com/tu-usuario/Faena.git Mi-Empresa
cd Mi-Empresa
git clone git@github.com:empresa/backend-api.git Proyecto/backend-api
git clone git@github.com:empresa/frontend-web.git Proyecto/frontend-web
```

You do not need to register repos in any file: the agent detects them by listing `Proyecto/` on disk.

### 2. Fill in `tasks/context/team-context.md` (required)

This is the only file you **must** write by hand. It contains:

- **Team**: Tech Lead, Product Owner, QA, and DevOps, and when to escalate to each.
- **Corporate Git identity**: `user.name` and `user.email` to use in `Proyecto/` repos.

Without the identity block, the protocol cannot verify commits and the agent will ask for it. Faena **must never** commit client code with a personal account.

### 3. Bootstrap the rest of the context

Drag into the chat:

```markdown
@commands/create-context.md
```

It analyzes `Proyecto/`, detects stack, package managers, and real test commands, and fills `tech-context.md`, `project-structure.md`, `progress.md`, and `system-patterns.md`.

`team-context.md` and `learnings.md` are **never** overwritten: they belong to the human team.

### 4. Validate the installation

```powershell
.\scripts\doctor.cmd      # environment diagnosis, with the fix for each warning
.\scripts\validate.cmd    # eight harness integrity checks
```

The eight checks: skill location and metadata, up-to-date catalog, no stray `.mdc` files, adapters pointing at `PROTOCOL.md`, `Proyecto/` repos documented in `project-structure.md`, path references exist, and a single format for dashboard header fields. Exits with code 1 if something is broken, so it works the same locally and in CI.

The `.cmd` wrappers exist so Windows execution policy does not block you: a `.cmd` does not consult it.

Optional but recommended:

```bash
git config core.hooksPath .githooks   # validates (and regenerates the catalog) before each commit
```

### 5. Choose a host and start

Open the repo in your editor and drag `@commands/0-verify-agent.md`: it is the smoke test that tells you whether the agent loaded the protocol before you find out mid-ticket.

---

## 🎫 Anatomy of a ticket

All artifacts for a ticket live together in `tasks/task-<nombre>/`:

| File | What it contains |
| :--- | :--- |
| `design-<nombre>.md` | Scope, acceptance criteria, people, and initial handoffs |
| `trd-<nombre>.md` | Architecture, affected modules, *Team Coordination & Handoffs* (QA and DevOps) |
| `test-spec-<nombre>.md` | Given-When-Then scenarios, success and edge cases |
| `task01-setup-*.md` | Scaffolding or dependencies, if applicable |
| `taskNN-red-*.md` | The test that must fail first |
| `taskNN-green-*.md` | Implementation + quality gates |
| `README.md` | Progress index with checkboxes and the repo’s **Quality Gates** section |

The TRD is the source of tasks: the agent does not add, reorder, or rename tasks on its own initiative.

---

## 🔄 The 5-step flow

```mermaid
flowchart TD
    T["🎫 You drag the ticket"] --> P1["1. 1-ticket<br/>design-<nombre>.md"]
    P1 --> P2["2. 2-create-trd<br/>trd + test-spec"]
    P2 --> P3["3. 3-create-tasks<br/>task01..taskNN + README"]
    P3 --> P4["4. Drag each task<br/>RED → GREEN → VERIFY in Proyecto/"]
    P4 --> P5["5. Security + QA handoff<br/>learnings.md"]
```

| Step | Drag | Result |
| :--- | :--- | :--- |
| 1 | `@commands/1-ticket.md` + the ticket | `design-<nombre>.md` |
| 2 | `@commands/2-create-trd.md tasks/task-<nombre>/design-<nombre>.md` | `trd-<nombre>.md` + `test-spec-<nombre>.md` |
| 3 | `@commands/3-create-tasks.md tasks/task-<nombre>/trd-<nombre>.md` | task files + `README.md` |
| 4 | `@tasks/task-<nombre>/taskNN-*.md` | code and tests in `Proyecto/<repo>/` |
| 5 | (close-out) | diff audit + handoff for QA |

In **step 4** the agent writes the test, runs it, and shows it fails for the right reason before implementing. If the test passes immediately, the test is wrong, not the requirement.

Optional and off the critical path: `commands/1b-design.md` (collaborative design), `commands/1c-decompose.md` (splits large specs into phases), `commands/4-update-context.md` (syncs context on close). The full list is in [`PROTOCOL.md`](PROTOCOL.md) §4.

---

## 🚨 Invariants that hurt most if ignored

1. **`Proyecto/**` is in `.gitignore`.** Never conclude it is empty from `git status`: list disk or read `tasks/context/project-structure.md`. Agents that filter by gitignore lie about this folder.
2. **Corporate Git identity before every commit.** `git config --local user.email` must match `tasks/context/team-context.md`. Never a personal account.
3. **No production code without a failing test first.** Weakening or skipping tests to get green is forbidden.
4. **Do not invent conventions.** If `rules/project/` is empty, the agent says so; it does not assume standards the repo does not define.

The rest is in [`PROTOCOL.md`](PROTOCOL.md) §2.

---

## 📁 Repository structure

```
Faena/
├── Proyecto/                   # 📁 Client code (ignored by Faena’s git)
│   └── <repo>/                 # One or more repos cloned here
│
├── tasks/
│   ├── README.md               # Folder convention and how to see status
│   ├── context/                # Live context (6 files) + artifacts/ (loose .md docs from agents)
│   │   ├── team-context.md     # Team, roles, and corporate Git identity
│   │   ├── tech-context.md     # Stack, versions, and real commands
│   │   ├── project-structure.md# Cloned repos and folder layout
│   │   ├── system-patterns.md  # Observed architectural patterns
│   │   ├── progress.md         # Current state and focus
│   │   └── learnings.md        # Ongoing memory across tickets
│   ├── tickets/                # Tickets saved for reference
│   └── task-<nombre>/          # All artifacts for a ticket, together
│
├── rules/                      # 📏 Rules and discipline
│   ├── README.md               # Index: which rule applies when
│   ├── project/                # Company standards (highest priority)
│   ├── security/               # OWASP, secrets, commit checklist
│   ├── skills-routing.md       # Requires reading the domain skill
│   ├── process-task-list.md    # TDD discipline RED → GREEN → VERIFY
│   └── <stack>.md              # Technical rules (angular, dotnet, abp, …)
│
├── skills/                     # 🧠 Domain technical knowledge (single source)
│   ├── README.md               # Generated catalog
│   ├── <dominio>/SKILL.md      # 29 skills + their references/
│   └── project/                # Private company skills
│
├── commands/                   # 🧩 Draggable flow commands
│   └── templates/              # Templates a command loads only when used
├── agents/                     # 🤖 28 personas/roles by phase
│
├── scripts/                    # 🛠️ Harness maintenance
│   ├── doctor.ps1              # Environment diagnosis + fix for each warning
│   ├── validate-faena.ps1      # 7 integrity checks
│   ├── build-skills-index.ps1  # Regenerates skills/README.md
│   ├── build-tasks-index.ps1   # Generates tasks/INDEX.md (local, not versioned)
│   ├── faena-known-refs.txt    # Tolerated debt (empty on purpose)
│   └── *.cmd                   # Windows wrappers: bypass ExecutionPolicy
│
├── .github/workflows/          # ✅ CI: validates on every push to main and on PRs
├── .githooks/pre-commit        # ✅ Optional hook (git config core.hooksPath .githooks)
│
├── PROTOCOL.md                 # 📜 Single source of truth for flow and invariants
├── AGENTS.md                   # 🔌 Generic adapter
├── CLAUDE.md                   # 🔌 Adapter: Claude Code
├── GEMINI.md                   # 🔌 Adapter: Gemini / Antigravity
├── OPENCODE.md                 # 🔌 Adapter: OpenCode / Ollama
├── .cursorrules                # 🔌 Adapter: Cursor
├── .cursor/hooks.json          # 🪝 Cursor hooks (same scripts as .claude/ and .codex/)
├── .claude/settings.json       # 🪝 Claude Code hooks
├── .codex/hooks.json           # 🪝 Codex CLI hooks
└── .gitignore                  # 🔒 Isolation of Proyecto/**
```

---

## 🔧 Maintenance

| Task | Command |
| :--- | :--- |
| Diagnose the environment | `.\scripts\doctor.cmd` |
| Validate the harness | `.\scripts\validate.cmd` |
| Regenerate the skills catalog | `.\scripts\rebuild-skills.cmd` |
| See ticket status | `.\scripts\index-tasks.cmd` |
| Add a skill | Create `skills/<nombre>/SKILL.md` with `name` and `description`; the hook or rebuild regenerates the catalog |
| Add a company rule | A `.md` in `rules/project/` |
| Add an agent or command | Drag `@commands/make-agent.md` |

On macOS/Linux, use `pwsh ./scripts/<script>.ps1`.

With the hook enabled, the catalog is **regenerated and staged for commit** only: you cannot forget it. In CI, an out-of-date catalog still fails (CI does not run hooks).

Known debt (references to files that do not exist yet) lives in `scripts/faena-known-refs.txt` and is empty on purpose today. When you fix one, **delete its line**: validation will flag it as new again if the file goes missing.

---

## 🧯 If something does not work

Start with automatic diagnosis:

```powershell
.\scripts\doctor.cmd          # add -Network to also test remote access
```

It checks repo, PowerShell, git, execution policy, hook, catalog, cloned repos, `team-context.md`, and git TLS backend, and prints the exact fix command for each issue.

Two cases depend on your environment or host and are not automatable:

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| `schannel: AcquireCredentialsHandle failed` on push | Windows Schannel behind proxy or TLS inspection | `git -c http.sslBackend=openssl push origin <rama>` |
| The agent does not follow the protocol and `@commands/0-verify-agent.md` returns `PROTOCOLO CARGADO: NO` | Your host does not read any of the 5 adapters | Paste the contents of `PROTOCOL.md` at the start of the chat and rerun the smoke test |

One case that is no longer a problem but worth understanding: `Proyecto/**` is in `.gitignore` **on purpose**, so tools that respect gitignore (ripgrep, some editor indexes) do not see it. That is why the protocol forbids inferring its contents from `git status` and the validator checks that each cloned repo is documented in `project-structure.md`.
| `git merge` noise in `.obsidian/` | Obsidian vault state | Already in `.gitignore`; if you add a tool, make sure you do not version its local state |

---

## 📄 License and status

There is no `LICENSE` in the repository: it is for internal use. If you plan to share or publish it, add a license before making it public.

The harness validates itself in CI (`.github/workflows/validate-faena.yml`) and, if you enable the hook, before each commit.