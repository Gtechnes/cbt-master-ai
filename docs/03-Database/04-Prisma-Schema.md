# 04 - Prisma Schema

## Source of Truth

The executable schema is [apps/backend/prisma/schema.prisma](../../apps/backend/prisma/schema.prisma). Prisma models use camelCase fields for TypeScript ergonomics and map to snake_case PostgreSQL tables and columns where required by `@map`/`@@map` conventions.

## Prisma Best Practices

- Keep `generator`, `datasource`, enums, and models in the schema; keep environment values in deployment configuration.
- Use `prisma migrate deploy` in production and commit every migration directory.
- Use explicit relation names when a model has more than one relation to the same target.
- Use `select`/`include` deliberately. Never return answer correctness fields to a client while an attempt is in progress.
- Use interactive `$transaction` for attempt submission, content publishing, subscription webhook handling, and sync mutation processing.
- Use `createMany`/`updateMany` for bounded bulk operations and check affected-row counts.
- Treat `Json` fields as integration payloads or immutable snapshots, not as a replacement for relational columns.
- Use Prisma extensions or repository wrappers for soft-delete filtering; do not rely on every caller remembering `deletedAt: null`.

## Transactional Examples

### Attempt Finalization

1. Lock the attempt row and verify ownership/status.
2. Upsert or validate all answers against the selected attempt.
3. Compute correctness from the server-side question snapshot.
4. Update attempt totals and subject summaries.
5. Insert the idempotency result and enqueue analytics/sync work.
6. Commit once; retries return the existing result for the same mutation key.

### Content Publication

1. Validate taxonomy, exactly four active options, and a valid correct option.
2. Create a `QuestionVersion` snapshot.
3. Transition status and set `publishedAt`.
4. Invalidate question and pack cache keys after commit.

## Generated Client Policy

Pin Prisma CLI and client versions together. CI runs `prisma validate`, `prisma format`, migration status, generated client compilation, and integration tests against PostgreSQL. Generated client artifacts are not hand-edited and should normally be excluded from source control.
