# Architecture Decision Record Index

This log records durable technical decisions. New records use the format below and are never silently rewritten after acceptance; supersede them with a new record when direction changes.

| ID | Decision | Status | Date |
| --- | --- | --- |
| ADR-001 | Use a single npm-workspace monorepo with application and package boundaries. | Accepted | 2026-07-24 |
| ADR-002 | Standardize local dependencies on Docker Compose. | Accepted | 2026-07-24 |
| ADR-003 | Use Prettier, ESLint, Conventional Commits, and CI as baseline quality gates. | Accepted | 2026-07-24 |
| ADR-004 | Defer all application-framework, data-model, and cloud-provider decisions. | Accepted | 2026-07-24 |
| ADR-005 | Use Flutter, NestJS, and Next.js for the respective Sprint 1 application shells. | Accepted | 2026-07-24 |

## ADR template

```md
## ADR-XXX: Title

**Status:** Proposed | Accepted | Superseded | Deprecated
**Date:** YYYY-MM-DD

### Context

What decision is required and what constraints apply?

### Decision

What was selected?

### Consequences

What becomes easier, harder, or mandatory as a result?
```
