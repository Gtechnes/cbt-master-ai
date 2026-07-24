# 01 - Domain Model

## Bounded Contexts

| Context            | Core aggregates                              | Database responsibility                                        |
| ------------------ | -------------------------------------------- | -------------------------------------------------------------- |
| Identity           | User, UserProfile, AuthIdentity, Device      | Stable internal identity, roles, session and device references |
| Content            | Exam, Subject, Topic, Question, QuestionPack | Curated, versioned question bank and downloadable releases     |
| Practice           | ExamAttempt, AttemptSubject, AttemptAnswer   | Durable test state and authoritative scoring inputs            |
| Learning Analytics | UserTopicMetric, AnalyticsEvent              | Rebuildable performance summaries and event history            |
| Synchronization    | SyncMutation                                 | Idempotent offline-to-server mutation inbox                    |
| Monetization       | Subscription                                 | Provider-neutral entitlement state and billing references      |
| Personalization    | Recommendation, StudyPlan                    | AI outputs with model/version provenance                       |
| Engagement         | Notification                                 | Delivery state for user notifications                          |
| Governance         | AuditEvent, ContentReview, QuestionVersion   | Accountability, review workflow, and content history           |

## Aggregate Boundaries

- **User:** owns profile, identities, devices, tokens, preferences, and user-owned learning data. A user deletion is a controlled workflow; hard deletion is not performed by ordinary CRUD.
- **Content:** `Question` owns options, tags, versions, and review history. `Subject` owns `Topic`; a topic cannot move between subjects without an explicit migration.
- **Attempt:** `ExamAttempt` owns its subject summaries and answers. Answer writes are accepted only while the attempt is in progress or during an idempotent finalization transaction.
- **QuestionPack:** a pack is a versioned immutable release. Its object-storage payload is addressed by checksum and is never overwritten in place.
- **SyncMutation:** the mutation is the delivery record. Processing must be idempotent on `idempotencyKey`, with conflicts retained for support investigation.

## Lifecycle Rules

| Entity        | Lifecycle                                                      |
| ------------- | -------------------------------------------------------------- |
| User          | Pending verification -> Active -> Suspended or Deleted         |
| Question      | Draft -> In Review -> Approved -> Published -> Archived        |
| Attempt       | In Progress -> Submitted, Abandoned, or Expired                |
| Sync mutation | Pending -> Processing -> Succeeded, Failed, or Conflict        |
| Subscription  | Active -> Grace Period, Paused, Cancelled, Expired, or Revoked |

## Relationship Rules

- A topic belongs to exactly one subject; a question belongs to exactly one topic and subject.
- A question has one or more ordered options. `correctOptionIndex` is retained for the published snapshot, while `AttemptAnswer.selectedOptionId` records the selected option.
- An attempt may be a standalone practice session or reference an exam. An exam may define many subjects through `ExamSubject`.
- A user can download many packs, but the same user/device/pack tuple is unique.
- Analytics metrics are projections keyed by user, topic, and reporting period. They may be rebuilt from attempts and events.
- AI recommendations reference questions but never mutate question correctness, difficulty, or publication status.

## Third Normal Form

Reference data is decomposed into exams, subjects, topics, tags, and join tables. Repeating question options and tags are separate relations. Attempt answers store the selected option reference and computed result, while question content remains in the content context. Deliberate denormalizations are limited to read projections such as `UserTopicMetric`, `AttemptSubject`, and recommendation scores, each with a rebuild path.
