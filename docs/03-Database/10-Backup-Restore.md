# 10 - Backup and Restore

## Recovery Targets

| Data                                    |           RPO |           RTO |
| --------------------------------------- | ------------: | ------------: |
| Users, attempts, answers, subscriptions | <= 15 minutes |    <= 2 hours |
| Published content and pack metadata     |   <= 24 hours |    <= 4 hours |
| Analytics events and projections        |   <= 24 hours |   <= 24 hours |
| Redis/cache data                        |   Best effort | <= 30 minutes |

## Backup Plan

- Enable PostgreSQL point-in-time recovery and continuous WAL archiving.
- Take daily full backups and retain weekly recovery points for at least 12 weeks.
- Encrypt backups with a key separate from the database runtime credentials.
- Store copies in an independent account/project and a secondary region.
- Enable object-storage versioning and immutable retention for question-pack artifacts.
- Back up migration history, seed versions, IaC, and secret metadata; never put raw secrets in backups or repositories.

## Restore Procedure

1. Declare the incident and identify the target timestamp and last known-good migration.
2. Provision a clean PostgreSQL instance from versioned infrastructure.
3. Restore the base backup and replay WAL to the target point.
4. Verify checksum, row counts, migration history, constraints, and latest audit event.
5. Run `prisma migrate status`; apply only migrations missing from the restored instance.
6. Deploy the last compatible API image and run synthetic auth, content, attempt, and sync checks.
7. Reconnect application services, warm read caches, and shift traffic gradually.
8. Reconcile mutations received after the restore point using idempotency keys and audit records.

## Restore Validation

A restore is not complete until it proves: users can authenticate, published packs download, a practice attempt can start, an answer can be submitted, a result is computed once, an offline mutation can replay safely, audit events are written, and no prohibited personal data is exposed.

## Drills

Run an automated backup restore weekly and a production-like recovery drill quarterly. Record duration, data loss window, failed checks, and corrective actions. Redis is rebuilt from PostgreSQL and does not change the RPO because it is not authoritative.
