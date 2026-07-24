# 11 - Rate Limiting

## Policy

Rate limits protect availability and fairness. Use Redis-backed token bucket or sliding-window counters in a global NestJS guard. The key combines authenticated user ID, route class, and source IP; unauthenticated routes use IP plus a provider/device fingerprint where available.

| Bucket                 | Limit |                     Window |
| ---------------------- | ----: | -------------------------: |
| Auth exchange/login    |    10 |          15 minutes per IP |
| Refresh/logout         |    30 | 15 minutes per user/device |
| Standard reads         |   100 |          1 minute per user |
| Practice mutations     |   120 |          1 minute per user |
| Analytics event ingest |   300 |   1 minute per user/device |
| AI recommendations     |    20 |            1 hour per user |
| Admin mutations        |    60 |         1 minute per admin |
| Webhooks               |   600 |      1 minute per provider |
| Upload/import          |    10 |           1 hour per admin |

Limits are deployment configuration, not client assumptions. Return headers:

```http
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 42
X-RateLimit-Reset: 1763985660
Retry-After: 17
```

## 429 Response

Use error code `RATE_LIMITED`, status 429, `retryable: true`, and `Retry-After`. Do not reveal whether a user account exists in auth rate-limit messages.

## Bypass and Operations

Health endpoints are allow-listed but still protected from abuse at the edge. Internal service identities have separate quotas and are never exempt from authentication. Admins cannot bypass user limits from the UI. Alert on bursts, distributed failures, and repeated auth failures.
