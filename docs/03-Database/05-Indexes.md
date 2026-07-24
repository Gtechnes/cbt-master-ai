# 05 - Indexes

Indexes are selected from measured access paths, not added to every column. Every production index must have an owner, expected query, and removal plan.

## Primary Access Paths

| Table                | Index                                        | Query supported                       |
| -------------------- | -------------------------------------------- | ------------------------------------- |
| `users`              | `(status, created_at)`                       | Active-user cohorts and admin counts  |
| `auth_identities`    | `(provider, provider_subject)` unique        | Token subject lookup                  |
| `refresh_tokens`     | `(user_id, revoked_at, expires_at)`          | Rotation and revocation               |
| `topics`             | `(subject_id, is_active, sort_order)`        | Topic navigation                      |
| `questions`          | `(status, subject_id, topic_id, difficulty)` | Published filtered practice retrieval |
| `questions`          | `(status, source, published_at)`             | Published content feeds               |
| `question_versions`  | `(question_id, created_at)`                  | History and rollback                  |
| `question_packs`     | `(status, exam_id, subject_id)`              | Available download catalog            |
| `exam_attempts`      | `(user_id, status, started_at)`              | Resume and history                    |
| `exam_attempts`      | `(user_id, submitted_at)`                    | Score trends                          |
| `attempt_answers`    | `(attempt_id, flagged)`                      | Review navigator                      |
| `user_topic_metrics` | `(user_id, accuracy_percent)`                | Weak-area dashboard                   |
| `sync_mutations`     | `(user_id, status, created_at)`              | Outbox replay                         |
| `sync_mutations`     | `(status, next_attempt_at)`                  | Worker queue polling                  |
| `notifications`      | `(user_id, status, scheduled_at)`            | Delivery worker                       |
| `audit_events`       | `(entity_type, entity_id, occurred_at)`      | Entity history                        |

## Partial and Specialized Indexes

The Prisma schema expresses the portable indexes. Add provider-specific indexes in SQL migrations when measurements justify them:

```sql
CREATE INDEX CONCURRENTLY IF NOT EXISTS questions_published_practice_idx
  ON questions (subject_id, topic_id, difficulty, id)
  WHERE status = 'PUBLISHED' AND deleted_at IS NULL;

CREATE INDEX CONCURRENTLY IF NOT EXISTS sync_mutations_ready_idx
  ON sync_mutations (next_attempt_at, created_at)
  WHERE status IN ('PENDING', 'FAILED');
```

Use `CREATE INDEX CONCURRENTLY` outside a transaction and document the operational step. Do not create overlapping indexes that serve the same leading columns.

## Index Rules

- Every foreign key used in joins or filters gets an index unless a composite index already begins with that key.
- Low-cardinality enum-only indexes are rarely useful; place the enum after a selective tenant/user/content key.
- Avoid indexing large `Json` payloads by default. Add targeted GIN or expression indexes only after query evidence.
- Monitor `pg_stat_user_indexes`, index size, write amplification, and query plans after content and user growth.
