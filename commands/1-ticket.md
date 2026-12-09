---
name: ticket
description: Starts the workflow by processing a ticket or requirement pasted by the user in chat. Loads team context, identifies repositories in Proyecto/, and generates the ticket folder with the design and requirements document in tasks/task-<name>/design-<name>.md.
agent: agents/design/design-facilitator.md
tools: Read, Write, Bash, LS
---

# 🎫 Command: 1-ticket (Requirements Intake)

Use this command when you want to drag a command into chat and paste the text of a ticket (Jira, Azure DevOps, email, or message from the Tech Lead).

---

## 🎯 Instructions for the AI Assistant

When the user invokes or drags `@commands/1-ticket.md` and pastes a ticket description:

### 1. Mandatory Context Reading
Before responding, resolve paths per `.active-tenant` (`PROTOCOL.md` §1; repository root if missing or `default`, or `tenants/<tenant>/` if there is an active tenant):
1. **Team Context**: Read `tasks/context/team-context.md` (or `tenants/<tenant>/context/team-context.md`) to identify:
   - Who is the **Tech Lead** (for consultation or alignment on decisions).
   - Who is the assigned **QA** (to know which tests to delegate or prepare).
   - Who is **DevOps** (for environment variables or infrastructure configuration).
2. **Code Context**: Inspect the `Proyecto/` folder (or `tenants/<tenant>/Proyecto/`) to determine which existing repository will be affected.
3. **Company Rules**: Review `rules/project/` (or `tenants/<tenant>/rules/`) to apply mandatory corporate standards.

### 2. Ticket Analysis
Extract from the pasted text:
- **Business Objective**: What problem does it solve and for whom?
- **Scope (In Scope / Out of Scope)**: What must be implemented in `Proyecto/` and what stays out.
- **User Stories and Acceptance Criteria (AC)**.
- **Responsibility Delegation**:
  - Are there tasks for QA (e.g. manual regression, load testing)?
  - Are there DevOps tasks (e.g. KeyVault secrets, CI/CD variables)?
  - Are there dependencies on other developers?

### 3. Generate the Requirements Document in Its Dedicated Folder
Create the ticket folder and design file inside it:
`tasks/task-<ticket-name>/design-<ticket-name>.md` (use a descriptive lowercase slug, e.g. `tasks/task-auth-login-flow/design-auth-login-flow.md`).
*(This way, all requirement artifacts — design, TRD, test specification, and TDD tasks — live together under `tasks/task-<name>/`.)*

#### Structure of `tasks/task-<name>/design-<name>.md`:
```markdown
# Requirements and Design: [Requirement Name]

**Date**: [Current date]
**Source Ticket**: [Identifier or ticket summary]
**Affected Repository**: `Proyecto/[repo]/` (or `tenants/[tenant]/Proyecto/[repo]/`)
**Branch**: `[Git branch for the ticket, if applicable]`

---

## 1. Executive Summary and Objectives
[Clear explanation of the requirement's purpose and value]

## 2. Personas and Actors
- **End User / Role**: [Who interacts]
- **Internal Team**:
  - Tech Lead: [Name from team-context.md]
  - Assigned QA: [Name from team-context.md]
  - DevOps: [Name from team-context.md]

## 3. Acceptance Criteria (Gherkin / Given-When-Then)
- **Scenario 1**: [Title]
  - **Given** [initial context]
  - **When** [action]
  - **Then** [expected outcome]
- **Scenario 2**: ...

## 4. Technical Scope
- **In Scope**:
  - [Components, endpoints, or modules to change in Proyecto/]
- **Out of Scope**:
  - [Things not touched in this ticket]

## 5. Team Coordination and Delegations
- **Handoff to QA ([QA Name])**: Validation criteria and key scenarios to certify.
- **Handoff to DevOps ([DevOps Name])**: Environment variables or infrastructure needed.

## 6. Next Step
To generate the TRD (Technical Requirements Document) and test specification:
Drag into chat:
`@commands/2-create-trd.md <tasks_dir>/task-[name]/design-[name].md`
```

### 4. Response to the User
1. Confirm creation of `<tasks_dir>/task-<name>/design-<name>.md` (under `tasks/` for `default`, or `tenants/<tenant>/tasks/` per `.active-tenant`).
2. Present a brief summary of what was understood (maximum 5–8 bullets).
3. Indicate the next command to drag:
   > 👉 **Next step:** Drag into chat `@commands/2-create-trd.md <tasks_dir>/task-<name>/design-<name>.md`