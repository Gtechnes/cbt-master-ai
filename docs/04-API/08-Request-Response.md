# 08 - Request and Response Examples

## Start Practice Attempt

```http
POST /api/v1/attempts HTTP/1.1
Authorization: Bearer eyJ...
Content-Type: application/json
Idempotency-Key: 01J9Z8XK4K2R4N5Q4W6Y2D3M8H

{
  "type": "PRACTICE",
  "subjectId": "5d4b5c83-3f10-4d6f-8c9e-0be18a39b6d1",
  "topicId": "8b6796c9-41ad-47dc-9d63-2ea71b7424f0",
  "questionCount": 20,
  "durationSeconds": 1800,
  "offlinePackId": null
}
```

```json
{
  "success": true,
  "data": {
    "id": "0d0b14b9-02e6-4a53-b734-0f4d6d4a2f3a",
    "type": "PRACTICE",
    "status": "IN_PROGRESS",
    "questionCount": 20,
    "startedAt": "2026-07-24T16:00:00Z",
    "expiresAt": "2026-07-24T16:30:00Z",
    "questions": [
      { "id": "...", "text": "...", "options": [{ "id": "...", "position": 0, "text": "..." }] }
    ]
  },
  "meta": { "requestId": "01J..." }
}
```

## Submit an Answer

```http
POST /api/v1/attempts/0d0b14b9-02e6-4a53-b734-0f4d6d4a2f3a/answers
Authorization: Bearer eyJ...
Idempotency-Key: 01JANSWER...
Content-Type: application/json

{
  "questionId": "e1c8d08c-9ce3-4dc8-bc53-d166d3c0da31",
  "selectedOptionId": "b88f3f6f-9e73-4a7a-9bf4-6d4d0fd3cb45",
  "timeSpentMs": 42000,
  "flagged": true
}
```

The in-progress response does not expose correctness:

```json
{
  "success": true,
  "data": {
    "questionId": "e1c8d08c-9ce3-4dc8-bc53-d166d3c0da31",
    "selectedOptionId": "b88f3f6f-9e73-4a7a-9bf4-6d4d0fd3cb45",
    "flagged": true
  },
  "meta": { "requestId": "01J..." }
}
```

## Submit Attempt

```http
POST /api/v1/attempts/0d0b14b9-02e6-4a53-b734-0f4d6d4a2f3a/submit
Authorization: Bearer eyJ...
Idempotency-Key: 01JSUBMIT...
Content-Type: application/json

{ "clientCompletedAt": "2026-07-24T16:22:04Z" }
```

```json
{
  "success": true,
  "data": {
    "id": "0d0b14b9-02e6-4a53-b734-0f4d6d4a2f3a",
    "status": "SUBMITTED",
    "questionCount": 20,
    "correctCount": 15,
    "scorePercent": 75.0,
    "submittedAt": "2026-07-24T16:22:06Z"
  },
  "meta": { "requestId": "01J..." }
}
```

## Validation Failure

```http
HTTP/1.1 422 Unprocessable Entity
```

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "One or more fields are invalid.",
    "details": [{ "field": "questionCount", "reason": "must be between 10 and 100" }],
    "requestId": "01J...",
    "retryable": false
  }
}
```
