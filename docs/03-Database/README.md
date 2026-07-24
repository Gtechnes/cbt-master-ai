# CBT Master AI Database

**Status:** Production baseline
**Database:** PostgreSQL 16+
**ORM:** Prisma
**Primary schema:** [apps/backend/prisma/schema.prisma](../../apps/backend/prisma/schema.prisma)

## Purpose

This database is the system of record for identity references, exam taxonomy, question content, practice attempts, results, subscriptions, offline synchronization, AI recommendations, notifications, and audit history. PostgreSQL is authoritative; Redis, device storage, and analytics projections are derived or temporary.

## Documents

| Document                                          | Purpose                                                |
| ------------------------------------------------- | ------------------------------------------------------ |
| [01 Domain Model](01-Domain-Model.md)             | Bounded contexts, aggregates, ownership, and lifecycle |
| [02 ERD](02-ERD.md)                               | Mermaid entity relationship diagrams                   |
| [03 Database Schema](03-Database-Schema.md)       | Table-by-table relational contract                     |
| [04 Prisma Schema](04-Prisma-Schema.md)           | Prisma implementation guidance                         |
| [05 Indexes](05-Indexes.md)                       | Access paths and index rationale                       |
| [06 Migrations](06-Migrations.md)                 | Safe migration and release process                     |
| [07 Seeding](07-Seeding.md)                       | Deterministic reference and development data           |
| [08 Naming Conventions](08-Naming-Conventions.md) | SQL, Prisma, enum, and migration naming rules          |
| [09 Audit Strategy](09-Audit-Strategy.md)         | Immutable audit events and retention                   |
| [10 Backup Restore](10-Backup-Restore.md)         | Backup, restore, and disaster recovery procedures      |
| [11 Performance](11-Performance.md)               | Query, connection, partitioning, and growth guidance   |
| [12 Decision Log](12-Decision-Log.md)             | Database architecture decisions and governance         |

## Non-negotiable Invariants

- All business primary keys are UUIDs; composite keys are used only for associative tables.
- PostgreSQL owns transactional integrity. Do not duplicate authoritative result computation in Redis or the client.
- User-facing mutable records have `createdAt`, `updatedAt`, and `deletedAt` where recovery, privacy, or synchronization requires it.
- Published content is immutable from the client perspective and is versioned before republishing.
- Offline mutations carry an idempotency key and are safe to replay.
- Personal data is minimized, encrypted in transit and at rest, and deleted or anonymized according to the retention policy.

## Environment Contract

Set `DATABASE_URL` for the application connection and `DIRECT_URL` for migration/admin operations when a connection pooler is used. Production migrations run from a controlled deployment identity, never from an application container.
