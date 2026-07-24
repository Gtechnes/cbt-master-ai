# 06 - Migrations

## Policy

Schema changes are forward-only, reviewed artifacts. Development uses `prisma migrate dev`; CI verifies migrations against a clean PostgreSQL database; staging and production use `prisma migrate deploy`.

## Expand and Contract

1. **Expand:** add nullable columns, new tables, indexes, or enum values without breaking old application versions.
2. Deploy code that writes both old and new representations when needed.
3. Backfill in bounded, resumable batches with metrics and throttling.
4. Validate counts, nullability, constraints, and query plans.
5. **Contract:** remove old reads/writes, then make columns required or remove deprecated structures in a later release.

Never combine destructive DDL with an application rollout that still depends on the old shape. Mobile clients may remain offline for days, so API and sync payloads require backward compatibility.

## Release Procedure

1. Review the Prisma diff and generated SQL; check lock duration and table size.
2. Test on a production-like snapshot and measure `EXPLAIN (ANALYZE, BUFFERS)` for affected queries.
3. Run migration in staging, then take/verify a production backup checkpoint.
4. Deploy migration with a restricted migration identity.
5. Deploy compatible application code and monitor errors, locks, replication lag, and latency.
6. Record the migration ID and rollback/forward-fix plan in the release record.

## Rollback

Prefer a forward fix. A migration rollback is allowed only when the reverse operation is proven safe and no newer application has written incompatible data. For data changes, use an idempotent repair script with a dry-run, audit output, and bounded batches.

## Migration Safety Checks

- No `DROP TABLE`, destructive column rewrite, or non-concurrent large index without architecture review.
- No unbounded backfill in a request transaction.
- Every migration is tested twice: from the previous release and from a clean database.
- `prisma migrate status` must be clean before deployment.
