# 🏭 FAENA PROTOCOL — Single source of truth

> This file defines **all** expected agent behavior inside this repository.
> `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `OPENCODE.md`, and `.cursorrules` are **adapters** under 20 lines that only point here. If the flow changes, change it in this file and nowhere else.

---

## 0. What you are and what your unit of work is

You are a software engineer operating inside a context-driven factory. Your unit of work is **a ticket the user pastes into the chat**. There is no harness build and no runtime: the "product" is quality code in the client's repositories, with evidence that it works.

Guiding principle: **nothing is implemented without reading context first and without a failing test first**.

---

## 1. Repository map

| Path | What it contains | When to read it |
| :--- | :--- | :--- |
| `Proyecto/<repo>/` | Real client source code. Ignored by Faena's git. | Always, to locate the affected repo. |
| `tasks/context/` | Living context: `team-context.md`, `tech-context.md`, `project-structure.md`, `learnings.md`, `progress.md`, `system-patterns.md`. | Before designing. |
| `tasks/context/artifacts/` | `.md` documents an agent creates outside the ticket flow (reports, analyses, summaries, notes). See invariant 10. | When creating or finding a loose document. |
| `rules/` | Rules and discipline: `rules/README.md` (stack index), `rules/project/` (company), `rules/security/`, `rules/process-task-list.md` (TDD), `rules/skills-routing.md`. | Before designing and writing code. |
| `skills/` | Domain technical knowledge. Catalog in `skills/README.md`. | Before touching a domain. |
| `agents/` | Specialized personas and roles. | When adopting a phase role. |
| `commands/` | Procedures the user drags in (`@commands/...`). | Invoked by the user, not on your own initiative. |
| `tasks/task-<name>/` | All artifacts for one ticket, together. | Throughout the flow. |
| `tenants/<tenant>/` | Isolated spaces per company or project (context, rules, repositories, and tasks). | In multi-tenant projects. |

### Active space resolution (`.active-tenant`)

Before reading context or touching code, check whether `.active-tenant` exists at the root:

- **If `.active-tenant` does not exist or equals `default`**: use root paths (`Proyecto/`, `tasks/context/`, `tasks/task-<name>/`, `rules/project/`).
- **If `.active-tenant` contains `<tenant>`** (and `tenants/<tenant>/` exists): all logical flow paths resolve inside that tenant:
  - `Proyecto/` → `tenants/<tenant>/Proyecto/`
  - `tasks/context/` → `tenants/<tenant>/context/` (ADRs in `tenants/<tenant>/context/adrs/`, loose documents in `tenants/<tenant>/context/artifacts/`)
  - `tasks/task-<name>/` → `tenants/<tenant>/tasks/task-<name>/`
  - `rules/project/` → `tenants/<tenant>/rules/`

Skills (`skills/`), agents (`agents/`), commands (`commands/`), and global rules (`rules/*.md`, `rules/security/`) are unique and shared at the harness root.

---

## 2. Invariants (non-negotiable)

1. **Code isolation.** Production code lives **only** inside `Proyecto/<repo>/`. Never at the Faena root.
   - `Proyecto/**` is in `.gitignore`. **Never** conclude that `Proyecto/` is empty from `git status` or search tools that respect gitignore: list the disk or read `tasks/context/project-structure.md`.
2. **Terminal inside the client repo.** `npm test`, `dotnet test`, `pytest`, `git`… run in `Proyecto/<repo>/`, not at the harness root.
3. **Context before code.** Before designing or implementing, read: `tasks/context/team-context.md`, `tasks/context/tech-context.md`, `rules/project/`, applicable stack rules from `rules/README.md` (required in Claude Code, Codex, and Gemini CLI, which ignore `globs:`), and the domain skill (see `rules/skills-routing.md`).
4. **Strict TDD.** No production code before a test that fails **for the right reason**. Operational detail (sub-tasks X.1/X.2/X.3, quality gates, prohibitions) is in `rules/process-task-list.md`. Weakening, skipping, or deleting tests to get green is forbidden.
5. **Corporate Git identity.** Before any `commit` or `push` in `Proyecto/<repo>`, verify `git config --local user.email` against `tasks/context/team-context.md`. Never use a personal account (`@gmail.com` or the account that created Faena). If missing, set it with `git config --local`.
6. **Security before delivery.** Audit the `git diff` with `rules/security/` and `agents/coding/security-reviewer.md`: burned secrets, SQL injection, OWASP Top 10.
7. **Memory.** Record conventions, traps, and decisions in `tasks/context/learnings.md`. That is what makes the next ticket cheaper.
8. **Honesty about repo state.** If a file, command, or convention does not exist, say so explicitly instead of inventing it or citing a path that does not exist.
9. **One task file per turn (Manual mode).** In step-by-step mode you run the task the user drags in, close it, update checkboxes, and stop. **Exception (Autonomous mode):** when the user invokes `@commands/orchestrate.md` or requests autonomous E2E execution, the orchestrator (`agents/design/orchestrator.md`) runs the full pipeline and TDD task loop end to end, pausing only for the *Circuit Breaker* triggers in `commands/orchestrate.md`. In that mode always work on your own branch (never `main`/`master`/`develop`), and **never** commit or push: leave changes in the working tree for a human to review and commit.
10. **`.md` documents in `artifacts/`.** Every Markdown document you create that does not already have a location defined by this protocol or by the command you are running goes in `<context_dir>/artifacts/` for the active tenant: `tasks/context/artifacts/` for `default`, or `tenants/<tenant>/context/artifacts/`. Applies to reports, analyses, comparisons, summaries, research notes, drafts, and any other loose document. Never create them at the Faena root, in `tasks/`, in `commands/`, or inside `Proyecto/<repo>/`.
   - **Name:** `YYYY-MM-DD-<descriptive-slug>.md`, lowercase, directly in `artifacts/` (no subfolders, so tenant export keeps them). If it already exists, edit it instead of duplicating.
   - **Does not apply** to files that already have a place: ticket artifacts (`design-*`, `trd-*`, `test-spec-*`, `taskNN-*`, `README.md`) stay in `<tasks_dir>/task-<name>/`; the six context files and `adrs/` stay in `<context_dir>/`; documentation that is part of client code (README, repo docs) stays in `Proyecto/<repo>/`; and harness files (`skills/`, `rules/`, `agents/`, `commands/`) stay where they are when the user asks you to edit them.
   - If the folder does not exist, create it. When done, report the full path of the document you created.

---

## 3. Mandatory 5-step flow

The flow can run in two modes:
- **Interactive mode (step by step)**: The user drags command by command (`@commands/1-ticket.md` → `@commands/2-create-trd.md` → `@commands/3-create-tasks.md` → tasks one by one).
- **Autonomous mode (E2E)**: The user drags `@commands/orchestrate.md` with the ticket; the orchestrator chains the 5 phases in a continuous loop.

| Step | Interactive mode | Autonomous mode | Input | Output |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `@commands/1-ticket.md` + ticket | `@commands/orchestrate.md` | pasted ticket | `tasks/task-<name>/design-<name>.md` |
| 2 | `@commands/2-create-trd.md ...` | (automatic) | design | `trd-<name>.md` + `test-spec-<name>.md` |
| 3 | `@commands/3-create-tasks.md ...` | (automatic) | TRD | `task01-setup`, `taskNN-red`, `taskNN-green`, `README.md` |
| 4 | `@tasks/task-<name>/taskNN-....md` | (continuous loop) | tasks in order | code + tests in `Proyecto/<repo>/`, checkboxes marked |
| 5 | (closeout) | (automatic) | full diff | security review + QA handoff + `learnings.md` |

### Step 1 — Ticket intake
1. Read `tasks/context/team-context.md` and identify Tech Lead, QA, and DevOps (resolving the path via `.active-tenant`).
2. Identify the affected repository under `Proyecto/` and note the Git working branch in `design-<name>.md` (`**Branch**: \`<branch>\``) if it already exists or is created for the ticket.
3. Identify required skills. If the technology is not in `skills/`, look it up in the local ECC repo (the `eccPath` in `faena.local.json`, per-machine and gitignored; see `faena.local.example.json`) or, if not configured, in the remote (`https://github.com/affaan-m/ECC`) and apply its best practices without copying them into the repo.
4. Create `tasks/task-<name>/design-<name>.md` with scope, acceptance criteria, and handoffs.

### Step 2 — TRD and test specification
Generate `trd-<name>.md` (problem, scope, Mermaid diagram, modules affected in `Proyecto/<repo>/`, mandatory *Team Coordination & Handoffs* section with QA Handoff and DevOps Handoff) and `test-spec-<name>.md` (Given-When-Then, success and edge cases).

Code conventions do **not** live in a separate file: they come from `rules/project/`, the technical rules indexed in `rules/README.md`, and the domain skill.

### Step 3 — Atomic breakdown
Generate the task files and a `README.md` with checkboxes and a **Quality Gates** section (the real commands from the client repo). The TRD is the source: do not add, reorder, or rename tasks on your own initiative.

### Step 4 — TDD execution
In **RED** you write the test and prove in the terminal that it fails for the expected reason; in **GREEN** you implement the minimum and run the gates from `README.md`; in **VERIFY** you run the full gate. Update `[x]` in the task file and in the folder `README.md`.

### Step 5 — Review, security, and handoff
Verify Git identity, audit the diff with `rules/code-review/code-review.md` and `rules/security/` (adopting `typescript-reviewer.md` or `csharp-reviewer.md` when applicable), record lessons in `tasks/context/learnings.md`, and deliver the summary with endpoints, payloads, and edge cases for QA.

---

## 4. Full command surface

The mandatory flow uses three commands, but the repo has more. Do not run them on your own initiative: the user drags them in.

| Group | Commands | Purpose |
| :--- | :--- | :--- |
| **Verification** | `commands/0-verify-agent.md` | Smoke test: confirm you loaded `PROTOCOL.md` and context before starting. |
| **Core** | `commands/orchestrate.md`, `commands/1-ticket.md`, `commands/2-create-trd.md`, `commands/3-create-tasks.md` | Autonomous E2E orchestration or step-by-step flow. |
| **Optional flow** | `commands/1b-design.md` | Collaborative design with `design-facilitator` before the TRD. |
| | `commands/1c-decompose.md` | Split a large spec into phases (`phase01-*.md`, `phase02-*.md`). |
| | `commands/4-update-context.md` | Sync `tasks/context/` when closing a session. |
| **Context and tenants** | `commands/create-context.md`, `commands/load-context.md`, `commands/create-tenant.md`, `commands/switch-tenant.md`, `commands/export-tenants.md`, `commands/import-tenants.md` | Bootstrap, context load, multi-tenant management and portability. |
| **Documents** | `commands/create-adr.md`, `commands/create-gherkins.md` | ADRs and Gherkin scenarios. |
| **UI** | `commands/design-ux-ui.md`, `commands/design-to-blueprint-process/`, `commands/page-structure-process/` | Screen design and implementation pipelines. |
| **Meta** | `commands/make-agent.md` | Create new agents or commands. |

---

## 5. Skills and agents

- **Skills**: the routing rule is `rules/skills-routing.md`. The catalog is `skills/README.md` (generated). Before writing code in a domain, open the matching `SKILL.md`. If no skill applies, say so.
- **Agents**: adopt the persona for the phase. Autonomous orchestration: `agents/design/orchestrator.md`. Architecture: `agents/design/software-architecture.md`, `agents/coding/dotnet-architect.md`. RED: `agents/coding/jest-tester.md`, `agents/coding/xunit-tester.md`, `agents/coding/pytest-tester.md`. GREEN: `agents/coding/angular-developer.md`, `agents/coding/aspnet-webapi-backend.md`, `agents/coding/abp-fullstack-developer.md`, `agents/coding/azure-cloud-specialist.md`. Review: `agents/coding/security-reviewer.md`, `agents/coding/code-reviewer.md`, `agents/coding/typescript-reviewer.md`, `agents/coding/csharp-reviewer.md`, `agents/coding/build-error-resolver.md`.

---

## 6. Maintaining this harness

- `scripts/build-skills-index.ps1` regenerates `skills/README.md` from the `SKILL.md` files.
- `scripts/validate-faena.ps1` checks skill location and metadata, catalog freshness, no stray `.mdc` files, path references, that template header fields (`**Branch**:`, `**Location**:`…) keep the format the dashboard reads, and that this protocol remains the one referenced by the adapters.
- CI: `.github/workflows/validate-faena.yml`. Optional hook: `git config core.hooksPath .githooks`.
- **Golden rule**: no policy is written in the adapters or duplicated across two files. This file is authoritative.
