# Project Status

**Status:** Engineering foundation complete; application delivery has not started.

## In scope and complete

- Repository topology and folder ownership boundaries
- Local Docker dependencies: PostgreSQL, Redis, Adminer, and Mailpit
- Formatting, linting, conventional-commit validation, and Git hooks
- GitHub Actions validation and dependency-review workflows
- VS Code workspace settings, tasks, and recommended extensions
- Contributor, decision, security, and development-environment documentation

## Explicitly out of scope

- Mobile, backend, admin, API, database-schema, AI, authentication, or user-interface implementation
- Infrastructure provisioning, deployment pipelines, and production secrets
- Business-domain contracts and shared runtime code

## Next engineering milestones

1. Confirm application architecture and create ADRs for the selected mobile, API, and deployment stacks.
2. Scaffold one application at a time behind its documented boundary.
3. Introduce database migrations, API contracts, tests, observability, and deployment automation with the implementation.

Changes to scope require an update to this file and, when architectural, an entry in [DECISIONS.md](DECISIONS.md).
