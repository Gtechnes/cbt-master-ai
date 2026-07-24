# 10 - User Flows

## First Practice

```mermaid
flowchart LR
    A[Install] --> B[Choose exam]
    B --> C[Sign in or continue setup]
    C --> D[Choose subject]
    D --> E[Choose topic or quick practice]
    E --> F[Practice instructions]
    F --> G[Question session]
    G --> H[Submit]
    H --> I[Results and next action]
```

Target: a new user reaches a first practice question within 3 minutes. Do not require a download, profile completion, or AI setup before the first practice.

## Download for Offline

1. User opens Practice and selects a subject or pack.
2. App displays size, question count, version, checksum status, and available storage.
3. User confirms download; progress remains visible if the app backgrounds.
4. Pack is verified, encrypted locally, and marked Available offline.
5. User can start practice without network; results enter the sync queue.

Failure states include interrupted download, insufficient storage, checksum failure, outdated pack, and account/session expiration. Each state has a retry or recovery action.

## Mock Exam

Select exam -> review rules -> confirm duration/question count -> start timer -> answer/navigate/flag -> attempt submit confirmation -> server/local scoring -> result summary -> review weak areas. Time expiry submits automatically and uses a distinct `Time expired` message.

## Account Recovery

Sign in -> Firebase error -> explain safe recovery path -> password/provider recovery -> Firebase token exchange -> API session. Never show whether an email belongs to an account.

## AI Recommendation

Analytics readiness -> recommendation card with reason -> start targeted practice -> completion event -> updated metric. The UI must offer `Why this?` and a non-AI alternative such as `Choose a topic`.

## Edge Cases

Every flow has designed behavior for offline mode, expired session, back navigation, empty data, slow network, duplicate taps, accessibility text scaling, and destructive confirmation.
