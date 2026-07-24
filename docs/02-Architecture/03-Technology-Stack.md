# 03-Technology Stack

## Overview

This document details the complete technology stack for CBT Master AI, including the mobile application, backend services, admin dashboard, infrastructure, and third-party dependencies.

---

## 1. Mobile Application (Flutter)

| Category               | Technology                          | Version              | Justification                                                                             |
| ---------------------- | ----------------------------------- | -------------------- | ----------------------------------------------------------------------------------------- |
| **Framework**          | Flutter                             | 3.x (stable channel) | Cross-platform; compiles to native ARM code; hot reload for development speed             |
| **Language**           | Dart                                | 3.x                  | Flutter-native; strong typing; null safety by default                                     |
| **State Management**   | Riverpod                            | 2.x                  | Compile-safe providers; no BuildContext dependency; excellent testability                 |
| **Local Storage**      | sqflite_sqlcipher                   | Latest               | Encrypted SQLite for offline question packs and user results                              |
| **Network**            | Dio (with interceptors)             | 5.x                  | HTTP client with interceptors for auth token injection, logging, retry, and offline queue |
| **DI**                 | get_it + injectable                 | Latest               | Service locator pattern for dependency injection; code generation for type safety         |
| **Navigation**         | go_router                           | 14.x                 | Declarative routing; deep link support; nested routes for feature modules                 |
| **HTTP/HTTPS**         | Dart `http` package                 | Latest               | Underlying HTTP transport                                                                 |
| **Push Notifications** | FCM/APNs adapter                    | —                    | Platform push delivery behind a notification port                                         |
| **Authentication**     | firebase_auth + NestJS auth adapter | Latest               | Firebase Auth for MVP with provider-neutral token validation and account linking          |
| **Analytics**          | OpenTelemetry + product events      | —                    | Privacy-aware product and operational telemetry                                           |
| **Crash Reporting**    | Sentry or equivalent                | —                    | Production crash monitoring behind an SDK boundary                                        |
| **Performance**        | OpenTelemetry                       | —                    | App startup and network request monitoring                                                |
| **Image Loading**      | cached_network_image                | 3.x                  | Async image loading with disk and memory caching                                          |
| **Charts/Graphs**      | fl_chart                            | Latest               | Canvas-based charting for analytics dashboards                                            |
| **L10n**               | flutter_localizations + intl        | Latest               | Internationalization support; English primary; Yoruba/Hausa/Igbo v2.0                     |
| **Testing**            | flutter_test + mockito              | Latest               | Unit and widget testing; mockito for mocking dependencies                                 |
| **CI/CD**              | Codemagic or GitHub Actions CI      | —                    | Automated build and deployment to Play Store and App Store                                |

### Flutter Project Structure

```
lib/
├── main.dart
├── core/
│   ├── network/
│   │   ├── network_info.dart
│   │   ├── api_client.dart
│   │   ├── api_interceptor.dart
│   │   └── offline_queue.dart
│   ├── storage/
│   │   ├── database_helper.dart
│   │   └── secure_storage.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── app_typography.dart
│   ├── router/
│   │   └── app_router.dart
│   └── utils/
│       ├── constants.dart
│       ├── validators.dart
│       └── formatters.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/auth_remote_datasource.dart
│   │   │   ├── models/user_model.dart
│   │   │   └── repositories/auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/user.dart
│   │   │   ├── repositories/auth_repository.dart
│   │   │   └── usecases/sign_up.dart
│   │   ├── presentation/
│   │   │   ├── providers/auth_provider.dart
│   │   │   ├── screens/login_screen.dart
│   │   │   ├── screens/register_screen.dart
│   │   │   ├── screens/onboarding_screen.dart
│   │   │   └── widgets/
│   │   └── di/
│   │       └── auth_injection.dart
│   ├── questions/
│   │   ├── data/
│   │   │   ├── datasources/questions_remote_datasource.dart
│   │   │   ├── datasources/questions_local_datasource.dart
│   │   │   ├── models/question_model.dart
│   │   │   └── repositories/questions_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/question.dart
│   │   │   ├── repositories/questions_repository.dart
│   │   │   └── usecases/get_questions_by_topic.dart
│   │   ├── presentation/
│   │   │   ├── providers/questions_provider.dart
│   │   │   ├── screens/subject_list_screen.dart
│   │   │   ├── screens/topic_list_screen.dart
│   │   │   ├── screens/question_screen.dart
│   │   │   ├── screens/practice_test_screen.dart
│   │   │   ├── screens/mock_exam_screen.dart
│   │   │   ├── screens/results_screen.dart
│   │   │   └── widgets/
│   │   └── di/
│   │       └── questions_injection.dart
│   ├── practice/
│   │   └── ... (practice session management, timer, answer tracking)
│   ├── analytics/
│   │   └── ... (dashboard, charts, performance tracking)
│   ├── offline/
│   │   └── ... (download management, sync manager, offline badge)
│   ├── notifications/
│   │   └── ... (push notification handling, local notification scheduling)
│   └── settings/
│       └── ... (user settings, premium management, about)
├── generated/
│   └── router.gr.dart (code-generated by go_router_builder)
└── l10n/
    └── app_localizations.dart
```

---

## 2. Backend (NestJS)

| Category              | Technology                          | Version    | Justification                                                                |
| --------------------- | ----------------------------------- | ---------- | ---------------------------------------------------------------------------- |
| **Framework**         | NestJS                              | 10.x       | TypeScript-first framework; modular architecture; Clean Architecture support |
| **Language**          | TypeScript                          | 5.x        | Type safety across backend; shared types with Prisma                         |
| **ORM**               | Prisma                              | 5.x        | Type-safe DB access; auto-generated client; migration management             |
| **Database**          | PostgreSQL                          | 16.x       | Relational model; JSONB support; AWS RDS managed                             |
| **Database Tool**     | Prisma Migrate                      | Prisma CLI | Schema migrations and seeding                                                |
| **Runtime**           | Node.js                             | 20.x LTS   | V8 performance; NestJS is Node.js-native                                     |
| **Container Runtime** | Docker                              | Latest     | Containerized backend for ECS Fargate                                        |
| **API Documentation** | @nestjs/swagger + Swagger UI        | Latest     | Auto-generated OpenAPI 3.1 docs                                              |
| **Validation**        | class-validator + class-transformer | Latest     | Decorator-based DTO validation                                               |
| **Logging**           | Winston + nestjs-pino               | Latest     | Structured JSON logging; log levels; request tracing                         |
| **Testing**           | Jest + Supertest                    | Latest     | Unit tests for services; integration tests for controllers                   |
| **CI/CD**             | GitHub Actions                      | Latest     | Build, test, deploy backend images                                           |

### NestJS Module Structure

```
src/
├── modules/
│   ├── auth/
│   │   ├── controllers/auth.controller.ts
│   │   ├── services/auth.service.ts
│   │   ├── repositories/auth.repository.ts
│   │   ├── dto/
│   │   │   ├── sign-up.dto.ts
│   │   │   ├── sign-in.dto.ts
│   │   │   └── update-profile.dto.ts
│   │   ├── entities/
│   │   │   └── user.entity.ts
│   │   ├── strategies/
│   │   │   ├── jwt.strategy.ts
│   │   │   └── firebase.strategy.ts
│   │   ├── guards/
│   │   │   ├── jwt-auth.guard.ts
│   │   │   └── firebase-auth.guard.ts
│   │   └── auth.module.ts
│   ├── questions/
│   │   ├── controllers/questions.controller.ts
│   │   ├── services/questions.service.ts
│   │   ├── repositories/questions.repository.ts
│   │   ├── dto/
│   │   │   ├── create-question.dto.ts
│   │   │   ├── update-question.dto.ts
│   │   │   └── question-filter.dto.ts
│   │   ├── entities/question.entity.ts
│   │   └── questions.module.ts
│   ├── practice/
│   │   ├── controllers/practice.controller.ts
│   │   ├── services/practice.service.ts
│   │   ├── repositories/attempt.repository.ts
│   │   ├── dto/
│   │   │   ├── start-test.dto.ts
│   │   │   ├── submit-answer.dto.ts
│   │   │   └── test-result.dto.ts
│   │   ├── entities/
│   │   │   ├── exam-attempt.entity.ts
│   │   │   └── question-answer.entity.ts
│   │   └── practice.module.ts
│   ├── analytics/
│   │   ├── controllers/analytics.controller.ts
│   │   ├── services/analytics.service.ts
│   │   ├── repositories/analytics.repository.ts
│   │   ├── dto/
│   │   │   └── analytics-filter.dto.ts
│   │   └── analytics.module.ts
│   ├── payments/
│   │   ├── controllers/payments.controller.ts
│   │   ├── services/payments.service.ts
│   │   └── payments.module.ts
│   ├── ai/
│   │   ├── controllers/ai.controller.ts
│   │   ├── services/recommendation.service.ts
│   │   └── ai.module.ts
│   ├── admin/
│   │   ├── controllers/admin.controller.ts
│   │   ├── services/admin.service.ts
│   │   └── admin.module.ts
│   └── users/
│       ├── controllers/users.controller.ts
│       ├── services/users.service.ts
│       └── users.module.ts
├── common/
│   ├── guards/
│   │   └── rate-limit.guard.ts
│   ├── interceptors/
│   │   ├── logging.interceptor.ts
│   │   └── error.interceptor.ts
│   ├── filters/
│   │   └── all-exceptions.filter.ts
│   ├── pipes/
│   │   └── validation.pipe.ts
│   ├── decorators/
│   │   └── current-user.decorator.ts
│   └── middleware/
│       └── request-logger.middleware.ts
├── config/
│   ├── app.config.ts
│   └── database.config.ts
├── database/
│   ├── prisma.schema.prisma
│   └── seeds/
└── main.ts
```

---

## 3. Admin Dashboard (Next.js App Router)

| Category             | Technology                          | Version            | Justification                                             |
| -------------------- | ----------------------------------- | ------------------ | --------------------------------------------------------- |
| **Framework**        | Next.js                             | 14.x+ (App Router) | SSR, ISR, API routes; file-based routing                  |
| **Language**         | TypeScript                          | 5.x                | Type safety shared with NestJS backend                    |
| **UI Library**       | shadcn/ui + Tailwind CSS            | Latest             | Accessible, customizable components; Tailwind utility CSS |
| **Charts**           | Recharts                            | Latest             | React charting library for admin analytics                |
| **Data Fetching**    | React Query (TanStack Query)        | 5.x                | Server-state management; caching; refetching              |
| **Auth**             | NextAuth.js (Auth.js)               | 5.x                | Session management for admin dashboard                    |
| **Form Handling**    | React Hook Form + Zod               | Latest             | Type-safe form validation                                 |
| **State Management** | Zustand                             | Latest             | Lightweight, flexible state for admin UI                  |
| **Testing**          | Jest + React Testing Library        | Latest             | Unit and integration tests                                |
| **Deployment**       | AWS S3 + CloudFront (static) or ECS | —                  | Static build served via S3/CloudFront                     |

---

## 4. Infrastructure & DevOps

| Category                    | Technology                        | Version/Type | Justification                                                                             |
| --------------------------- | --------------------------------- | ------------ | ----------------------------------------------------------------------------------------- |
| **Cloud Provider**          | AWS                               | —            | Global infrastructure; Lagos (Africa) region availability; comprehensive managed services |
| **Container Orchestration** | Amazon ECS Fargate                | —            | Serverless containers; auto-scaling; no EC2 management                                    |
| **Container Registry**      | Amazon ECR                        | —            | Stores Docker images for ECS tasks                                                        |
| **CI/CD**                   | GitHub Actions                    | Latest       | Repository-integrated CI/CD; environment secrets                                          |
| **Database**                | Amazon RDS (PostgreSQL)           | 16.x         | Managed PostgreSQL; automated backups; PITR; Multi-AZ for production                      |
| **Cache**                   | Amazon ElastiCache for Redis      | 7.x          | Sub-ms cache reads; pub/sub for real-time; rate limiting                                  |
| **CDN**                     | Amazon CloudFront                 | Latest       | Global edge locations; S3 origin for static assets                                        |
| **Object Storage**          | Amazon S3                         | —            | Question pack storage; user upload storage                                                |
| **DNS**                     | Amazon Route 53                   | —            | DNS management; health checks; traffic routing                                            |
| **SSL/TLS**                 | AWS Certificate Manager           | —            | Free SSL certificates for CloudFront and custom domains                                   |
| **Secrets Management**      | AWS Secrets Manager               | —            | Database credentials, API keys, JWT secrets                                               |
| **Monitoring**              | Prometheus + Grafana              | Latest       | Metrics collection and visualization                                                      |
| **Logging**                 | AWS CloudWatch + Loki (container) | Latest       | Centralized log aggregation                                                               |
| **Tracing**                 | OpenTelemetry + Jaeger            | Latest       | Distributed tracing across services                                                       |
| **Error Tracking**          | Sentry (self-hosted or cloud)     | Latest       | Production error monitoring and alerting                                                  |
| **Load Testing**            | k6 (Grafana k6)                   | Latest       | API performance testing                                                                   |

---

## 5. Third-Party Services

| Service                      | Purpose                 | MVP               | Notes                                                       |
| ---------------------------- | ----------------------- | ----------------- | ----------------------------------------------------------- |
| **Firebase Auth**            | Authentication provider | `[MVP]`           | See ADR-006 for contingency plan                            |
| **Firebase Cloud Messaging** | Push notifications      | `[MVP]`           | FCM for Android and iOS push                                |
| **Firebase Analytics**       | Behavioral analytics    | `[MVP]`           | Can be replaced with Mixpanel or custom analytics if needed |
| **Google Sign-In SDK**       | Social login            | `[MVP]`           | Platform SDKs for Android and iOS                           |
| **Apple Sign-In SDK**        | Social login (iOS)      | `[FUTURE - v1.1]` | Required for App Store compliance                           |
| **Stripe**                   | Payment processing      | `[FUTURE - v1.1]` | In-app purchase and subscription management                 |
| **AppsFlyer or Branch**      | Attribution tracking    | `[FUTURE - v1.1]` | Marketing attribution                                       |

---

## 6. Version Compatibility Matrix

| Component                 |   Minimum Version    | Recommended Version |
| ------------------------- | :------------------: | :-----------------: |
| Flutter SDK               |         3.16         |     3.22 (LTS)      |
| Dart                      |         3.2          |         3.4         |
| Node.js (Backend + Admin) |        20 LTS        |        20.x         |
| PostgreSQL                |          15          |        16.x         |
| Redis                     |         7.0          |         7.2         |
| NestJS                    |          10          |     10.x (LTS)      |
| Prisma                    |          5           |         5.x         |
| Next.js                   |          14          |     14.x (LTS)      |
| Docker                    |          24          |        25.x         |
| Android SDK               | API 24 (Android 7.0) | API 34 (Android 14) |
| Xcode (iOS)               |          14          |        16.x         |

---

## 7. Key Dependencies

### Flutter (pubspec.yaml highlights)

```yaml
# See actual pubspec.yaml for full list
dependencies:
  flutter:
    sdk: flutter
  riverpod: ^2.5.0
  go_router: ^14.0.0
  dio: ^5.4.0
  sqflite_sqlcipher: ^3.0.0
  firebase_auth: ^4.16.0
  firebase_messaging: ^14.7.0
  cloud_firestore: ^4.14.0
  firebase_analytics: ^10.8.0
  firebase_crashlytics: ^3.4.0
  fl_chart: ^0.66.0
  cached_network_image: ^3.3.1
  flutter_localizations:
    sdk: flutter
  intl: ^0.19.0
  get_it: ^7.6.0
  injectable: ^2.3.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: ^5.4.0
  build_runner: ^2.4.0
  injectable_generator: ^2.4.0
  go_router_builder: ^2.7.0
```

### Backend (package.json highlights)

```json
{
  "dependencies": {
    "@nestjs/common": "^10.4.0",
    "@nestjs/core": "^10.4.0",
    "@nestjs/platform-express": "^10.4.0",
    "@nestjs/swagger": "^7.4.0",
    "@nestjs/jwt": "^10.2.0",
    "@nestjs/passport": "^10.2.0",
    "@prisma/client": "^5.18.0",
    "prisma": "^5.18.0",
    "winston": "^3.14.0",
    "passport": "^0.7.0",
    "passport-jwt": "^4.0.1",
    "class-validator": "^0.14.1",
    "class-transformer": "^0.5.1",
    "helmet": "^7.1.0",
    "rate-limiter-flexible": "^3.0.0"
  },
  "devDependencies": {
    "jest": "^29.7.0",
    "supertest": "^7.0.0",
    "@types/node": "^20.14.0",
    "ts-jest": "^29.3.0",
    "eslint": "^9.0.0"
  }
}
```

### Admin (package.json highlights)

```json
{
  "dependencies": {
    "next": "^14",
    "react": "^18",
    "react-dom": "^18",
    "@tanstack/react-query": "^5",
    "recharts": "^2.12",
    "@hookform/resolvers": "^3.9",
    "zod": "^3.23",
    "next-auth": "^5",
    "zustand": "^5",
    "tailwindcss": "^3.4",
    "@radix-ui/react-dialog": "^1.1",
    "@radix-ui/react-slot": "^1.1"
  }
}
```
