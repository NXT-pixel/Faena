---
description: Mandatory routing to the correct domain skill before writing or reviewing code.
alwaysApply: true
---

# Skills Routing

Skills are mandatory reading before touching a domain, not optional reference material.

## Where they live

- Canonical location: `skills/<name>/SKILL.md`.
- Catalog (generated, always up to date): `skills/README.md`.
- A `SKILL.md` outside `skills/` is a bug: skills are not duplicated in `agents/`, `commands/`, or `rules/`.

## How to use a skill

1. Open `skills/README.md` and find the skill whose "when to use" matches the task.
2. Read `skills/<name>/SKILL.md` **before** writing code, tests, or a review in that domain.
3. Open `references/` or `assets/` that `SKILL.md` points to **only** for the task in progress.
4. Read each skill once per task; do not re-read the same file in the same session.

## If no skill applies

State it explicitly — for example: *"no skill covers X; proceeding with `rules/project/` and the TRD"* — instead of inventing conventions the repository does not define.

## Adding a skill

Create `skills/<name>/SKILL.md` with `name` (same as the folder) and `description`, and regenerate the catalog with `scripts/build-skills-index.ps1`. `scripts/validate-faena.ps1` fails if the catalog is out of date or if `name` does not match the folder.