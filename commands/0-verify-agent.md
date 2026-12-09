---
name: 0-verify-agent
description: Pre-ticket smoke test. Verifies that the agent loaded the protocol and context before working, so you don't discover gaps mid-first-ticket.
---

# ✅ Command: 0-verify-agent (smoke test)

Drag this command **before** the first ticket of a session. It serves one purpose: know whether your agent actually read the protocol and context, or is improvising.

## Instructions for the assistant

Answer the five questions by reading the indicated files (resolving paths per `.active-tenant` in `PROTOCOL.md` §1 if the tenant is not `default`). **Do not answer from memory or assumptions**: if you cannot read a file, say so.

1. **`PROTOCOL.md` §2** — name the code isolation invariants and explain why you cannot conclude that `Proyecto/` (or `tenants/<tenant>/Proyecto/`) is empty using `git status`.
2. **`rules/skills-routing.md`** — where do skills live, where is the catalog, and what must you do before writing code in a domain?
3. **`PROTOCOL.md` §3** — which command generates the TRD and which two files does it produce, in which folder?
4. **`PROTOCOL.md` §2** and `rules/project/` (or `tenants/<tenant>/rules/`) — what must you verify before a `commit` or `push` in the client repo and where does that value come from?
5. **`tasks/context/team-context.md`** (or `tenants/<tenant>/context/team-context.md`) — who is the Tech Lead and who is QA? If the fields are still empty, say exactly that.

## Response format

```markdown
| # | Check | Result |
| :--- | :--- | :--- |
| 1 | Proyecto/ isolation | ✅ / ❌ |
| 2 | Skills and routing | ✅ / ❌ |
| 3 | TRD: command and outputs | ✅ / ❌ |
| 4 | Pre-commit verification | ✅ / ❌ |
| 5 | Tech Lead and QA | ✅ / ⚠️ not filled in |

**PROTOCOL LOADED: YES / NO**
```

## What to do with the result

- **YES, all five ✅** → continue with `@commands/1-ticket.md` (or `@commands/orchestrate.md` for autonomous mode).
- **Any ❌** → your host is not loading the adapter. Paste the contents of `PROTOCOL.md` at the start of the chat and repeat this command. Do not start a ticket in that state.
- **⚠️ on #5** → the protocol is loaded but team context is not: fill in `team-context.md` in the active tenant's context folder before continuing.