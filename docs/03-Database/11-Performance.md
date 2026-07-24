# 11 - Performance

## Targets

The database must support at least 10,000 concurrent active sessions and 100,000+ questions while keeping normal API queries within the product targets: P95 database query time <= 100 ms and P99 API latency <= 500 ms. Measure these at realistic Nigerian mobile network traffic patterns, not only local development.

## Query Design

- Retrieve question lists with explicit `select`, stable ordering, cursor pagination, and published/soft-delete predicates.
- Do not use `ORDER BY RANDOM()` for large pools. Select from a precomputed candidate set, randomize bounded IDs in application code, or use a seeded sampling strategy.
- Submit an attempt in one transaction and compute result values server-side from the question/version used by the attempt.
- Batch analytics aggregation from attempts and answers; avoid per-answer queries (N+1).
- Keep JSON properties for flexible metadata, but promote frequently filtered fields to typed columns.
- Use `EXPLAIN (ANALYZE, BUFFERS)` on representative datasets before adding indexes.

## Connections and Pooling

Use a bounded Prisma connection pool per API instance and a separate restricted pool for migrations/jobs. A pooler may sit in front of PostgreSQL, but migrations and long-running transactions use `DIRECT_URL`. Size the total across all replicas below the database connection limit and monitor wait time, idle-in-transaction sessions, and pool exhaustion.

## Growth Plan

| Growth stage         | Database strategy                                                                                                |
| -------------------- | ---------------------------------------------------------------------------------------------------------------- |
| MVP                  | Single managed PostgreSQL primary, multi-zone standby, Redis cache, read replicas only when measured             |
| 100k MAU             | Read replica for dashboards/content, async analytics projection, object storage for packs                        |
| Higher write volume  | Partition append-heavy `analytics_events` and possibly `audit_events` by month; archive old partitions           |
| Regional expansion   | Primary remains authoritative; read replicas/region-local caches reduce latency; conflict rules remain API-owned |
| Very large analytics | Stream events to a warehouse; keep relational aggregates needed for product reads                                |

## Partitioning and Archival

Partition only after query and write metrics demonstrate a benefit. Monthly partitioning by `occurredAt` is appropriate for append-only events. Archive old analytics and audit data before dropping a partition, with legal retention and restore verification. Do not partition core transactional tables prematurely.

## Monitoring Signals

Track slow queries, database CPU/IOPS, cache hit ratio, locks, deadlocks, replication lag, table/index bloat, autovacuum health, connection usage, transaction duration, and failed constraint counts. Alert on sustained regression rather than one noisy query.
