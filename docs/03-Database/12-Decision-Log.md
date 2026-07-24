# 12 - Database Decision Log

| ID     | Decision                                                       | Status   | Rationale                                                                   |
| ------ | -------------------------------------------------------------- | -------- | --------------------------------------------------------------------------- |
| DB-001 | PostgreSQL is the transactional source of truth                | Accepted | ACID transactions, relational integrity, mature operational tooling         |
| DB-002 | Prisma is the application ORM and migration interface          | Accepted | Type-safe client, explicit migrations, NestJS/TypeScript alignment          |
| DB-003 | Use UUID primary keys                                          | Accepted | Opaque IDs, safe client generation, distributed/offline compatibility       |
| DB-004 | Normalize core content and taxonomy to 3NF                     | Accepted | Prevent duplicated subject/topic/question metadata and inconsistent updates |
| DB-005 | Use soft deletes on user/content/device-owned records          | Accepted | Recovery, auditability, and privacy workflows; hard delete is controlled    |
| DB-006 | Store answer options as rows, not an array column              | Accepted | Enforce ordering and relationships; support future question types           |
| DB-007 | Use immutable question versions and pack checksums             | Accepted | Reproducible exams, offline integrity, rollback, and audit                  |
| DB-008 | Use an idempotent sync mutation inbox                          | Accepted | Offline replay without duplicate attempts/results                           |
| DB-009 | Keep analytics and AI outputs rebuildable                      | Accepted | Models and projections can evolve without corrupting core results           |
| DB-010 | Add partial/partition indexes only through measured migrations | Accepted | Control write amplification and operational complexity                      |
| DB-011 | Use PITR plus independent encrypted backup copies              | Accepted | Meet attempt RPO <= 15 minutes and RTO <= 2 hours                           |

## Governance

A new decision record is required for a new persistence technology, a change in source-of-truth ownership, a destructive migration policy, a change to retention/RPO/RTO, or a new denormalized projection. Every decision includes migration impact, operational cost, privacy impact, and rollback/forward-fix strategy.
