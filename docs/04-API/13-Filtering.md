# 13 - Filtering

Filters are allow-listed per resource and validated as DTOs. Unknown filter names return `400 INVALID_QUERY` rather than being ignored.

## Examples

```http
GET /api/v1/questions?subjectId=...&topicId=...&difficulty=MEDIUM&source=JAMB&status=PUBLISHED
GET /api/v1/attempts?status=SUBMITTED&from=2026-07-01T00:00:00Z&to=2026-07-24T23:59:59Z
GET /api/v1/notifications?status=QUEUED&channel=PUSH
GET /api/v1/admin/users?role=STUDENT&status=ACTIVE
```

## Supported Filters

| Resource        | Filters                                                              |
| --------------- | -------------------------------------------------------------------- |
| Exams           | `source`, `isActive`                                                 |
| Subjects/topics | `isActive`, `examId`                                                 |
| Questions       | `subjectId`, `topicId`, `source`, `difficulty`, `status`, `tag`, `q` |
| Packs           | `examId`, `subjectId`, `status`, `version`                           |
| Attempts        | `type`, `status`, `examId`, `subjectId`, `from`, `to`                |
| Metrics         | `subjectId`, `topicId`, `from`, `to`, `minAccuracy`, `maxAccuracy`   |
| Notifications   | `status`, `channel`, `unread`                                        |
| Admin users     | `role`, `status`, `createdFrom`, `createdTo`                         |

## Semantics

Repeated filters are ANDed unless documented otherwise. Multi-value filters use comma-separated enum values, such as `status=ACTIVE,SUSPENDED`; values are validated individually. Dates are inclusive for `from` and exclusive for `to`. Soft-deleted records are excluded by default.

Do not allow arbitrary Prisma `where` objects, field names, SQL fragments, or unbounded regular expressions from clients.
