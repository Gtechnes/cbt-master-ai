# 18 - Decision Log

This is the chronological register of decisions that shape the architecture. Detailed
context and alternatives live in [02-Architecture-Decisions.md](02-Architecture-Decisions.md).

| ID      | Date       | Decision                                                                                      | Status   | Owner                  |
| ------- | ---------- | --------------------------------------------------------------------------------------------- | -------- | ---------------------- |
| ADR-001 | 2026-07-24 | Flutter is the cross-platform mobile framework                                                | Accepted | Mobile lead            |
| ADR-002 | 2026-07-24 | NestJS provides the backend API and module boundary                                           | Accepted | Backend lead           |
| ADR-003 | 2026-07-24 | PostgreSQL with Prisma is the transactional data store                                        | Accepted | Backend lead           |
| ADR-004 | 2026-07-24 | Next.js App Router is the admin dashboard framework                                           | Accepted | Web lead               |
| ADR-005 | 2026-07-24 | Clean Architecture and feature-first organization apply to all clients                        | Accepted | Architecture           |
| ADR-006 | 2026-07-24 | Authentication is behind an adapter; managed OIDC provider is used for MVP                    | Accepted | Security               |
| ADR-007 | 2026-07-24 | Riverpod manages Flutter state and dependency injection                                       | Accepted | Mobile lead            |
| ADR-008 | 2026-07-24 | REST `/api/v1` with OpenAPI is the primary integration contract                               | Accepted | Architecture           |
| ADR-009 | 2026-07-24 | Containerized deployment with managed database and cache                                      | Accepted | Platform               |
| ADR-010 | 2026-07-24 | Object storage plus CDN serves versioned question-pack assets                                 | Accepted | Platform               |
| ADR-011 | 2026-07-24 | SQLCipher-backed SQLite stores encrypted offline data                                         | Accepted | Mobile + Security      |
| ADR-012 | 2026-07-24 | Redis is a disposable cache, rate-limit store, and job coordination aid                       | Accepted | Backend lead           |
| ADR-013 | 2026-07-24 | Offline mutations use idempotency keys and an outbox protocol                                 | Accepted | Architecture           |
| ADR-014 | 2026-07-24 | AI starts rule-based and advances to separately deployed inference only when data supports it | Accepted | AI lead                |
| ADR-015 | 2026-07-24 | OpenTelemetry-compatible logs, metrics, and traces are mandatory                              | Accepted | Platform               |
| ADR-016 | 2026-07-24 | PostgreSQL remains the source of truth; analytics projections may be rebuilt                  | Accepted | Data lead              |
| ADR-017 | 2026-07-24 | Recovery targets are RPO 15 minutes for attempts and RTO 2 hours                              | Accepted | Engineering leadership |

## Decision Governance

Any change to an accepted decision requires a new ADR or a superseding revision. The
proposal must state the trigger, affected requirements, migration plan, operational cost,
security impact, and rollback path. Architecture review is required for changes to
identity, data ownership, synchronization semantics, public API versioning, or recovery
targets. Minor library upgrades remain engineering changes when they preserve these
contracts.
