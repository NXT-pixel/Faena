# 📏 Company / Project-Specific Rules (`rules/project/`)

Rules placed in this folder have **highest priority** in Faena.

Use this space to document and enforce company- or client-specific standards:

- **Code conventions**: Naming styles, strict linting, comment format.
- **Required architecture**: Clean Architecture, Vertical Slice, CQRS, DTO / Entity conventions.
- **Security and secrets**: Rules on authentication, JWT tokens, tenant headers, CORS.
- **Testing**: Minimum coverage required by the company (e.g. 80%), mandatory test frameworks (`jest`, `pytest`, `xunit`).

Faena agents **do not load this folder automatically**. Rules here apply because `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `OPENCODE.md`, and `.cursorrules` instruct reading `rules/project/` before analyzing or modifying code in `Proyecto/`. Write rules in `.md` and the agent reads them with its file read tool.