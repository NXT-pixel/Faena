---
description: Guidelines for local development environment with Docker in Proyecto/ repositories
alwaysApply: false
---

# Local Environment with Docker (Proyecto/)

- **Isolation**: Any container or `docker-compose.yml` must run inside the corresponding repository subfolder in `Proyecto/<repo-name>/`.
- **Discovery**: Before starting services, consult the repository's `README.md` or deployment documentation in `Proyecto/`.
- **Environment Variables**: Check whether the repository requires a `.env` file based on a `.env.example`.
- **Stopping services**: Stop containers after testing is complete so system resources are not consumed.