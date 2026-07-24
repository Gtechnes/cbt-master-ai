# 01-System-Overview

## Context

CBT Master AI is a cross-platform mobile application for exam preparation, serving Nigerian and West African students preparing for JAMB, WAEC, NECO, and Post-UTME standardized examinations. The system consists of three primary applications and supporting infrastructure.

---

## System Context Diagram

```mermaid
graph TB
    subgraph "Users"
        Students["Students (Mobile)"]
        Tutors["Tutors (Mobile + Web)"]
        Admins["Administrators (Web)"]
    end

    subgraph "CBT Master AI System"
        Mobile["Flutter Mobile App<br/>(Android + iOS)"]
        Backend["NestJS Backend<br/>(API Gateway + Services)"]
        AI["AI Recommendation Engine"]
        Admin["Next.js Admin Dashboard"]
    end

    subgraph "Infrastructure"
        DB[("PostgreSQL<br/>RDS")]
        Cache[("Redis<br/>ElastiCache")]
        Storage[("S3 / GCS<br/>File Storage")]
        CDN["Managed CDN"]
        Auth["Firebase Auth<br/>(OIDC adapter)"]
        Push["Firebase Cloud Messaging"]
        Monitor["Monitoring Stack<br/>(Prometheus + Grafana)"]
    end

    Students -->|"HTTPS"| Mobile
    Tutors -->|"HTTPS"| Mobile
    Admins -->|"HTTPS"| Admin
    Mobile -->|"REST API"| Backend
    Mobile -->|"REST API"| Auth
    Mobile -->|"FCM"| Push
    Admin -->|"REST API"| Backend
    Backend --> DB
    Backend --> Cache
    Backend --> Storage
    Backend --> AI
    AI --> DB
    CDN -->|"Cached content"| Mobile
    Monitor -.-> Backend
    Monitor -.-> DB
    Monitor -.-> Cache
```

---

## Architecture Principles

### Clean Architecture

The backend follows the Clean Architecture pattern (Uncle Bob, "Clean Architecture") with concentric dependency layers:

```
┌─────────────────────────────────────────────┐
│            Presentation Layer                │
│         (Controllers / Gateways)            │
│         Depends on: Application              │
├─────────────────────────────────────────────┤
│         Application Layer                    │
│    (Use Cases / Interactors / DTOs)        │
│         Depends on: Domain                   │
├─────────────────────────────────────────────┤
│           Domain Layer                       │
│  (Entities / Value Objects / Interfaces)   │
│         Depends on: Nothing                  │
├─────────────────────────────────────────────┤
│         Infrastructure Layer                 │
│  (Repositories / External Services / DB)   │
│         Depends on: Domain (implements)     │
└─────────────────────────────────────────────┘
```

**Dependency Rule:** Source code dependencies must point only inward. The Domain Layer has no awareness of any outer layer.

### Feature-First Organization

Both mobile (Flutter) and backend (NestJS) codebases are organized by feature domain, not by technical layer:

```
lib/
├── features/
│   ├── auth/
│   │   ├── data/          (repositories, models, datasources)
│   │   ├── domain/        (entities, repositories, use cases)
│   │   ├── presentation/  (providers, screens, widgets)
│   │   └── di/            (dependency injection setup)
│   ├── questions/
│   ├── practice/
│   ├── analytics/
│   ├── offline/
│   └── settings/
├── core/                     (shared cross-cutting concerns)
│   ├── network/
│   ├── storage/
│   ├── theme/
│   └── utils/
```

On the backend:

```
src/
├── modules/
│   ├── auth/
│   │   ├── controllers/
│   │   ├── services/
│   │   ├── repositories/
│   │   ├── dto/
│   │   └── strategies/
│   ├── questions/
│   ├── practice/
│   ├── analytics/
│   ├── ai/
│   ├── payments/
│   └── admin/
├── common/                   (shared modules, guards, interceptors)
├── config/
├── database/
└── main.ts
```

---

## Key Architectural Characteristics

| Characteristic        | Decision                          | Rationale                                                                                                               |
| --------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| **Mobile Framework**  | Flutter (Dart)                    | Single codebase for Android and iOS; excellent performance on budget devices; strong offline support via SQLite         |
| **Backend Framework** | NestJS (TypeScript)               | Node.js ecosystem; modular architecture; strong typing; native support for TypeScript patterns                          |
| **Database**          | Managed PostgreSQL                | Relational model fits question bank, user data, analytics; ACID compliance; JSONB support for flexible fields           |
| **ORM**               | Prisma                            | Type-safe database access; excellent developer experience; migration management; PostgreSQL-native                      |
| **Cache**             | Redis (ElastiCache)               | Low-latency session/cache store; pub/sub for real-time features; TTL-based expiry                                       |
| **Auth**              | Firebase Auth behind OIDC adapter | Managed service reduces auth infrastructure burden; provider SDK and claims mapping are isolated behind an auth adapter |
| **Admin Dashboard**   | Next.js App Router                | React ecosystem; SSR/SSG for admin pages; API routes for backend integration                                            |
| **CDN**               | Managed CDN                       | Global edge locations; integrates with object storage for versioned static assets                                       |
| **Monitoring**        | Prometheus + Grafana              | Open-source; comprehensive metrics; customizable dashboards; alerting via Alertmanager                                  |
| **Deployment**        | Managed container platform        | Immutable containers; no host management; horizontal auto-scaling and health checks                                     |

---

## Cross-Reference to PRD

| PRD Section                                                                     | Architecture Coverage                     |
| ------------------------------------------------------------------------------- | ----------------------------------------- |
| [MVP Scope](../01-Product/08-MVP.md)                                            | Core modules implemented in MVP v1.0      |
| [Functional Requirements](../01-Product/11-Functional-Requirements.md)          | Mapped to backend modules and API routes  |
| [Non-Functional Requirements](../01-Product/12-NonFunctional-Requirements.md)   | Mapped to architecture decisions below    |
| [Offline Architecture](../01-Product/11-Functional-Requirements.md#REQ-OFF)     | Detailed in `11-Offline-Architecture.md`  |
| [AI Requirements](../01-Product/11-Functional-Requirements.md#REQ-AI)           | Detailed in `10-AI-Architecture.md`       |
| [Security Requirements](../01-Product/12-NonFunctional-Requirements.md#NFR-SEC) | Detailed in `14-Security-Architecture.md` |

---

## Assumptions and Constraints

| Type                | Detail                                                                          |
| ------------------- | ------------------------------------------------------------------------------- |
| **Mobile OS**       | Android 7.0+ (API 24), iOS 14+                                                  |
| **Device**          | Minimum 2 GB RAM, 150 MB free storage                                           |
| **Network**         | 2G to 4G; offline-first design                                                  |
| **Region**          | Primary: Nigeria (Africa West); Secondary: West Africa                          |
| **Data Privacy**    | Nigeria Data Protection Regulation (NDPR) compliance required                   |
| **Backend Hosting** | AWS (primary); consideration for African cloud regions as they become available |
| **CI/CD**           | GitHub Actions for build and deployment                                         |
