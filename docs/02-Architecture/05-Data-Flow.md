# 05-Data-Flow

## Overview

This document describes the end-to-end data flows for the three core user journeys in CBT Master AI: (1) taking a practice test, (2) viewing analytics, and (3) admin question management. Each flow shows the path of data through the system, including offline scenarios.

---

## Data Flow 1: Student Takes a Practice Test (Online)

```
 ┌─────────┐     1. Select Topic      ┌─────────┐
 │ Student │ ─────────────────────────▶ │ Flutter │
 └─────────┘                            │  App    │
                                         └────┬────┘
                                              │
                         2. GET /questions?  │
                         subject=math&topic= │
                         algebra&limit=20    │
                    ════════╗               │
                    ║  Cache  ║═════════════│▶ Redis Cache
                    ╚════════╝               │
                         ┌───────────────────┘
                         │  MISS (not cached or expired)
                         ▼
                    ┌─────────────┐
                    │ NestJS API  │
                    │             │
                    │ 3. Validate │
                    │    Request  │
                    └──────┬──────┘
                           │
                           ▼
                    ┌─────────────┐
                    │ Question    │
                    │ Controller  │
                    │ (Validation │
                    │  Pipe)      │
                    └──────┬──────┘
                           │
                           ▼
                    ┌─────────────┐
                    │ Question    │
                    │ Service     │
                    │ (Business   │
                    │  Logic)     │
                    └──────┬──────┘
                           │
                           ▼
                    ┌─────────────┐
                    │ Question    │
                    │ Repository  │
                    │ (Implements │
                    │  Interface) │
                    └──────┬──────┘
                           │
                           ▼
                    ┌─────────────┐     4. Query
                    │ Prisma      │─────▶ PostgreSQL (RDS)
                    │ Client      │     SELECT * FROM questions
                    └─────────────┘        WHERE subject=math
                                           AND topic=algebra
                                           AND status='published'

                           │
                           ▼ 5. Return questions + cache
                    ┌─────────────┐
                    │ NestJS API  │ ◀──── 200 OK {questions}
                    └──────┬──────┘
                           │
                           ▼ 6. JSON response
                    ┌─────────────┐
                    │ Flutter App │
                    │             │
                    │ 7. Render   │
                    │  questions  │
                    │  in UI      │
                    └──────┬──────┘
                           │
                           ▼ 8. Display question + timer
                    ┌─────────────┐
                    │ Student     │
                    │ Answers     │
                    │ Questions   │
                    └──────┬──────┘
                           │
                           ▼ 9. Submit answers
                    ┌─────────────┐
                    │ Flutter App │──▶ Save answer locally
                    │             │    (SQLCipher: pending_upload=true)
                    └─────────────┘
                           │
                           ▼ 10. POST /practice/submit
                    ┌─────────────┐
                    │ NestJS API  │
                    │             │
                    │ 11. Calculate│
                    │  score, store│
                    │  attempt     │
                    └──────┬──────┘
                           │
                           ▼ 12. INSERT results
                    ┌─────────────┐     ┌──────────────┐
                    │ PostgreSQL   │────▶│ question_answers
                    │ DB           │     │ exam_attempts │
                    └──────────────┘     └──────────────┘
                           │
                           ▼ 13. Update analytics
                    ┌─────────────┐
                    │ Analytics   │
                    │ Service     │────▶ UPDATE user_analytics
                    └─────────────┘        SET topic_accuracy=...
                    │
                    ▼ 14. Emit analytics event
                    ┌─────────────┐
                    │ Prometheus  │────▶ Metrics dashboard
                    │ + Grafana   │
                    └─────────────┘
                           │
                           ▼ 15. 201 Created + result summary
                    ┌─────────────┐
                    │ Flutter App │
                    │ → Display   │
                    │  Results    │
                    └─────────────┘
```

### Offline Variant (Data Flow 1-Offline)

Steps 2–6 are replaced:

- Flutter checks SQLCipher local DB for downloaded questions for the topic.
- If questions are not downloaded locally, the UI shows "Download available — go online to practice."
- Steps 10–12 are modified: test results are stored locally with `pending_sync=true`. When connectivity is restored, a background sync job uploads results (see Offline Architecture doc).

---

## Data Flow 2: Student Views Analytics Dashboard

```
 ┌─────────┐     1. Open Dashboard      ┌─────────┐
 │ Student │ ──────────────────────────▶ │ Flutter │
 └─────────┘                              │  App    │
                                          └────┬────┘
                                               │
                                2. GET /api/v1/analytics/dashboard
                                               │
                                               ▼
                                          ┌─────────────┐
                                          │ NestJS API  │
                                          │             │
                                          │ 3. Auth     │
                                          │  Guard      │
                                          └──────┬──────┘
                                                 │
                                                 ▼
                                          ┌─────────────┐
                                          │ Analytics   │
                                          │ Controller  │
                                          └──────┬──────┘
                                                 │
                                                 ▼
                                          ┌─────────────┐
                                          │ Analytics   │
                                          │ Service     │
                                          └──────┬──────┘
                                                 │
                              ┌──────────────────┼──────────────────┐
                              ▼                  ▼                  ▼
                       ┌─────────────┐  ┌─────────────┐  ┌──────────────┐
                       │ PostgreSQL   │  │ Redis       │  │ Firebase      │
                       │ (analytics   │  │ (cached     │  │ Analytics     │
                       │  aggregates) │  │  agg data)  │  │ (event trace)│
                       └──────┬──────┘  └──────┬──────┘  └──────────────┘
                              │                  │
                              ▼                  ▼
                       ┌─────────────┐  ┌─────────────┐
                       │ 4. Query    │  │ 5. Cache    │
                       │  aggregated │  │  response   │
                       │  score data │  │  with TTL   │
                       └──────┬──────┘  └─────────────┘
                              │
                              ▼ 6. 200 OK {dashboard_data}
                       ┌─────────────┐
                       │ 7. Render   │
                       │  Charts     │
                       │  (fl_chart) │
                       └──────┬──────┘
                              │
                              ▼ 8. Display dashboard to student
                       ┌─────────────────┐
                       │ Student Views   │
                       │ Score Trend +   │
                       │ Subject Accuracy│
                       └─────────────────┘
```

---

## Data Flow 3: Admin Uploads Questions (Bulk CSV)

```
 ┌─────────┐     1. Upload CSV File      ┌─────────────┐
 │ Admin   │ ───────────────────────────▶ │ Next.js     │
 └─────────┘                              │ Admin       │
                                          │ Dashboard   │
                                          └──────┬──────┘
                                                 │
                                      2. POST /api/v1/admin/questions/bulk
                                                 │
                                                 ▼
                                          ┌─────────────┐
                                          │ Admin API   │
                                          │ NestJS      │
                                          └──────┬──────┘
                                                 │
                                                 ▼
                                          ┌─────────────┐
                                          │ Validate CSV│
                                          │ - Header    │
                                          │ - Row count │
                                          │ - Field map │
                                          └──────┬──────┘
                                                 │
                              ┌──────────────────┼──────────────────┐
                              ▼                  ▼                  ▼
                       ┌─────────────┐  ┌─────────────┐  ┌──────────────┐
                       │ Valid rows  │  │ Invalid     │  │ Duplicate     │
                       └──────┬──────┘  │ rows → error│  │ detection     │
                              │        └─────────────┘  └──────────────┘
                              ▼
                       ┌─────────────┐     3. Prisma
                       │ INSERT into  │────▶ CREATE questions (status=Draft)
                       │ questions    │     (batch_id for traceability)
                       │ (bulk insert)│
                       └─────────────┘
                              │
                              ▼ 4. Return {success_count, failure_count, errors}
                       ┌─────────────┐
                       │ Admin sees  │
                       │ upload results│
                       └─────────────┘
```

---

## Data Flow 4: Question Publish Workflow

```
  ┌─────────────────────────────────────────────────────────┐
  │                                                         │
  │ Draft ──▶ Under Review (assigned to SME) ──▶ Approved  │
  │                                                         │
  │         ◄──── Reject (with reason) ──────────────────  │
  │                                                         │
  │ Approved ──▶ Queued for Publish ──▶ Published           │
  │                         (scheduled publish_date)        │
  │                                                         │
  │ All transitions logged with actor + timestamp           │
  └─────────────────────────────────────────────────────────┘
```

---

## Data Flow 5: Offline Sync (Test Results Upload)

```
 ┌─────────┐   1. Take test offline   ┌─────────┐
 │ Student │ ────────────────────────▶ │ Flutter │
 │ (Mobile)│                          │ Local   │
 └─────────┘                            │ SQLCipher│
                                         │ (Pending│
                                         │ Sync)   │
                                         └────┬────┘
                                              │
                                              ▼
                                   ┌──────────────────┐
                                   │ Store attempt +  │
                                   │ answers locally  │
                                   │ pending_sync=true│
                                   └────────┬─────────┘
                                            │
                                            ▼
  ┌─────────┐   3. Connectivity detected  ┌─────────┐
  │ Student │ ──────────────────────────▶ │ Flutter │
  │ (Mobile)│   (network state change)    │ Sync    │
  └─────────┘                              │ Engine  │
                                          └────┬────┘
                                               │
                                               ▼
                                    ┌──────────────────┐
                                    │ POST /api/v1/sync/│
                                    │ upload            │
                                    │ {attempt_data,    │
                                    │  timestamp,       │
                                    │  version}         │
                                    └────┬─────────────┘
                                         │
                                         ▼
                                  ┌──────────────────┐
                                  │ NestJS Backend   │
                                  │ Sync Controller  │
                                  └────┬─────────────┘
                                       │
                                       ▼
                                  ┌──────────────────┐
                                  │ Conflict Check   │
                                  │ (timestamp-based)│
                                  └────┬─────────────┘
                                       │
                         ┌─────────────┼─────────────┐
                         ▼             ▼             ▼
                  ┌───────────┐ ┌────────────┐ ┌───────────┐
                  │ No Conflict│ │ Client wins│ │ Server wins│
                  │ (newest)   │ │ (test data)│ │ (account  │
                  │            │ │            │ │  data)    │
                  └─────┬─────┘ └─────┬──────┘ └─────┬─────┘
                        │              │               │
                        ▼              ▼               ▼
                  ┌───────────┐ ┌────────────┐ ┌───────────┐
                  │ INSERT     │ │ Merge local│ │ Accept     │
                  │ record     │ │ + server   │ │ server     │
                  │            │ │ state      │ │ state      │
                  └───────────┘ └────────────┘ └───────────┘
                        │              │               │
                        └──────────────┼───────────────┘
                                       ▼
                                  ┌──────────────────┐
                                  │ Update sync status│
                                  │ to "synced"       │
                                  │ Return next_sync  │
                                  │ token             │
                                  └──────────────────┘
                                       │
                                       ▼
                                  ┌──────────────────┐
                                  │ Flutter clears   │
                                  │ pending sync for  │
                                  │ this operation    │
                                  └──────────────────┘
```

---

## Data Store Schema Overview

### PostgreSQL Tables (Core)

| Table              | Description                  | Key Columns                                                                                              |
| ------------------ | ---------------------------- | -------------------------------------------------------------------------------------------------------- |
| `users`            | User accounts                | id (UUID), email, name, premium_until, created_at                                                        |
| `user_analytics`   | Aggregated user performance  | user_id, subject, topic, accuracy, question_count, avg_time_ms                                           |
| `exam_attempts`    | Test/exam completion records | id, user_id, subject, topic, mode (practice/mock), score, accuracy_pct, started_at, completed_at         |
| `question_answers` | Individual answer records    | id, attempt_id, question_id, selected_option_index, is_correct, time_spent_ms                            |
| `questions`        | Question bank                | id, text, options (JSONB), correct_option_index, subject, topic, difficulty, status, source, explanation |
| `question_batches` | Bulk upload tracking         | id, uploaded_by, status, success_count, failure_count, created_at                                        |
| `question_version` | Question audit log           | question_id, version, changed_by, change_type, timestamp                                                 |

### Redis Keys

| Key Pattern                       | Purpose                          | TTL                     |
| --------------------------------- | -------------------------------- | ----------------------- |
| `questions:{subject}:{topic}`     | Cached question list for a topic | 1 hour                  |
| `user:analytics:{user_id}`        | Cached analytics dashboard data  | 1 hour                  |
| `session:{jti}`                   | JWT token blacklist for logout   | Token expiry + buffer   |
| `rate_limit:{user_id}:{endpoint}` | Rate limiting counters           | 1 minute                |
| `question_batch:{batch_id}`       | Bulk upload processing lock      | Upload duration + 5 min |

### SQLCipher Local Tables (Mobile)

| Table                   | Purpose                                     | Sync Status           |
| ----------------------- | ------------------------------------------- | --------------------- |
| `downloaded_packages`   | Tracks downloaded question packs by topic   | —                     |
| `local_questions`       | Cached questions for offline practice       | —                     |
| `local_exam_attempts`   | Test results taken offline                  | pending_sync → synced |
| `local_analytics_cache` | Cached analytics for offline dashboard view | —                     |
| `pending_sync_queue`    | Queue of operations awaiting server sync    | queued → synced       |
