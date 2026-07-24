# 05 - Error Handling

## Error Envelope

Every error uses the same shape from `@Catch()` exception filters:

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "One or more fields are invalid.",
    "details": [{ "field": "count", "reason": "must be between 10 and 100" }],
    "requestId": "01J9Z8XK4K2R4N5Q4W6Y2D3M8H",
    "retryable": false
  }
}
```

`message` is safe for users. `details` contains stable field paths and machine-readable reasons, never stack traces or SQL. `requestId` is suitable for support correlation.

## Status Codes

|      Status | Code examples                                                  | Meaning                                  |
| ----------: | -------------------------------------------------------------- | ---------------------------------------- |
|         400 | `MALFORMED_JSON`, `INVALID_QUERY`                              | Request cannot be parsed                 |
|         401 | `TOKEN_MISSING`, `TOKEN_INVALID`, `TOKEN_EXPIRED`              | Authentication required/failed           |
|         403 | `FORBIDDEN`, `ROLE_REQUIRED`, `OWNERSHIP_REQUIRED`             | Authenticated but not authorized         |
|         404 | `RESOURCE_NOT_FOUND`                                           | Resource is absent or not visible        |
|         409 | `DUPLICATE_RESOURCE`, `STATE_CONFLICT`, `IDEMPOTENCY_CONFLICT` | Current state prevents operation         |
|         412 | `PRECONDITION_FAILED`                                          | ETag/version precondition failed         |
|         413 | `PAYLOAD_TOO_LARGE`                                            | Body or upload exceeds limit             |
|         422 | `VALIDATION_FAILED`, `BUSINESS_RULE_FAILED`                    | Semantically invalid input               |
|         429 | `RATE_LIMITED`                                                 | Request quota exceeded                   |
|         500 | `INTERNAL_ERROR`                                               | Unexpected server failure                |
| 502/503/504 | `UPSTREAM_ERROR`, `SERVICE_UNAVAILABLE`, `UPSTREAM_TIMEOUT`    | Dependency or temporary capacity failure |

## NestJS Mapping

Use `BadRequestException`, `UnauthorizedException`, `ForbiddenException`, `NotFoundException`, `ConflictException`, `UnprocessableEntityException`, and `TooManyRequestsException` only through a global exception filter that maps them to stable API codes. Log stack traces server-side with the request ID.

## Retry Guidance

Clients may retry `429`, `502`, `503`, and `504` with exponential backoff and jitter. Retry mutation requests only when an idempotency key was sent. Do not retry `400`, `401`, `403`, `404`, or validation errors without changing the request.
