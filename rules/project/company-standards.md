---
description: Mandatory development rules and standards for this company
globs: Proyecto/**/*
alwaysApply: true
---
# Company Engineering Standards

These rules apply to all repositories inside the `Proyecto/` directory.

## 1. Architecture Conventions
- Clear separation between domain, infrastructure, and presentation layers.
- Every API endpoint must validate input parameters using schemas/DTOs.
- Do not place business logic directly inside controllers or HTTP routes.

## 2. Testing Standards (TDD)
- Every new feature or bug fix MUST include unit or integration tests.
- Tests must follow Arrange-Act-Assert (or Given-When-Then) structure.
- Do not indiscriminately mock internal domain types.

## 3. Error Handling and Logging
- Use structured error codes or domain-specific exceptions.
- Never silence exceptions with empty `try/catch` blocks.
- Do not print credentials or sensitive data in logs.

## 4. Frontend / Web Standards (Design System and UI)
- **Single UI library:** each frontend repository must declare one UI library/design system in `tasks/context/tech-context.md` (e.g. Angular Material, PrimeNG, Tailwind + shadcn). Introducing a second component library is prohibited.
- **Reuse and tokens:** use the repo's shared components (e.g. `shared/ui/`) and design tokens before creating new primitives or ad-hoc CSS values.
- **Contracts and UI states:** centralize HTTP calls, global error/notification handling, and form validation in shared services/interceptors. Every async view must implement `loading`, `empty`, and `error` states.

## 5. Corporate Git Identity (Pre-Commit Gate)
- **PROHIBITED to commit or push with personal accounts** (e.g. `@gmail.com`, personal GitHub accounts).
- **Mandatory Git Identity Verification**:
  Before running `git commit` or `git push` in any repository inside `Proyecto/<repo>`, the agent MUST verify the repository's local configuration:
  ```bash
  git -C Proyecto/<repo> config --local user.email
  git -C Proyecto/<repo> config --local user.name
  ```
  If local `user.email` or `user.name` are not set or do not match the corporate identity defined in `tasks/context/team-context.md`:
  1. Set corporate identity locally in that repository:
     ```bash
     git -C Proyecto/<repo> config --local user.name "<Corporate Name>"
     git -C Proyecto/<repo> config --local user.email "<email@company.com>"
     ```
  2. NEVER rely on global configuration (`~/.gitconfig`), as it usually contains the developer's personal account.