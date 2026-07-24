# 02 - Entity Relationship Diagrams

## Core Model

```mermaid
erDiagram
    USER ||--o| USER_PROFILE : has
    USER ||--o{ AUTH_IDENTITY : authenticates_with
    USER ||--o{ DEVICE : uses
    USER ||--o{ EXAM_ATTEMPT : owns
    USER ||--o{ SUBSCRIPTION : holds
    EXAM ||--o{ EXAM_SUBJECT : offers
    SUBJECT ||--o{ EXAM_SUBJECT : included_in
    SUBJECT ||--o{ TOPIC : contains
    TOPIC ||--o{ QUESTION : classifies
    SUBJECT ||--o{ QUESTION : groups
    QUESTION ||--|{ QUESTION_OPTION : has
    QUESTION ||--o{ QUESTION_TAG : labelled_with
    TAG ||--o{ QUESTION_TAG : labels
    QUESTION ||--o{ QUESTION_VERSION : versions
    QUESTION ||--o{ CONTENT_REVIEW : reviewed_by
    USER ||--o{ CONTENT_REVIEW : performs
    EXAM ||--o{ QUESTION_PACK : publishes
    QUESTION_PACK ||--|{ PACK_QUESTION : contains
    QUESTION ||--o{ PACK_QUESTION : included_in
    USER ||--o{ PACK_DOWNLOAD : downloads
    QUESTION_PACK ||--o{ PACK_DOWNLOAD : downloaded
```

## Practice, Sync, and Learning

```mermaid
erDiagram
    EXAM_ATTEMPT ||--o{ ATTEMPT_SUBJECT : summarizes
    SUBJECT ||--o{ ATTEMPT_SUBJECT : measures
    EXAM_ATTEMPT ||--|{ ATTEMPT_ANSWER : records
    QUESTION ||--o{ ATTEMPT_ANSWER : answered
    QUESTION_OPTION ||--o{ ATTEMPT_ANSWER : selected
    USER ||--o{ USER_TOPIC_METRIC : owns
    SUBJECT ||--o{ USER_TOPIC_METRIC : aggregates
    TOPIC ||--o{ USER_TOPIC_METRIC : aggregates
    USER ||--o{ SYNC_MUTATION : submits
    DEVICE ||--o{ SYNC_MUTATION : originates
    EXAM_ATTEMPT ||--o{ SYNC_MUTATION : synchronizes
    USER ||--o{ ANALYTICS_EVENT : emits
    DEVICE ||--o{ ANALYTICS_EVENT : emits
    USER ||--o{ RECOMMENDATION : receives
    RECOMMENDATION ||--|{ RECOMMENDATION_ITEM : contains
    QUESTION ||--o{ RECOMMENDATION_ITEM : recommended
    USER ||--o{ STUDY_PLAN : owns
    STUDY_PLAN ||--|{ STUDY_PLAN_ITEM : contains
    USER ||--o{ NOTIFICATION : receives
    USER ||--o{ AUDIT_EVENT : causes
```

## Cardinality Notes

- `QUESTION_OPTION` and `ATTEMPT_ANSWER` are mandatory child records for normal single-choice content; incomplete drafts may be temporarily exempt until validation.
- `QUESTION_PACK` requires at least one question at publication time. This is enforced in the content publishing transaction because a simple foreign key cannot enforce a non-empty child set.
- `QuestionPack` uses a composite uniqueness rule on exam, optional subject, and version; the production migration should use a PostgreSQL partial unique index for nullable `subjectId` if multiple NULL packs are allowed.
- Generic audit relationships intentionally use `entityType` and `entityId`; they are not foreign keys because one audit table records changes across multiple aggregates.
