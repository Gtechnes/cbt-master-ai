# 02 - REST Standards

## HTTP Semantics

| Method | Meaning                                              | Idempotent                                       |
| ------ | ---------------------------------------------------- | ------------------------------------------------ |
| GET    | Read a resource or collection                        | Yes                                              |
| POST   | Create or execute a command                          | No by default; use `Idempotency-Key` for retries |
| PATCH  | Partial update                                       | Only when the command is designed idempotently   |
| PUT    | Full replacement of an explicitly addressed resource | Yes                                              |
| DELETE | Soft-delete or revoke a resource                     | Yes                                              |

Use plural nouns: `/questions`, `/attempts`, `/question-packs`. Use action subresources only for domain commands such as `/attempts/{id}/submit`, `/auth/refresh`, and `/question-packs/{id}/download-url`.

## Headers

Required or supported headers:

```http
Authorization: Bearer <backend-access-token>
Content-Type: application/json
Accept: application/json
X-Request-Id: 01J...
Idempotency-Key: 01J...    # required for retryable creates/commands
If-Match: "<etag>"         # optional optimistic concurrency
```

Responses include `X-Request-Id`, `X-RateLimit-Limit`, `X-RateLimit-Remaining`, and `X-RateLimit-Reset` where applicable.

## Resource Rules

- Use nested routes only when the child cannot exist meaningfully outside the parent.
- Do not expose soft-deleted records through ordinary reads.
- Return `201 Created` with `Location` for a new resource, `202 Accepted` for async work, and `204 No Content` when no representation is returned.
- Use UTC timestamps, decimal percentages as numbers with two decimal places, and enums from the contract.
- Never change the meaning of an existing field within a version.

## NestJS Implementation

Use controllers per feature, DTOs with `ValidationPipe`, guards for auth/RBAC, interceptors for request IDs and serialization, exception filters for the common error envelope, and Swagger decorators on every public route.
