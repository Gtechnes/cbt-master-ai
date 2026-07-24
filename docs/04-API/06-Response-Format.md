# 06 - Response Format

## Success Envelope

Single resources:

```json
{
  "success": true,
  "data": {
    "id": "1b3d2d8f-54f0-4f5a-9a13-0e7aa9aa1d10",
    "name": "Mathematics"
  },
  "meta": {
    "requestId": "01J9Z8XK4K2R4N5Q4W6Y2D3M8H"
  }
}
```

Collections:

```json
{
  "success": true,
  "data": [{ "id": "...", "name": "Algebra" }],
  "meta": {
    "requestId": "01J9Z8XK4K2R4N5Q4W6Y2D3M8H",
    "pagination": {
      "nextCursor": "eyJpZCI6Ij...",
      "previousCursor": null,
      "hasNextPage": true,
      "limit": 20
    }
  }
}
```

Commands that enqueue work return:

```json
{
  "success": true,
  "data": { "jobId": "...", "status": "QUEUED" },
  "meta": { "requestId": "..." }
}
```

## Serialization Rules

- `DateTime` -> ISO 8601 UTC string.
- UUID -> lowercase string.
- `Decimal` -> JSON number with documented scale.
- `BigInt` -> string to avoid JavaScript precision loss.
- Nullable fields are returned as `null` when part of the stable resource shape.
- Sensitive fields such as `tokenHash`, provider secrets, and internal audit snapshots are never serialized.

Use NestJS `ClassSerializerInterceptor` or explicit response DTOs. Do not serialize Prisma objects directly.
