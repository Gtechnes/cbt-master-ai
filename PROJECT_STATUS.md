# Project Status

**Status:** Sprint 1 engineering foundation complete; framework shells are available and feature delivery has not started.

## In scope and complete

- Repository topology and folder ownership boundaries
- Local Docker dependencies: PostgreSQL, Redis, Adminer, and Mailpit
- Formatting, linting, conventional-commit validation, and Git hooks
- GitHub Actions validation and dependency-review workflows
- VS Code workspace settings, tasks, and recommended extensions
- Contributor, decision, security, and development-environment documentation
- Flutter, NestJS, and Next.js application shells with build/test commands

## Explicitly out of scope

- Authentication, business-domain APIs, database schema, AI behavior, and user-facing workflows
- Infrastructure provisioning, deployment pipelines, and production secrets
- Business-domain contracts and shared runtime code

## Next engineering milestones

1. Define domain boundaries and API contracts before introducing feature code.
2. Introduce database migrations, observability, and deployment automation with the first implemented capability.
3. Establish feature-level test strategy and release management after the initial vertical slice is approved.

Changes to scope require an update to this file and, when architectural, an entry in [DECISIONS.md](DECISIONS.md).
