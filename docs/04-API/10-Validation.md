# 10 - Validation

## Global NestJS Configuration

```typescript
app.useGlobalPipes(
  new ValidationPipe({
    transform: true,
    whitelist: true,
    forbidNonWhitelisted: true,
    forbidUnknownValues: true,
    stopAtFirstError: false,
  }),
);
```

Validate at three boundaries:

1. **Transport:** DTO types, lengths, formats, enums, and unknown fields.
2. **Application:** ownership, state transitions, entitlement, and cross-field rules.
3. **Database:** foreign keys, unique constraints, checks, and transaction isolation.

## Core Rules

| Field/category   | Rule                                                                         |
| ---------------- | ---------------------------------------------------------------------------- |
| UUID             | RFC 4122 UUID; reject arbitrary strings                                      |
| Email            | Normalize lowercase; validate syntax; never use client email as identity key |
| Password         | Firebase policy: minimum 8 characters, uppercase, lowercase, digit           |
| Question count   | Practice 10-100; JAMB mock exactly 180                                       |
| Options          | Exactly four for `SINGLE_CHOICE`; positions 0-3 unique                       |
| Score/accuracy   | 0-100 inclusive; computed by server                                          |
| Duration         | Non-negative; bounded by exam configuration                                  |
| Pagination limit | Default 20, maximum 100                                                      |
| Search text      | 1-200 characters; trim and normalize whitespace                              |
| Timezone         | IANA timezone identifier                                                     |
| Locale           | BCP 47 locale, default `en-NG`                                               |

## State Validation

- Only `DRAFT -> IN_REVIEW -> APPROVED -> PUBLISHED -> ARCHIVED` is valid for content, with admin override audited.
- Only `IN_PROGRESS` attempts accept answers; submit is one-way and idempotent.
- A sync mutation must belong to the authenticated user and must not change another user’s entity.
- A user cannot assign their own role, status, subscription, score, or correctness fields.

## Security Validation

Reject oversized bodies, unknown JSON properties, path/query type coercion that fails validation, dangerous upload MIME types, and untrusted redirect URLs. Validate webhook signatures before parsing business payloads.
