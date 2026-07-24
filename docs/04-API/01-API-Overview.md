# 01 - API Overview

## Architecture

The API is a NestJS modular monolith following Clean Architecture. Controllers translate HTTP into application commands/queries; use cases own business rules; repositories use Prisma; infrastructure adapters integrate Firebase, Redis, object storage, notifications, and billing providers.

```mermaid
flowchart LR
    Mobile[Flutter mobile] -->|HTTPS JSON| Edge[WAF / Load balancer]
    Admin[Next.js admin] -->|HTTPS JSON| Edge
    Edge --> API[NestJS API /api/v1]
    API --> Auth[Firebase Admin token verification]
    API --> DB[(PostgreSQL via Prisma)]
    API --> Cache[(Redis rate limit/cache)]
    API --> Storage[(Object storage question packs)]
    API --> Providers[Billing / push providers]
```

## Resource Areas

| Area           | Resources                                         | Primary consumers    |
| -------------- | ------------------------------------------------- | -------------------- |
| Auth           | auth, users, devices                              | Mobile, admin        |
| Catalog        | exams, subjects, topics, questions, packs         | Mobile, admin        |
| Practice       | attempts, answers, sync                           | Mobile               |
| Analytics      | dashboard, trends, topic metrics, events          | Mobile, admin        |
| AI             | recommendations, study plans, weak areas          | Mobile               |
| Billing        | subscriptions, entitlements, webhooks             | Mobile, backend jobs |
| Administration | question workflow, users, audit                   | Admin                |
| Notifications  | devices, notification preferences, delivery state | Mobile, jobs         |

## Request Pipeline

1. TLS termination and request ID assignment.
2. CORS, Helmet, body-size, JSON parsing, and global rate limit.
3. Firebase/JWT authentication guard when required.
4. Role and resource authorization guard.
5. DTO transformation and `class-validator` validation with whitelist/forbid-unknown settings.
6. Controller delegates to a use case.
7. Repository transaction and domain validation.
8. Response serializer, audit event, metrics, and structured logging.

## Non-goals

The API does not expose Prisma models directly, accept arbitrary SQL/JSON filters, return password or token material, or let clients calculate authoritative scores. WebSockets are reserved for future live exams; REST remains the primary contract.
