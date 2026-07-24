# 18 - API Decision Log

| ID      | Decision                                                 | Status   | Rationale                                                                      |
| ------- | -------------------------------------------------------- | -------- | ------------------------------------------------------------------------------ |
| API-001 | REST over HTTPS with JSON is the primary public contract | Accepted | Mobile-friendly, debuggable, cacheable, and aligned with NestJS                |
| API-002 | Version routes with `/api/v1`                            | Accepted | Explicit compatibility boundary for mobile clients                             |
| API-003 | Firebase ID token exchange creates backend JWT sessions  | Accepted | Firebase manages identity while the API owns authorization and stable user IDs |
| API-004 | Use a common success/error envelope                      | Accepted | Predictable client parsing, support correlation, and QA assertions             |
| API-005 | Use cursor pagination for unbounded collections          | Accepted | Stable under writes and efficient for mobile feeds                             |
| API-006 | Allow-list filters and sorting                           | Accepted | Prevent arbitrary query execution and preserve indexability                    |
| API-007 | Use idempotency keys for retryable mutations             | Accepted | Required for offline sync and unreliable mobile networks                       |
| API-008 | Server computes correctness and scores                   | Accepted | Prevent client tampering and preserve authoritative results                    |
| API-009 | RBAC plus resource ownership checks                      | Accepted | Role alone cannot authorize every object-level action                          |
| API-010 | Signed, durable, asynchronous webhooks                   | Accepted | Provider retries and out-of-order events require durable processing            |
| API-011 | OpenAPI 3.1 generated and linted in CI                   | Accepted | Keeps frontend, QA, and backend contracts synchronized                         |
| API-012 | Search engine remains behind an application port         | Accepted | PostgreSQL FTS can scale to a managed search service later                     |

## Governance

Changing authentication, response envelopes, pagination, error codes, score semantics, or resource ownership requires an ADR and consumer review. Endpoint additions require OpenAPI examples and authorization tests. Breaking changes require a new API version and a migration window for offline-capable clients.
