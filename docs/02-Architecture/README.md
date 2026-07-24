# CBT Master AI — Technical Architecture Documentation

**Document Version:** 1.0.0  
**Status:** Draft  
**Last Updated:** 2026-07-24  
**Owner:** Solutions Architecture  
**Audience:** Solutions Architects, Backend Engineers, Mobile Engineers, DevOps Engineers, Tech Leads, Security Engineers, QA Engineers

---

## Document Index

| #   | Document                                                         | Description                                                                          |
| --- | ---------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| 01  | [System Overview](01-System-Overview.md)                         | High-level system description, context diagram, and architecture principles          |
| 02  | [Architecture Decisions](02-Architecture-Decisions.md)           | ADR log with rationale and trade-offs for key technology choices                     |
| 03  | [Technology Stack](03-Technology-Stack.md)                       | Complete technology stack with versions, justifications, and alternatives considered |
| 04  | [System Diagram](04-System-Diagram.md)                           | Architecture diagrams (context, container, component) in Mermaid                     |
| 05  | [Data Flow](05-Data-Flow.md)                                     | End-to-end data flow diagrams for core user journeys                                 |
| 06  | [Authentication Architecture](06-Authentication-Architecture.md) | Auth flow, token management, social login, and security design                       |
| 07  | [Mobile Architecture](07-Mobile-Architecture.md)                 | Flutter app architecture, state management, feature structure                        |
| 08  | [Backend Architecture](08-Backend-Architecture.md)               | NestJS backend design, modules, services, and API contracts                          |
| 09  | [Admin Architecture](09-Admin-Architecture.md)                   | Next.js admin dashboard architecture and features                                    |
| 10  | [AI Architecture](10-AI-Architecture.md)                         | AI recommendation engine design, model pipeline, and integration                     |
| 11  | [Offline Architecture](11-Offline-Architecture.md)               | Offline-first design, sync strategy, and conflict resolution                         |
| 12  | [Caching Strategy](12-Caching-Strategy.md)                       | Multi-layer caching strategy with TTLs, eviction, and invalidation                   |
| 13  | [Scalability](13-Scalability.md)                                 | Horizontal scaling plan, database sharding, and CDN strategy                         |
| 14  | [Security Architecture](14-Security-Architecture.md)             | Security layers, threat model, encryption, and compliance                            |
| 15  | [Deployment Architecture](15-Deployment-Architecture.md)         | CI/CD pipeline, infrastructure, and environment strategy                             |
| 16  | [Logging & Monitoring](16-Logging-Monitoring.md)                 | Observability stack, logging levels, alerting, and dashboards                        |
| 17  | [Disaster Recovery](17-Disaster-Recovery.md)                     | RPO/RTO targets, backup strategy, and recovery procedures                            |
| 18  | [Decision Log](18-Decision-Log.md)                               | Chronological log of all architecture decisions with status                          |

## Baseline Architecture

The baseline is a modular monolith exposed through a versioned REST API. The mobile
application is Flutter with Riverpod and an encrypted local SQLite store. The API is
NestJS with PostgreSQL accessed through Prisma. The internal dashboard is Next.js App
Router. Redis, object storage, a CDN, and a managed identity provider are infrastructure
adapters behind application ports. Firebase Auth is the concrete MVP identity provider,
but none of these providers are referenced by domain entities or use cases.

This deliberately keeps the MVP operationally small while preserving seams for later
extraction of AI jobs, notifications, analytics pipelines, and live examination services.

## Cross-Document Contracts

- **API:** `/api/v1`, JSON, OpenAPI 3.1, cursor pagination for unbounded collections.
- **Identity:** the API trusts only verified issuer, audience, expiry, and signature claims;
  provider SDK calls are isolated in the authentication adapter.
- **Data ownership:** PostgreSQL is authoritative for accounts, content, attempts, and
  results. The device is authoritative only for unsynced local work.
- **Sync:** every mutable offline record has a stable ID, `updatedAt`, and idempotency key.
- **Deployability:** every environment is provisioned from versioned IaC and uses the same
  container images promoted through the pipeline.

## Requirement Traceability

| Concern                                         | Primary document                                                                                                                                         | Acceptance signal                                           |
| ----------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| Clean Architecture and feature-first boundaries | [System Overview](01-System-Overview.md), [Mobile Architecture](07-Mobile-Architecture.md), [Backend Architecture](08-Backend-Architecture.md)           | Domain packages compile without infrastructure imports      |
| Offline practice and sync                       | [Offline Architecture](11-Offline-Architecture.md)                                                                                                       | Practice completion survives airplane mode and replays once |
| Security and NDPR/GDPR readiness                | [Security Architecture](14-Security-Architecture.md)                                                                                                     | Threat-model controls and deletion/export tests pass        |
| Operations and recovery                         | [Deployment Architecture](15-Deployment-Architecture.md), [Logging & Monitoring](16-Logging-Monitoring.md), [Disaster Recovery](17-Disaster-Recovery.md) | Restore drill meets RPO/RTO targets                         |

---

## Document Conventions

| Convention   | Meaning                                                                |
| ------------ | ---------------------------------------------------------------------- |
| `ADR-XXX`    | Architecture Decision Record                                           |
| `SEQ-XXX`    | Sequence diagram identifier                                            |
| `COMP-XXX`   | Component identifier                                                   |
| `NFR-XXX`    | Non-functional requirement reference                                   |
| `[ADR]`      | Architecture Decision Record                                           |
| `[PRD]`      | Cross-reference to Product Requirements Document                       |
| ` Mermaid`   | Diagrams use Mermaid syntax compatible with GitHub Markdown and MkDocs |
| `REST`       | Representational State Transfer                                        |
| `gRPC`       | Google Remote Procedure Call                                           |
| `JWT`        | JSON Web Token                                                         |
| `Otel`       | OpenTelemetry                                                          |
| `S3`         | Amazon Simple Storage Service                                          |
| `RDS`        | Amazon Relational Database Service                                     |
| `ECS`        | Amazon Elastic Container Service                                       |
| `ECR`        | Amazon Elastic Container Registry                                      |
| `R53`        | Amazon Route 53                                                        |
| `CloudFront` | Amazon CloudFront CDN                                                  |
| `WAF`        | Web Application Firewall                                               |
| `ACM`        | AWS Certificate Manager                                                |

---

## Architecture Principles

These principles guide all architectural decisions for CBT Master AI:

1. **Clean Architecture** — Dependencies always point inward; domain logic is isolated from infrastructure concerns. The dependency rule is enforced at every layer.
2. **Feature-First Organization** — Code is organized by feature domain, not by technical layer. Each feature is self-contained with its own data model, business logic, UI, and tests.
3. **Offline-First** — Every user-facing feature is designed to work without connectivity. Sync is an enhancement, not a requirement.
4. **Security by Default** — Authentication, authorization, encryption, and input validation are non-optional at every layer.
5. **Observability from Day One** — Logging, metrics, and tracing are built into the system from the start, not bolted on later.
6. **Platform Parity** — Flutter single codebase ensures Android and iOS behave identically. Platform-specific code is isolated behind abstractions.
7. **API-First Design** — Backend services are designed as REST APIs consumed by the mobile client and admin dashboard. API contracts are documented with OpenAPI 3.1.
8. **Incremental Complexity** — Simple solutions are preferred. Complexity is added only when justified by validated user needs.
