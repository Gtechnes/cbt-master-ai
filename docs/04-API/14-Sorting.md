# 14 - Sorting

## Syntax

Use `sort` with a comma-separated list. Prefix descending fields with `-`:

```http
GET /api/v1/questions?sort=-publishedAt,id
GET /api/v1/attempts?sort=-submittedAt,id
```

The server appends `id` as a tie-breaker if the client does not provide it. Invalid fields or directions return `400 INVALID_SORT`.

## Allow-list

| Resource        | Sort fields                                             |
| --------------- | ------------------------------------------------------- |
| Exams           | `name`, `createdAt`, `sortOrder`                        |
| Subjects/topics | `name`, `sortOrder`, `createdAt`                        |
| Questions       | `createdAt`, `updatedAt`, `publishedAt`, `difficulty`   |
| Packs           | `createdAt`, `version`, `questionCount`                 |
| Attempts        | `startedAt`, `submittedAt`, `scorePercent`, `createdAt` |
| Metrics         | `accuracyPercent`, `attemptedCount`, `updatedAt`        |
| Notifications   | `createdAt`, `scheduledAt`, `readAt`                    |
| Admin users     | `createdAt`, `lastLoginAt`, `email`                     |

## Safety

Sort fields map to explicit Prisma `orderBy` objects. Never pass raw query parameter strings to Prisma. Sort choice must remain compatible with cursor pagination; the cursor includes all order fields and the final UUID tie-breaker.
