# 16 - Webhooks

## Inbound Providers

| Provider        | Route                                       | Purpose                                  |
| --------------- | ------------------------------------------- | ---------------------------------------- |
| Google Play     | `POST /api/v1/webhooks/billing/google-play` | Subscription purchase/renewal/revocation |
| Apple App Store | `POST /api/v1/webhooks/billing/apple`       | Subscription signed transaction updates  |
| Web billing     | `POST /api/v1/webhooks/billing/web`         | Provider-neutral billing events          |

Webhook endpoints are not authenticated with user JWTs. They authenticate the provider signature, timestamp, certificate/key identity, and event audience. Raw request bytes must be retained briefly for signature verification before JSON parsing.

## Processing

```mermaid
sequenceDiagram
    participant Provider
    participant API as NestJS webhook controller
    participant DB as PostgreSQL
    participant Job as Durable job worker
    Provider->>API: Signed event + event ID
    API->>API: Verify signature and timestamp
    API->>DB: Insert idempotency receipt
    API-->>Provider: 202 Accepted
    API->>Job: Queue event
    Job->>DB: Update subscription transactionally
    Job->>DB: Write audit event
```

Return `202 Accepted` after signature validation and durable receipt, not after all business processing. Duplicate provider event IDs return `200` or `202` without changing state. Invalid signatures return `401`; valid but unsupported event types are acknowledged and audited.

## Rules

- Never trust user or price fields from the client when applying entitlements.
- Use provider event ID as an idempotency key and store provider, subscription ID, event type, received time, and processing status.
- Handle out-of-order events by comparing provider event timestamps and current subscription state.
- Verify that webhook retries cannot extend a subscription twice.
- Alert on signature failures, processing lag, and dead-letter events.
