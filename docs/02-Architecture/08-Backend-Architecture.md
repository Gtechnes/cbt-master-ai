# 08-Backend Architecture

## Overview

The NestJS backend follows Clean Architecture with a modular plugin system. Each business domain is isolated in its own NestJS module with clear separation of concerns: controllers (presentation), services (application logic), repositories (domain interfaces), and infrastructure (data access).

---

## Dependency Architecture

```
┌─────────────────────────────────────────────┐
│  Presentation Layer                          │
│  (Controllers + Guards + Interceptors)      │
│  Depends on: Application Layer              │
├─────────────────────────────────────────────┤
│  Application Layer                           │
│  (Services + Use Cases + DTOs + Pipes)      │
│  Depends on: Domain Layer                   │
├─────────────────────────────────────────────┤
│  Domain Layer                                │
│  (Entities + Repository Interfaces +        │
│   Value Objects + Constants)                │
│  Depends on: Nothing                        │
├─────────────────────────────────────────────┤
│  Infrastructure Layer                        │
│  (Repository Implementations + Prisma Client│
│   + External Services + Database Connection │
│   + File Storage + Cache)                   │
│  Depends on: Domain Layer (implements       │
│  repository interfaces)                     │
└─────────────────────────────────────────────┘
```

---

## Module: Auth Module

### NestJS Auth Module Structure

```
src/modules/auth/
├── controllers/
│   ├── auth.controller.ts
│   │   POST   /api/v1/auth/register
│   │   POST   /api/v1/auth/login
│   │   POST   /api/v1/auth/google
│   │   POST   /api/v1/auth/refresh
│   │   POST   /api/v1/auth/logout
│   │   GET    /api/v1/auth/me
│   │   PATCH  /api/v1/auth/profile
│   └── auth.controller.spec.ts
├── services/
│   ├── auth.service.ts
│   │   # Orchestrates: Firebase token verification,
│   │   # user lookup/creation, JWT generation
│   └── auth.service.spec.ts
├── repositories/
│   └── auth.repository.interface.ts
│       # getUserByFirebaseUid(uid: string)
│       # createUser(data: CreateUserDto)
│       # updateRefreshToken(userId: string, token: string)
├── dto/
│   ├── sign-up.dto.ts
│   ├── sign-in.dto.ts
│   ├── update-profile.dto.ts
│   └── jwt-payload.interface.ts
├── entities/
│   └── user.entity.ts
├── strategies/
│   ├── jwt.strategy.ts      # Passport JWT strategy for API guard
│   └── firebase.strategy.ts # Firebase token verification strategy
├── guards/
│   ├── jwt-auth.guard.ts    # Passport JWT guard
│   └── firebase-auth.guard.ts  # Firebase token validator
├── decorators/
│   └── current-user.decorator.ts  # @CurrentUser() to extract user from request
└── auth.module.ts
```

### Auth Service Implementation Pattern

```typescript
@Injectable()
export class AuthService {
  constructor(
    private readonly jwtService: JwtService,
    private readonly authRepository: IAuthRepository,
    private readonly firebaseAdmin: FirebaseAdmin,
  ) {}

  async loginWithFirebase(firebaseToken: string): Promise<AuthResponseDto> {
    const decoded = await this.firebaseAdmin.verifyIdToken(firebaseToken);
    const user = await this.authRepository.findByFirebaseUid(decoded.uid);

    if (!user) {
      const newUser = await this.authRepository.create({
        firebaseUid: decoded.uid,
        email: decoded.email,
        name: decoded.name,
      });
      return this.generateTokens(newUser);
    }

    return this.generateTokens(user);
  }

  private generateTokens(user: User): AuthResponseDto {
    const accessToken = this.jwtService.sign(
      {
        sub: user.id,
        email: user.email,
        iat: Math.floor(Date.now() / 1000),
      },
      { expiresIn: '24h' },
    );

    const refreshToken = crypto.randomUUID();
    // Store refresh token in Redis with TTL of 30 days
    return { accessToken, refreshToken, user: user.toDto() };
  }
}
```

---

## Module: Questions Module

### NestJS Questions Module Structure

```
src/modules/questions/
├── controllers/
│   ├── questions.controller.ts
│   │   GET  /api/v1/questions          (list by filters)
│   │   GET  /api/v1/questions/:id      (single question)
│   │   POST /api/v1/questions-admin    (admin: create)
│   │   PUT  /api/v1/questions-admin/:id
│   │   DELETE /api/v1/questions-admin/:id
│   └── questions.controller.spec.ts
├── services/
│   ├── questions.service.ts
│   │   # Business logic for question retrieval, validation,
│   │   # publish workflow, and analytics aggregation
│   └── questions.service.spec.ts
├── repositories/
│   └── questions.repository.interface.ts
│       # Inherits from ICrudRepository<Question>
│       # Additional: getBySubjectTopic(), search(), getStats()
├── repositories/
│   └── questions.repository.prisma.ts
│       # Prisma client implementation
├── dto/
│   ├── create-question.dto.ts
│   ├── update-question.dto.ts
│   ├── question-filter.dto.ts
│   └── question-response.dto.ts
├── entities/
│   └── question.entity.ts
├── strategies/
│   └── questions.strategy.ts  # Validation strategy for publish workflow
└── questions.module.ts
```

---

## Module: Practice Module

### NestJS Practice Module Structure

```
src/modules/practice/
├── controllers/
│   ├── practice.controller.ts
│   │   POST   /api/v1/practice/start           (begin practice session)
│   │   POST   /api/v1/practice/submit           (submit answers)
│   │   POST   /api/v1/practice/mock-exam       (start mock exam)
│   │   GET  /api/v1/practice/history            (get attempt history)
│   │   GET  /api/v1/practice/attempts/:id       (get single attempt)
│   └── practice.controller.spec.ts
├── services/
│   ├── practice.service.ts
│   │   # Orchestrates practice session lifecycle
│   │   # Validates questions, calculates scores,
│   │   # stores attempts, updates analytics
│   └── practice.service.spec.ts
├── repositories/
│   └── practice.repository.interface.ts
│       # getQuestionsForTest(), saveAttempt(), getAttemptResults()
├── dto/
│   ├── start-test.dto.ts
│   ├── submit-answer.dto.ts
│   └── test-result.dto.ts
├── entities/
│   ├── exam-attempt.entity.ts
│   └── question-answer.entity.ts
└── practice.module.ts
```

---

## Module: Analytics Module

### NestJS Analytics Module Structure

```
src/modules/analytics/
├── controllers/
│   ├── analytics.controller.ts
│   │   GET  /api/v1/analytics/dashboard     (user dashboard)
│   │   GET  /api/v1/analytics/topics/:subject
│   │   GET  /api/v1/analytics/trends        (historical trends)
│   │   GET  /api/v1/analytics/comparison    (period comparison)
│   └── analytics.controller.spec.ts
├── services/
│   ├── analytics.service.ts
│   │   # Computes aggregates from practice data
│   │   # Queries user_analytics materialized view
│   │   # Caches results in Redis
│   └── analytics.service.spec.ts
├── repositories/
│   └── analytics.repository.interface.ts
└── analytics.module.ts
```

---

## Module: AI Module (Future)

```
src/modules/ai/
├── controllers/
│   ├── ai.controller.ts
│   │   GET  /api/v1/ai/recommendations   (personalized recommendations)
│   │   GET  /api/v1/ai/study-plan        (generate study plan)
│   │   GET  /api/v1/ai/weak-areas        (weak area detection)
│   └── ai.controller.spec.ts
├── services/
│   ├── recommendation.service.ts
│   │   # ML model inference for question recommendations
│   ├── study-plan.service.ts
│   │   # Generate 14-day study plan
│   └── ai.module.ts
├── models/
│   └── (serialized ML model files)
└── ai.module.ts
```

---

## Global NestJS Infrastructure

### Middleware Stack (Ordered)

| Order | Middleware                 | Purpose                                                |
| ----- | -------------------------- | ------------------------------------------------------ |
| 1     | `requestLogger.middleware` | Log every incoming request with method, path, duration |
| 2     | `rateLimiter.middleware`   | Rate limiting per user/IP (100 req/min)                |
| 3     | `helmet.middleware`        | Security headers (CSP, HSTS, X-Frame-Options)          |
| 4     | `cors.middleware`          | CORS for mobile and admin origins                      |

### Global Pipes

| Pipe             | Purpose                                     | Scope                    |
| ---------------- | ------------------------------------------- | ------------------------ |
| `ValidationPipe` | Validates DTOs using class-validator        | Global (all controllers) |
| `TransformPipe`  | Strips non-whitelisted properties from DTOs | Global                   |
| `ParseUUIDPipe`  | Ensures path parameters are valid UUIDs     | Global                   |

### Global Guards

| Guard               | Purpose                                    | Scope                           |
| ------------------- | ------------------------------------------ | ------------------------------- |
| `JwtAuthGuard`      | Validates JWT access tokens                | Global (all routes except auth) |
| `FirebaseAuthGuard` | Validates Firebase ID tokens               | Global (mobile API routes)      |
| `AdminGuard`        | Restricts admin-only routes to admin users | /api/v1/admin/**                |
| `RateLimitGuard`    | Enforces rate limits                       | Global                          |

### Global Interceptors

| Interceptor           | Purpose                                                                | Scope      |
| --------------------- | ---------------------------------------------------------------------- | ---------- |
| `LoggingInterceptor`  | Logs request method, path, status code, duration                       | All routes |
| `ResponseInterceptor` | Wraps all responses in `{ success, data, error? }` envelope            | All routes |
| `ErrorInterceptor`    | Catches HttpException and domain exceptions; maps to HTTP status codes | All routes |

---

## API Response Envelope

All API responses follow a consistent envelope pattern:

```json
{
  "success": true,
  "data": {},
  "meta": {
    "page": 1,
    "pageSize": 20,
    "total": 150,
    "totalPages": 8
  }
}
```

Error response:

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid email format",
    "details": [{ "field": "email", "message": "must be a valid email address" }]
  }
}
```

---

## OpenAPI/Swagger Documentation

NestJS auto-generates OpenAPI 3.1 documentation via `@nestjs/swagger`. Accessible at `/api/docs` in staging and `/api/v1/docs` in production. Each controller method uses decorators:

```typescript
@Controller('api/v1/questions')
@ApiTags('Questions')
export class QuestionsController {
  @Get()
  @ApiOperation({ summary: 'Retrieve paginated questions' })
  @ApiQuery({ name: 'subject', type: String })
  @ApiQuery({ name: 'topic', type: String })
  @ApiQuery({ name: 'difficulty', enum: ['Easy', 'Medium', 'Hard'] })
  @ApiQuery({ name: 'limit', type: Number, default: 20 })
  @ApiQuery({ name: 'page', type: Number, default: 1 })
  @ApiResponse({ status: 200, description: 'Paginated list of published questions' })
  @ApiResponse({ status: 400, description: 'Invalid query parameters' })
  async getQuestions(@Query() filter: QuestionFilterDto) { ... }
}
```

---

## Backend Deployment Configuration

### Dockerfile (Backend)

```dockerfile
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
RUN npx prisma generate
RUN npm run build

FROM node:20-alpine
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package.json ./package.json
ENV NODE_ENV=production
EXPOSE 3000
CMD ["node", "dist/main.js"]
```

### ECS Task Definition (Key Settings)

| Setting               | Value                                          | Rationale                                          |
| --------------------- | ---------------------------------------------- | -------------------------------------------------- |
| Task CPU              | 512                                            | Sufficient for NestJS + Prisma under moderate load |
| Task Memory           | 1024 MB                                        | 2GB for traffic spikes and caching                 |
| Task Count            | 3 (minimum)                                    | High availability across AZs                       |
| Auto Scaling          | CPU > 70% → add task; CPU < 30% → remove       | Maintains performance while controlling cost       |
| Container Port        | 3000                                           | Standard Node.js HTTP port                         |
| Health Check          | `GET /health` every 30s                        | ECS task health monitoring                         |
| Log Driver            | awslogs (CloudWatch)                           | Centralized logging for all tasks                  |
| Environment Variables | DB_URL, REDIS_URL, JWT_SECRET, FIREBASE_CONFIG | Injected via ECS Task Definition                   |
