# 12-Caching Strategy

## Overview

CBT Master AI employs a multi-layer caching strategy to minimize latency, reduce backend load, and support offline functionality. Caching is applied at the client, API gateway, server, and database levels with distinct TTLs, invalidation strategies, and eviction policies for each layer.

---

## Caching Layers

### Layer 1: Client-Side Cache (Flutter Mobile)

| Cache Type             | Storage                           | TTL                                         | Invalidation Strategy                             | Purpose                                      |
| ---------------------- | --------------------------------- | ------------------------------------------- | ------------------------------------------------- | -------------------------------------------- |
| **Question Cache**     | SQLCipher (local SQLite)          | Until next question pack download or 7 days | Download new pack on next online session          | Offline question access                      |
| **Analytics Cache**    | SQLCipher (local SQLite)          | 1 hour                                      | Fetch fresh data when online                      | Show cached dashboard when offline           |
| **User Profile Cache** | SQLCipher (local SQLite)          | 24 hours                                    | Update on next `/api/v1/auth/me` call             | Display user info without network            |
| **Image Cache**        | Disk cache (cached_network_image) | 7 days                                      | Standard HTTP cache headers (ETag, Last-Modified) | Avoid re-downloading question images         |
| **API Response Cache** | In-memory (Riverpod cache)        | 5 minutes                                   | TTL expiry; cleared on app restart                | Reduce redundant API calls in single session |

### Layer 2: CDN Cache (CloudFront)

| Cache Type                                  | TTL            | Invalidation Strategy                              | Purpose                                |
| ------------------------------------------- | -------------- | -------------------------------------------------- | -------------------------------------- |
| **Static Assets** (JS, CSS, fonts, images)  | 1 year         | Versioned filenames (`app-v2.3.1.js`)              | App shell and static resources         |
| **Question Pack Downloads**                 | 1 hour         | S3 object versioning + CloudFront invalidation API | Compressed question JSON payloads      |
| **Admin Dashboard Static Pages**            | 24 hours (ISR) | Revalidate on Next.js ISR schedule                 | Pre-rendered admin pages               |
| **API Responses** (cacheable GET endpoints) | 5 minutes      | `Cache-Control: max-age=300` header                | `GET /api/v1/questions` filtered lists |
| **Firebase Config**                         | 12 hours       | Firebase SDK handles refresh                       | Firebase configuration                 |

#### CloudFront Cache Invalidation

```bash
# Manual invalidation (when question packs are updated)
aws cloudfront create-invalidation \
  --distribution-id $DIST_ID \
  --paths "/question-packs/*" "/api/v1/questions/*"

# Programmatic invalidation via nestjs controller
# Triggered when admin publishes new question batch
```

### Layer 3: Server-Side Cache (Redis - ElastiCache)

| Cache Key Pattern                | TTL                       | Invalidation Trigger             | Purpose                              |
| -------------------------------- | ------------------------- | -------------------------------- | ------------------------------------ |
| `questions:{subject}:{topic}`    | 1 hour                    | Question publish/update/deletion | Cached question list for a topic     |
| `questions:pack:{packId}`        | 6 hours                   | Content upload or edit           | Full question pack JSON for download |
| `user:analytics:{userId}`        | 1 hour                    | New practice test submitted      | Dashboard analytics data             |
| `user:profile:{userId}`          | 24 hours                  | Profile update                   | User profile data                    |
| `session:{jti}`                  | Token expiry + 60s buffer | User logout (blacklist)          | JWT token blacklist                  |
| `rate_limit:{userId}:{endpoint}` | 60 seconds                | Sliding window expiry            | Rate limiting counters               |
| `question_batch:{batchId}`       | Upload duration + 300s    | Bulk upload completion           | Processing lock for bulk uploads     |
| `ai:recommendations:{userId}`    | 30 minutes                | New practice test submitted      | AI recommendation results            |
| `exam:active:{userId}`           | Exam duration + 5 minutes | Exam submission                  | Active exam session lock             |

#### Redis Data Structure Selection

| Operation              | Redis Data Type              | Rationale                                                       |
| ---------------------- | ---------------------------- | --------------------------------------------------------------- |
| Question list by topic | Hash (`HSET`/`HGET`)         | Structured key-value; supports partial updates                  |
| Rate limiting          | String with INCR + EXPIRE    | Atomic increment with TTL auto-expiry                           |
| Token blacklist        | Set (`SADD`/`SISMEMBER`)     | Fast membership check for logout tokens                         |
| User session tracking  | Hash (`HSET`) with TTL       | Store session metadata (IP, device, last active)                |
| Pub/sub real-time      | Redis Pub/Sub                | Future real-time features (live mock exam, admin notifications) |
| Leaderboard (future)   | Sorted Set (`ZADD`/`ZRANGE`) | Ranked user scores with O(log N) insertion                      |

### Layer 4: Database Query Cache (PostgreSQL)

| Cache Type             | Mechanism                                | TTL                                     | Purpose                                          |
| ---------------------- | ---------------------------------------- | --------------------------------------- | ------------------------------------------------ |
| **Materialized View**  | `REFRESH MATERIALIZED VIEW CONCURRENTLY` | Every 5 minutes (automated)             | Aggregated analytics data                        |
| **Query Result Cache** | PostgreSQL query cache (shared_buffers)  | Configurable via `effective_cache_size` | Hot query result caching                         |
| **Connection Pool**    | PgBouncer transaction pooling            | Connection lifetime                     | Reuse DB connections; reduce connection overhead |

#### Materialized View: `mv_user_analytics`

```sql
CREATE MATERIALIZED VIEW mv_user_analytics AS
SELECT
  user_id,
  subject,
  topic,
  COUNT(*) AS total_questions,
  SUM(CASE WHEN is_correct THEN 1 ELSE 0 END) AS correct_count,
  ROUND(
    SUM(CASE WHEN is_correct THEN 1 ELSE 0 END)::DECIMAL / NULLIF(COUNT(*), 0) * 100,
    2
  ) AS accuracy_pct,
  ROUND(AVG(time_spent_ms), 2) AS avg_time_ms,
 MAX(attempted_at) AS last_attempted_at
FROM question_answers qa
JOIN exam_attempts ea ON qa.attempt_id = ea.id
GROUP BY user_id, subject, topic;

CREATE UNIQUE INDEX idx_mv_user_analytics_user_subject_topic
  ON mv_user_analytics (user_id, subject, topic);

-- Refresh every 5 minutes via pg_cron
SELECT cron.schedule('every 5 minutes', 'REFRESH MATERIALIZED VIEW CONCURRENTLY mv_user_analytics');
```

### Layer 5: CDN Edge Cache with Signed URLs

For private content (question packs, user-specific downloads):

```mermaid
graph LR
    User["👤 User (Mobile)"] -->|1. Request pack| CDN["CloudFront CDN"]
    CDN -->|2. Check cache| CDN_Check{"Cache Hit?"}
    CDN_Check -->|Yes| CDN -->|3. Return cached response| User
    CDN_Check -->|No| CDN -->|4. Forward to S3 origin| S3["S3 Bucket"]
    S3 -->|5. Verify signed URL| S3_Check{"URL valid?"}
    S3_Check -->|Yes| S3 -->|6. Return content| CDN
    CDN_Check -->|7. Store in edge cache| CDN -->|8. Return with Cache-Control headers| User
    S3_Check -->|No| CDN -->|9. Return 403 Forbidden| User

    style CDN stroke:#FF9900,stroke-width:2px
    style S3 stroke:#FF9900,stroke-width:2px
```

**Signed URL Generation (NestJS):**

```typescript
import { S3Client, PutObjectCommand } from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';

@Injectable()
export class SignedUrlService {
  constructor(
    private readonly s3: S3Client,
    @Inject('S3_BUCKET') private readonly bucket: string,
  ) {}

  async generateDownloadUrl(key: string, expiresIn: number = 3600): Promise<string> {
    const command = new GetObjectCommand({ Bucket: this.bucket, Key: key });
    return getSignedUrl(this.s3, command, { expiresIn });
  }

  async generateUploadUrl(key: string, expiresIn: number = 300): Promise<string> {
    const command = new PutObjectCommand({ Bucket: this.bucket, Key: key });
    return getSignedUrl(this.s3, command, { expiresIn });
  }
}
```

---

## Cache Invalidation Strategy

### Invalidation Triggers

| Event                               | Affected Caches                                                      | Invalidation Method                   |
| ----------------------------------- | -------------------------------------------------------------------- | ------------------------------------- |
| Question published                  | Redis `questions:*`, CloudFront `/question-packs/*`                  | Redis `DEL` + CloudFront invalidation |
| Question edited (draft → published) | Redis `questions:*`, CloudFront `/question-packs/*`                  | Redis `DEL` + CloudFront invalidation |
| Question deleted                    | Redis `questions:*`, CloudFront `/question-packs/*`                  | Redis `DEL` + CloudFront invalidation |
| User submits practice test          | Redis `user:analytics:{userId}`, Redis `ai:recommendations:{userId}` | Redis `DEL`                           |
| User updates profile                | Redis `user:profile:{userId}`                                        | Redis `DEL`                           |
| Admin publishes question batch      | Redis `questions:pack:{packId}`, CloudFront                          | Redis `DEL` + CloudFront invalidation |
| User logout                         | Redis `session:{jti}`                                                | Redis `SET BLACKLISTED`               |
| New question pack uploaded          | CloudFront `/question-packs/{packId}/*`                              | CloudFront invalidation               |

### Cache Warming

After question batch publication, the system proactively warms the Redis cache:

```typescript
// In the publish batch workflow
async warmCacheForBatch(batchId: string): Promise<void> {
  const questions = await this.questionsRepository.findByBatch(batchId);
  const topics = new Set(questions.map(q => `${q.subject}:${q.topic}`));

  for (const topicKey of topics) {
    const cachedQuestions = await this.redis.get(`questions:${topicKey}`);
    if (!cachedQuestions) {
      // Pre-populate cache for frequently accessed topics
      const questions = await this.questionsRepository.findByTopic(topicKey);
      await this.redis.set(
        `questions:${topicKey}`,
        JSON.stringify(questions),
        'EX',
        3600, // 1 hour TTL
      );
    }
  }
}
```

---

## Cache Monitoring and Sizing

### Redis Memory Management

| Parameter               | Value                             | Rationale                                                          |
| ----------------------- | --------------------------------- | ------------------------------------------------------------------ |
| **Max memory**          | 2 GB                              | Sufficient for 100K concurrent users with moderate cache diversity |
| **Eviction policy**     | `allkeys-lru`                     | Evict least recently used keys when memory is full                 |
| **Key TTL enforcement** | All keys have TTL                 | Prevent unbounded memory growth                                    |
| **Monitoring**          | `INFO memory` + Grafana dashboard | Track memory usage, hit rate, evictions                            |

### Cache Hit Rate Targets

| Cache Layer                  |   Target Hit Rate   |              Alert Threshold               |
| ---------------------------- | :-----------------: | :----------------------------------------: |
| Client (SQLCipher)           |        > 85%        | < 70% — investigate offline pack downloads |
| CDN (CloudFront)             |        > 90%        |    < 80% — review cache-control headers    |
| Redis (server)               |        > 80%        |   < 60% — increase cache TTLs or memory    |
| PostgreSQL materialized view | N/A (always served) |      Refresh failure > 5 min — alert       |

---

## Cache Consistency Model

```
┌─────────────────────────────────────────────────────────┐
│                   Consistency Model                      │
│                                                          │
│  Client (SQLCipher)          Server (Redis)             │
│  ─────────────────          ─────────────               │
│  Eventual consistency       Eventual consistency        │
│  with 7-day staleness       with 1-hour staleness       │
│  max                        max                         │
│                                                          │
│  Why:                      Why:                         │
│  - Offline-first design    - User expects fresh data    │
│  - Stale questions are     - Analytics must be timely   │
│    still valid (questions  - Dashboard reflects         │
│    don't change often)       current performance        │
│  - 7 days is the max time  - 1 hour is a balance        │
│    a pack remains cached   between freshness and        │
│    before requiring re     cache load                   │
│    download                 - Prevents cache stampede   │
│                                                              │
│  Consistency enforcement:                                │
│  - On each online session, client checks server for      │
│    newer content versions (ETag / Last-Modified)         │
│  - If server content is newer, client fetches and        │
│    replaces local cache                                   │
│  - Server-side: cache invalidation via Redis DEL +       │
│    pub/sub notification to all ECS tasks                 │
└─────────────────────────────────────────────────────────┘
```

---

## Cross-Cutting Cache Policies

### API Response Caching (NestJS Interceptor)

```typescript
@Injectable()
export class CacheInterceptor implements NestInterceptor {
  async intercept(context: ExecutionContext, next: CallHandler): Observable<any> {
    const request = context.switchToHttp().getRequest();
    const response = context.switchToHttp().getResponse();
    const key = `cache:${request.method}:${request.originalUrl}`;

    // Only cache GET requests with 200 status
    if (request.method !== 'GET') {
      return next.handle();
    }

    const cached = await this.redis.get(key);
    if (cached) {
      response.set('X-Cache', 'HIT');
      return of(JSON.parse(cached));
    }

    response.set('X-Cache', 'MISS');
    return next.handle().pipe(
      tap((data) => {
        this.redis.set(key, JSON.stringify(data), 'EX', 300); // 5 min TTL
      }),
    );
  }
}
```

### Cache Headers Policy

| Endpoint Type                       | Cache-Control Header                | Reason                                   |
| ----------------------------------- | ----------------------------------- | ---------------------------------------- |
| `GET /api/v1/questions`             | `public, max-age=300, s-maxage=600` | CDN caches for 10 min, browser for 5 min |
| `GET /api/v1/analytics/dashboard`   | `private, no-cache`                 | User-specific; must not be cached by CDN |
| `POST /api/v1/practice/submit`      | `no-store`                          | Mutating operation; no caching           |
| `GET /api/v1/questions/:id`         | `public, max-age=3600`              | Individual question; stable content      |
| `GET /question-packs/*` (S3 origin) | `public, max-age=3600, immutable`   | Versioned content; immutable once cached |
| `GET /api/v1/admin/**`              | `no-store, no-cache`                | Admin data; never cached                 |
