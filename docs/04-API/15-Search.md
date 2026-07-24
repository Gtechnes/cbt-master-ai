# 15 - Search

## Question Search

`GET /api/v1/questions?q=quadratic+equation` performs allow-listed content search over published question text, explanation where permitted, topic name, subject name, and tags. Search is scoped by the same authorization and publication rules as ordinary question retrieval.

```http
GET /api/v1/questions?q=photosynthesis&subjectId=...&limit=20
```

## Contract

- `q` is required for search mode, trimmed, 1-200 characters, and normalized to Unicode-safe search text.
- Search terms are tokenized; punctuation and repeated whitespace are ignored.
- Results are ordered by relevance, then `publishedAt desc`, then `id desc`.
- Search does not expose draft, review, archived, soft-deleted, or answer-key-only content to students.
- Exact source references may be queried by admin-only filters.

## Implementation

Start with PostgreSQL full-text search using a generated/search vector and GIN index when volume requires it. Keep the API contract independent from the search engine so PostgreSQL FTS can later be replaced by a managed search service. Do not use `%LIKE%` scans on the full question table in production.

## Search Errors

Return `400 SEARCH_QUERY_INVALID` for empty or overlong terms, `429 RATE_LIMITED` for abuse, and `503 SEARCH_UNAVAILABLE` only when the search dependency is unavailable. A normal catalog filter must remain available as a degraded path when practical.
