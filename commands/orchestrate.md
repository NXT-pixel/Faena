---
name: orchestrate
description: Autonomous E2E orchestrator. Processes a ticket from intake through closure without continuous manual intervention: generates design, TRD, test specification, atomic task breakdown, and runs all TDD tasks (RED -> GREEN -> VERIFY) in a loop until all Quality Gates pass.
agent: agents/design/orchestrator.md
tools: Read, Write, Bash, LS
---

# 🤖 Command: orchestrate (Autonomous E2E Orchestrator)

Use this command when you want to drag a ticket into chat or paste its requirement and let the orchestrator run the full Faena flow autonomously from start to finish: from initial design through complete implementation with Quality Gates verified green.

---

## 🎯 Orchestrator Directive

When the user invokes `@commands/orchestrate.md` and provides a ticket description:

1. **Do NOT stop to ask for confirmation between phases** (unless a Circuit Breaker / Stop Rule trigger fires).
2. **Apply rigorously all invariants from [PROTOCOL.md](../PROTOCOL.md)**:
   - **Multi-tenant resolution (`.active-tenant` per [PROTOCOL.md](../PROTOCOL.md) §1)**: at startup, resolve the 4 logical roots:
     - If `.active-tenant` does not exist or is `default` (or the prompt already specifies `**Tenant**: \`default\``): `<proyecto_dir>` = `Proyecto`, `<context_dir>` = `tasks/context`, `<tasks_dir>` = `tasks`, `<rules_dir>` = `rules/project`.
     - If `.active-tenant` contains `<tenant>` != `default` (or the prompt indicates `**Tenant**: \`<tenant>\``): `<proyecto_dir>` = `tenants/<tenant>/Proyecto`, `<context_dir>` = `tenants/<tenant>/context`, `<tasks_dir>` = `tenants/<tenant>/tasks`, `<rules_dir>` = `tenants/<tenant>/rules`.
   - **Code isolation**: all production changes live in `<proyecto_dir>/<repo>/`.
   - **Terminal in the client repo**: commands run inside `<proyecto_dir>/<repo>/`.
   - **Context read before acting**: from `<context_dir>/`.
   - **Strict TDD**: RED test before GREEN code.
   - **Real Quality Gates**: never invent commands or weaken tests.
   - **Corporate Git identity** configured in the repo at closure (`<context_dir>/team-context.md`), so the commit the human makes uses the correct account.
   - **Own branch, no commits, no push**: never work on a base branch, and the orchestrator **never** runs `git commit` or `git push` (see *Autonomous mode Git policy*). Humans always make commits.
   - **Security review** before closure.
   - **Memory update** in `<context_dir>/learnings.md`.

---

## 🔄 State Machine (5-Phase Pipeline)

```mermaid
flowchart TD
    A["Ticket pasted in chat"] --> B["Phase 1: Intake and Design"]
    B --> C["Phase 2: TRD and Test Spec"]
    C --> D["Phase 3: Atomic Task Breakdown"]
    D --> E["Phase 4: Autonomous TDD Loop"]
    
    subgraph Bucle["Task Loop (Autonomous Loop)"]
        E --> F["Take next [ ] task from README.md"]
        F --> G["Adopt Specialist Agent"]
        G --> H["RED: Write test and verify expected failure"]
        H --> I["GREEN: Implement and run Quality Gate"]
        I --> J{"Quality Gate passes?"}
        J -- Yes --> K["Mark [x] on task and README.md"]
        K --> L{"Pending tasks remain?"}
        L -- Yes --> F
        J -- No (1-3 retries) --> M["Self-remediation"]
        M --> I
        J -- No (>3 failures) --> N["Circuit Breaker: Pause and Report"]
    end
    
    L -- No --> O["Phase 5: Closure and Handoff"]
    O --> P["verify:full + Git Config + Security Review + learnings.md"]
```

---

### Phase 1: Ticket Intake and Design

1. **Corporate context reading**:
   - Read `<context_dir>/team-context.md` (identify Tech Lead, QA, and DevOps).
   - Read `<context_dir>/tech-context.md` and `<rules_dir>/company-standards.md` (if it exists).
   - Inspect `<proyecto_dir>/` on disk (not with `git status` or searches that honor `.gitignore`) to determine the affected repository (e.g. `<proyecto_dir>/growthhacking.PrototypeZero/`) and get its current branch with `git -C <proyecto_dir>/<repo> branch --show-current`. If there are several candidate repositories and the ticket does not allow choosing one with certainty, trigger the **Circuit Breaker** (case 4) before writing anything.
   - Apply the **Autonomous mode Git policy** (below): working branch and base commit. The resulting branch is what goes in `**Branch**:`.
   - Consult `rules/README.md` (to load stack rules like `rules/web.md`, `rules/angular.md`, `rules/dotnet.md` — mandatory on hosts that ignore `globs:`), `rules/skills-routing.md`, and `skills/README.md` to identify required rules and skills.
2. **Folder and design generation**:
   - Extract a descriptive lowercase slug (e.g. `<tasks_dir>/task-recuperacion-carrito/`).
   - Create `<tasks_dir>/task-<name>/design-<name>.md` following the standard structure from `commands/1-ticket.md`, including header metadata for dashboard sync:
     - `**Source Ticket**:` (ticket title or ID), `**Affected Repository**: \`<proyecto_dir>/<repo>/\``, `**Branch**: \`<working-branch>\`` and `**Base Commit**: \`<sha>\`` (see *Autonomous mode Git policy*).
     - Executive summary and objectives.
     - Personas and actors (with real assignments from `<context_dir>/team-context.md`).
     - Acceptance criteria (Gherkin: Given-When-Then).
     - Technical scope (In Scope / Out of Scope).
     - Team coordination (QA Handoff and DevOps Handoff).
3. **Transition**: Move immediately to **Phase 2** without waiting for user input.

---

### Phase 2: TRD and Test Specification

1. **Role adoption and templates**:
   - Act as technical architect (`agents/design/software-architecture.md` or `agents/coding/dotnet-architect.md` depending on stack).
   - Use **exactly** the TRD and Test Spec templates from `commands/2-create-trd.md` (same sections and numbering), so the result is identical to manual mode. The only omission is its *Phase 6 — Stop for Review*.
   - If any of its *Edge Cases* apply (Level 1 document, >15 tasks, several layers without clear boundaries) **do not wait for user decision**: continue with a single task set and leave the warning in the TRD (*Summary* section) and in the final report.
2. **TRD generation (`<tasks_dir>/task-<name>/trd-<name>.md`)**:
   - Detailed technical objectives and scope.
   - Mermaid architecture diagrams (components and flow).
   - Module responsibilities with exact paths in `<proyecto_dir>/<repo>/`.
   - Testing strategy (test pyramid, mockable boundaries).
   - **Section 6 (Task Breakdown)**: Numbered task breakdown with files to create/modify.
   - **Section 7 (Team Coordination & Handoffs)**: QA and DevOps handoff with names from `<context_dir>/team-context.md`.
3. **Test Spec generation (`<tasks_dir>/task-<name>/test-spec-<name>.md`)**:
   - Given-When-Then specifications for each module and edge case.
4. **Transition**: Move immediately to **Phase 3** without waiting for user input.

---

### Phase 3: Atomic Task Breakdown and README

1. **Task file generation** (*Setup*, *RED*, *GREEN*, and *README* templates from `commands/3-create-tasks.md`, no variations):
   - Read Section 6 of the TRD and generate individual files under `<tasks_dir>/task-<name>/`:
     - `task01-setup-<description>.md` (if configuration or baseline is required).
     - `taskNN-red-<description>.md` (RED phase: tests that must fail).
     - `taskNN-green-<description>.md` (GREEN + VERIFY phase: implementation and quality).
2. **Ticket `README.md` generation (`<tasks_dir>/task-<name>/README.md`)**:
   - Header with `**Location**: \`<proyecto_dir>/<repo>/\`` and `**Branch**: \`<current-git-branch>\`` (the dashboard reads these fields).
   - General task table with template columns (`| Task | Name | Phase | Size | Est. Hours | Dependencies | Agent |`) and agents that exist under `agents/coding/`.
   - **Mandatory Quality Gates** (real commands verified in `<proyecto_dir>/<repo>/`; for web/frontend repos include `typecheck`, `lint`, `build`, and `e2e`/a11y when present in `package.json`):
     - `verify:quick`: isolated feature test command (+ `typecheck` if fast).
     - `verify`: test suite for the affected component (+ `lint` on frontend).
     - `verify:full`: `typecheck` + `lint` + full build + test suite (+ `e2e` if applicable).
   - **Progress Tracking**: Checklist with blank checkboxes `- [ ]` for each task.
3. **Transition**: Move immediately to **Phase 4** without waiting for user input.

---

### Phase 4: Autonomous TDD Loop (Task Execution)

The orchestrator processes sequentially all pending tasks from `README.md`:

```
While tasks with "- [ ]" exist in <tasks_dir>/task-<name>/README.md:
  1. Identify the next pending task (e.g. task01, task02-red, task03-green).
  2. Read the task file and the recommended agent in its frontmatter or table.
  3. Execute the corresponding TDD discipline:
```

#### For SETUP tasks (`task01-setup-*.md`):
- Configure paths, dependencies, or baseline in `<proyecto_dir>/<repo>/`.
- Run the baseline verification command.

#### For RED tasks (`taskNN-red-*.md`) — sub-task X.1:
- Adopt the testing agent (e.g. `agents/coding/xunit-tester.md`, `agents/coding/jest-tester.md`, `agents/coding/pytest-tester.md`).
- Write the test in `<proyecto_dir>/<repo>/` following `test-spec-*.md`.
- Run the test in isolation in the terminal inside `<proyecto_dir>/<repo>/`.
- **Validate expected failure**: The test MUST fail due to missing required implementation (not syntax error, unrelated broken imports, or prior compilation failure).
- Record the failure output in the task file.
- **RED closure criterion**: the task is marked `[x]` when the test fails for the expected reason. In RED **no** Quality Gate is required to pass (by design it would fail). If the test passes immediately or fails for another reason, fix the test (never the requirement) with up to 3 attempts; then Circuit Breaker.

#### For GREEN tasks (`taskNN-green-*.md`) — sub-tasks X.2 and X.3:
- Adopt the implementation agent (e.g. `agents/coding/aspnet-webapi-backend.md`, `agents/coding/angular-developer.md`, etc.).
- Write the minimum code needed to satisfy the test in `<proyecto_dir>/<repo>/`.
- Run the ticket test to confirm it turns green.
- X.2: run `verify:quick` from `README.md`.
- X.3 (VERIFY): run `verify` from `README.md`; on the last GREEN task, also `verify:full`.

#### Completing each task:
- If the task closure criterion is met (RED: expected failure recorded; SETUP/GREEN: gates green with output pasted):
  1. Mark `[x]` inside the task file `<tasks_dir>/task-<name>/taskNN-*.md`.
  2. Mark `[x]` in the ticket `<tasks_dir>/task-<name>/README.md`.
  3. **Automatically advance to the next task without stopping or asking for confirmation.**

---

## 🌿 Autonomous Mode Git Policy

Applies at the end of Phase 1, before touching code:

1. **Working branch.** Read `**Branch prefix**` in `<context_dir>/team-context.md` (default `feature/`) and branch convention from `<rules_dir>/company-standards.md` if it exists (that takes precedence).
   - If the current branch is base (`main`, `master`, `develop`, `dev`, `trunk`, `release/*`) or in *detached HEAD*: `git -C <proyecto_dir>/<repo> checkout -b <prefix><slug>` (if it already exists, `git checkout <prefix><slug>`).
   - If you are already on a feature branch, use it as-is.
   - If the working tree has uncommitted changes unrelated to the ticket, **do not** switch branches: Circuit Breaker (case 3).
2. **Base commit.** Save `git -C <proyecto_dir>/<repo> rev-parse HEAD` in `design-<name>.md` as `**Base Commit**: \`<sha>\``. It is the Phase 5 audit reference and lets the reviewer see the full change with `git diff <sha>`.
3. **No commits.** The orchestrator **never** runs `git commit` (nor `git add` to stage one). All changes stay in the working tree on the ticket branch for human review.
4. **Never push, never PR, never history rewrite** (`push`, `rebase`, `reset`, `commit --amend`, `stash`).

---

## 🛑 Circuit Breaker (Stop Rule and Failure Control)

The orchestrator interrupts autonomous execution and requests human intervention **ONLY** in these cases:

1. **Persistent Quality Gate failure**:
   - The orchestrator has up to **3 self-remediation attempts** to fix a compilation or test failure on a GREEN task.
   - If after 3 attempts the Quality Gate still fails, **STOP**, present the exact error log, and ask for instructions.
2. **When Tests Disagree rule** ([rules/process-task-list.md](../rules/process-task-list.md#when-tests-disagree-pause-and-report)):
   - If two tests directly contradict each other on business behavior.
   - If test expectations violate the schema, DTOs, or architecture defined in the TRD.
3. **External blocker**: Missing credentials, nonexistent secrets, missing repo commands (a `README.md` gate the repo does not define), or unrelated uncommitted changes in the repo.
4. **Target ambiguity**: the affected repository within `<proyecto_dir>/` cannot be determined with certainty.

---

### Phase 5: Closure, Security Audit, and Handoff

Once all tasks are marked `[x]` in `README.md`:

1. **Final Quality Gate**: Run `verify:full` in `<proyecto_dir>/<repo>/` and confirm exit code 0.
2. **Git Identity Verification**:
   - Check `git config --local user.email` inside `<proyecto_dir>/<repo>/` against the corporate email in `<context_dir>/team-context.md`, because the human will commit and push from that same configuration.
   - If missing, set it with `git config --local`.
3. **Code and Security Audit**:
   - Inspect `git diff <Base Commit>` (includes new files: also review `git status --porcelain`) against `rules/code-review/code-review.md`, `rules/security/security.md`, and with the perspective of `agents/coding/security-reviewer.md` (plus `agents/coding/typescript-reviewer.md` or `agents/coding/csharp-reviewer.md` depending on stack). Fixes stay in the working tree, like the rest of the change.
   - Verify: no hardcoded secrets, no SQL injection, no XSS (`innerHTML`/`dangerouslySetInnerHTML`/`bypassSecurityTrust*`), no authorization bypass, no `any`/`@ts-ignore`, no debug prints, and a11y/UI state compliance if there were web changes.
4. **Memory and Learning**:
   - Record any convention, resolved pitfall, or technical adjustment in `<context_dir>/learnings.md`.
5. **Consolidated Report to the User**:
   - Present the final executive summary:
     - Working branch and base commit (change remains uncommitted, ready for review).
     - Files modified and created in `<proyecto_dir>/<repo>/`.
     - Suggested commands for the human to review and publish: `git -C <proyecto_dir>/<repo> diff <Base Commit>`, then their own `git add` / `git commit` and `git push -u origin <branch>`.
     - Evidence of Quality Gates green.
     - **QA Handoff** section ready to copy (endpoints, payloads, key scenarios).
     - **DevOps Handoff** section (if applicable).

---

## 💡 Subagent Mode (Recommended for Large Contexts)

If the environment supports subagents (such as Antigravity / Claude Code / Swarms):
- The Orchestrator acts as central coordinator.
- For each `taskNN`, delegate task execution to a dedicated worker subagent with clean context.
- Subagents **do not** inherit `CLAUDE.md`/`AGENTS.md`: pass the worker paths to `PROTOCOL.md`, `rules/process-task-list.md`, the ticket `README.md` (**Quality Gates** section), TRD, test spec, task file, and resolved roots (`<proyecto_dir>`, `<context_dir>`, `<rules_dir>`).
- The worker runs only that task in `<proyecto_dir>/<repo>/`, runs its gates, and returns the result with terminal output. The coordinator marks `[x]` in the task file and `README.md`, so there are not two writers on the same checklist.
- This ensures **zero context contamination** and maximum precision on tickets with many tasks.