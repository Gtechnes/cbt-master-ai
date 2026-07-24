# 08 - Naming Conventions

## SQL and Prisma

| Item              | Convention                            | Example                            |
| ----------------- | ------------------------------------- | ---------------------------------- |
| PostgreSQL table  | plural snake_case                     | `exam_attempts`                    |
| PostgreSQL column | snake_case                            | `published_at`                     |
| Prisma model      | singular PascalCase                   | `ExamAttempt`                      |
| Prisma field      | camelCase                             | `publishedAt`                      |
| Enum type         | PascalCase                            | `AttemptStatus`                    |
| Enum value        | SCREAMING_SNAKE_CASE                  | `IN_PROGRESS`                      |
| Primary key       | `id` UUID                             | `id`                               |
| Foreign key       | referenced model + `Id`               | `userId` -> `user_id`              |
| Timestamp         | `createdAt`, `updatedAt`, `deletedAt` | UTC values                         |
| Boolean           | positive `is`/`has` prefix            | `isActive`, `onboardingComplete`   |
| Join table        | singular concepts pluralized          | `exam_subjects`                    |
| Index             | table + columns + purpose             | `questions_published_practice_idx` |

## Semantics

- `createdAt` is immutable creation time. `updatedAt` changes on any mutable update.
- `deletedAt` means soft deleted and must be excluded from ordinary reads.
- `publishedAt`, `submittedAt`, `cancelledAt`, and similar event fields are immutable event timestamps once set.
- IDs in API payloads are opaque UUID strings; clients must not infer meaning from UUIDs.
- Store monetary values as integer minor units in a future billing ledger; subscription provider records currently store provider identifiers and entitlement dates.
- Use `Decimal` for percentages and measured values that require exact scale; do not use floating point for scores persisted as business results.

## API and Event Names

API JSON uses camelCase. Event names use lowercase dot notation, such as `attempt.submitted` and `sync.mutation.failed`. Database audit actions use stable verbs such as `question.publish`, `user.suspend`, and `attempt.submit`.
