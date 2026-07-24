# 09 - Audit Strategy

## Goals

Audit history answers who changed what, when, through which request, and what the previous and resulting values were. It supports content governance, incident investigation, NDPR/GDPR accountability, and support workflows without turning normal application logs into the system of record.

## `audit_events`

`AuditEvent` is append-only and records `actorUserId`, action, entity type/id, before/after JSON snapshots, request ID, IP address, user agent, and UTC occurrence time. The actor is nullable for system jobs, webhook events, and deleted users. Entity IDs are nullable for collection-level actions.

## Required Actions

- Authentication: login success/failure, lockout, refresh rotation, identity link, logout/revocation.
- Account: profile change, role/status change, export request, deletion/anonymization.
- Content: question create/update, review, approval, publication, archive, pack release.
- Practice: attempt submit, server correction, conflict resolution, result export.
- Billing: subscription activation, renewal, cancellation, provider webhook replay.
- Operations: migration, seed/import, restore, manual support action, feature flag change.

## Privacy and Immutability

Do not store passwords, raw refresh tokens, payment secrets, or unnecessary answer text in audit payloads. Redact sensitive JSON paths before insertion. Application roles have INSERT access through the audit writer but no UPDATE/DELETE access. A separate retention job archives or purges records according to legal policy; it does not allow ordinary operators to edit history.

## Retention

| Audit class           |            Online retention | Archive/delete              |
| --------------------- | --------------------------: | --------------------------- |
| Security and identity |           24 months minimum | Legal/security review       |
| Content workflow      | Life of content + 24 months | Retain with content history |
| User support actions  |                   24 months | Policy-controlled           |
| High-volume telemetry | 90 days in relational store | Aggregated analytics only   |

Retention must be confirmed by the data protection officer and updated when NDPR/GDPR obligations or litigation holds apply.

## Implementation

Use a NestJS interceptor or explicit application service at command boundaries. Database triggers may protect critical tables from direct updates but should not be the only source of semantic action names. Every audit write includes the request trace ID so logs and traces can be correlated without copying personal data into every log line.
