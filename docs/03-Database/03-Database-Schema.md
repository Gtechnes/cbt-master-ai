# 03 - Database Schema

## Conventions

All tables use snake_case names through Prisma `@@map`. Primary keys are UUIDs. Timestamps are UTC `timestamptz` values exposed by Prisma as `DateTime`. Dates representing a reporting or study day use PostgreSQL `date`.

## Identity and Access

| Table             | Important columns                         | Constraints and purpose                                                            |
| ----------------- | ----------------------------------------- | ---------------------------------------------------------------------------------- |
| `users`           | email, role, status, deleted_at           | Unique email; role/status enums; soft delete; lockout fields                       |
| `user_profiles`   | user_id, target_exam_id, locale, timezone | One-to-one user extension; cascade with user                                       |
| `auth_identities` | provider, provider_subject                | Unique provider/sub identity; supports Firebase now and other OIDC providers later |
| `refresh_tokens`  | token_hash, expires_at, revoked_at        | Never store raw refresh tokens; indexed expiry/revocation lookup                   |
| `devices`         | installation_id, push_token, last_sync_at | Device registration and sync watermark; soft delete                                |

## Taxonomy and Content

| Table                                                | Important columns                                 | Constraints and purpose                                |
| ---------------------------------------------------- | ------------------------------------------------- | ------------------------------------------------------ |
| `exams`                                              | code, source, duration_seconds                    | Exam-level configuration; soft delete                  |
| `subjects`                                           | code, name, sort_order                            | Reusable subject taxonomy; soft delete                 |
| `exam_subjects`                                      | exam_id, subject_id, weight                       | Many-to-many exam curriculum with composite key        |
| `topics`                                             | subject_id, code, name                            | Topic codes unique within subject                      |
| `questions`                                          | subject_id, topic_id, status, difficulty, version | Published filter path; content ownership and lifecycle |
| `question_options`                                   | question_id, position, text                       | Ordered options; unique position per question          |
| `tags`, `question_tags`                              | name, question/tag IDs                            | Normalized labels and many-to-many relation            |
| `question_versions`                                  | question_id, version, snapshot                    | Immutable JSON snapshot for rollback and audit         |
| `content_reviews`                                    | reviewer, from/to status                          | Workflow history                                       |
| `question_packs`, `pack_questions`, `pack_downloads` | checksum, object key, position                    | Immutable offline releases and user downloads          |

## Practice and Analytics

| Table                | Important columns                              | Constraints and purpose                                            |
| -------------------- | ---------------------------------------------- | ------------------------------------------------------------------ |
| `exam_attempts`      | user_id, status, started_at, score_percent     | Aggregate root; unique client mutation ID for offline finalization |
| `attempt_subjects`   | attempt_id, subject_id, score                  | Subject result projection; composite key                           |
| `attempt_answers`    | attempt/question, selected option, is_correct  | One answer per question per attempt; source for analytics          |
| `user_topic_metrics` | user/topic/period, accuracy                    | Rebuildable summary in 3NF by reporting period                     |
| `analytics_events`   | event name, occurred/received time, properties | Append-oriented product telemetry with idempotency key             |
| `sync_mutations`     | entity, operation, payload, status             | Offline outbox/inbox; replay and conflict tracking                 |

## Future-Ready Modules

`subscriptions` stores provider-neutral entitlements, `recommendations` and `recommendation_items` store AI output provenance, `study_plans` and items store generated schedules, and `notifications` stores delivery state. These tables are isolated so introducing billing or a new model provider does not alter core attempt correctness.

## Database-Level Constraints

Application validation is required for business rules, but migrations should also add checks for option positions (`0..3`), percentage values (`0..100`), non-negative counts/durations, and valid date ranges. PostgreSQL partial indexes should exclude soft-deleted rows from active uniqueness where the business rule permits re-use after deletion.
