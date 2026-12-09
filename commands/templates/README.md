# 📄 Command templates

Templates that a command loads **only when needed**, so you do not pay their token cost when dragging the full command.

## Why this folder exists

A 1,200-line command costs the same as a ticket: the agent reads it all before starting. Most of that volume is usually *output templates* (TRD skeleton, task file format, long examples) that are only needed when generating that section.

Rule: the command contains the **procedure**; this folder contains the **format**. The command leaves a pointer like:

```markdown
> Full template: [`commands/templates/<command>/<template>.md`](templates/<command>/<template>.md) - open it before generating this section.
```

## How to use it

1. The user drags the command.
2. The agent reads the procedure and, when it reaches the pointer, opens **only** that template.
3. If the agent skips the pointer, output has no format: the pointer is an instruction, not a suggestion.

## Current status

| Command | Templates | Note |
| :--- | :--- | :--- |
| `create-gherkins.md` | [1](create-gherkins/) | Refactored and verified |
| the rest | — | Pending: their documents have incorrectly closed Markdown fences (see below) and extracting blocks would move wrong content |

## Known blocker

Five commands (`make-agent.md`, `design-ux-ui.md`, `2-create-trd.md`, `3-create-tasks.md`, `1c-decompose.md`) have incorrectly closed code blocks: they use a **labeled** fence (` ```mermaid `, ` ```json `, ` ```typescript `) as the closer for an unlabeled opening block. The result renders as one giant block and any automatic extraction mismatches fences.

Before splitting them, fix their structure: convert the outer fence of those templates to four backticks (```` ```` ````) so nested examples stay literal. Until then, those commands are left as-is on purpose.