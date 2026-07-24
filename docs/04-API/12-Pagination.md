# 12 - Pagination

## Cursor Pagination

Use cursor pagination for all potentially unbounded collections. The cursor is opaque, signed or integrity-protected, and contains the last stable ordering key plus filter hash. Clients must not decode or construct cursors.

```http
GET /api/v1/questions?limit=20&cursor=eyJ2IjoxLCJpZCI6Ii4uLiJ9
```

The default is 20 and the maximum is 100. The server returns `hasNextPage`, `nextCursor`, and `previousCursor`. A cursor used with different filters returns `400 INVALID_CURSOR`.

## Stable Ordering

The default order is `createdAt desc, id desc`. The cursor includes all tie-breaker fields. Sorting must always end in `id` to prevent duplicates or omissions when records share a timestamp.

## Offset Pagination

Offset pagination is permitted only for bounded administrative reports with an explicit maximum page count. It must not be used for question feeds, attempts, events, notifications, or sync queues.

## Client Rules

- Keep the original filter and sort query when requesting the next cursor.
- Treat an empty page with `hasNextPage: false` as terminal.
- Do not persist cursors across a filter or sort change.
- Retry a failed page request with the same cursor; do not advance locally.
- Use idempotency keys for mutations, not pagination cursors.
