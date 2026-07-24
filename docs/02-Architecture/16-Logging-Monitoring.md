# 16-Logging & Monitoring

## Overview

CBT Master AI implements comprehensive observability across all layers of the system — mobile client, backend API, admin dashboard, and infrastructure. The observability stack is built on OpenTelemetry standards and uses Prometheus + Grafana for metrics, CloudWatch for centralized logging, and Jaeger for distributed tracing.

---

## Observability Stack

### Component Overview

```mermaid
graph TB
    subgraph "Observability Stack"
        subgraph "Metrics"
            Prometheus["Prometheus<br/>Metrics Collection"]
            Grafana["Grafana<br/>Dashboards & Visualisation"]
            Alertmanager["Alertmanager<br/>Alert Routing"]
            Prome --> Grafana --> Alertmanager
        end

        subgraph "Logging"
            CW["CloudWatch Logs<br/>(Centralised)"]
            Loki["Loki<br/>(Container Logs)"]
            LokiDash["Grafana Loki<br/>Log Dashboard"]
            CW --> Loki --> LokiDash
        end

        subgraph "Tracing"
            OtelSDK["OpenTelemetry SDK<br/>(All Services)"]
            Tempo["Jaeger / Tempo<br/>Trace Storage"]
            OtelSDK --> Tempo
        end

        subgraph "Error Tracking"
            Sentry["Sentry<br/>Production Error Monitoring"]
        end
    end

    subgraph "Instruments"
        Flutter["Flutter App<br/>(otel_dart)"]
        NestJS["NestJS Backend<br/>(OpenTelemetry Node)"]
        NextJS["Next.js Admin<br/>(OpenTelemetry Node)"]
        AWS["AWS Infrastructure<br/>(CloudWatch Metrics)"]
    end

    Flutter --> OtelSDK
    NestJS --> OtelSDK
    NextJS --> OtelSDK
    AWS --> Prometheus
    OtelSDK --> Prometheus
    OtelSDK --> CW
    AWS --> CW
    AWS --> Tempo
```

---

## Logging Architecture

### Log Levels

| Level   | When Used                                  | Example                                                                    |
| ------- | ------------------------------------------ | -------------------------------------------------------------------------- |
| `DEBUG` | Development only; detailed diagnostic info | "Query took 45ms: SELECT * FROM questions WHERE..."                        |
| `INFO`  | Normal operational events                  | "User login successful", "Question pack downloaded"                        |
| `WARN`  | Unexpected but recoverable conditions      | "Cache miss for frequently accessed topic", "Slow query detected (>500ms)" |
| `ERROR` | Recoverable errors                         | "Failed to submit practice test, retrying...", "Redis connection lost"     |
| `FATAL` | Unrecoverable errors; service shutdown     | "Database connection pool exhausted", "Out of memory"                      |

### Log Format (Structured JSON)

All services emit structured JSON logs for machine parsing:

```json
{
  "timestamp": "2026-07-24T13:57:02.123Z",
  "level": "INFO",
  "service": "nestjs-api",
  "serviceVersion": "1.2.3",
  "traceId": "abc123def456",
  "spanId": "span789",
  "requestId": "req-uuid-here",
  "userId": "user-uuid",
  "message": "Question retrieved successfully",
  "context": {
    "controller": "QuestionsController",
    "method": "GET",
    "path": "/api/v1/questions",
    "query": { "subject": "math", "topic": "algebra", "limit": "20" },
    "responseTimeMs": 42,
    "statusCode": 200,
    "dbQueryTimeMs": 35
  }
}
```

### NestJS Logger Configuration

```typescript
// main.ts
import { NestFactory } from '@nestjs/core';
import { WINSTON_MODULE_NEST_PROVIDER } from 'nest-winston';
import * as winston from 'winston';

async function bootstrap() {
  const app = await NestFactory.create(AppModule, {
    logger: [WINSTON_MODULE_NEST_PROVIDER],
  });

  app.useLogger(app.get(WINSTON_MODULE_NEST_PROVIDER));
}

const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json(),
    winston.format.errors({ stack: true }),
  ),
  defaultMeta: { service: process.env.SERVICE_NAME },
  transports: [
    new winston.transports.Console({
      format: winston.format.combine(winston.format.colorize(), winston.format.simple()),
    }),
    new winston.transports.Http({
      host: process.env.LOG_AGGREGATOR_HOST,
      port: parseInt(process.env.LOG_AGGREGATOR_PORT || '443', 10),
      path: '/logs/ingest',
      ssl: true,
    }),
  ],
});
```

### Mobile Logging (Flutter)

```dart
// core/logging/app_logger.dart
class AppLogger {
  static final _logger = Logger(
    name: 'CBTMaster',
    filter: Filter(
      levels: [Level.debug, Level.info, Level.warn, Level.error, Level.fatal],
      colors: true,
    ),
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      showColors: true,
      printTime: true,
    ),
  );

  static void d(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error, stackTrace);
  }

  static void i(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.i(message, error, stackTrace);
  }

  static void w(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  static void e(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
    // Also send to Firebase Crashlytics for fatal errors
    FirebaseCrashlytics.instance.recordError(
      error ?? Exception(message),
      stackTrace,
      reason: message,
      fatal: false,
    );
  }
}
```

### CloudWatch Log Groups

| Log Group                  | Source                               | Retention |
| -------------------------- | ------------------------------------ | --------- |
| `/cbt-master/api/nginx`    | API Gateway (ALB access logs)        | 90 days   |
| `/cbt-master/api/nestjs`   | NestJS ECS container stdout          | 30 days   |
| `/cbt-master/admin/nestjs` | Admin ECS container stdout           | 30 days   |
| `/cbt-master/ai-engine`    | AI Engine ECS container stdout       | 30 days   |
| `/cbt-master/rds`          | RDS PostgreSQL logs                  | 30 days   |
| `/cbt-master/redis`        | ElastiCache slow log                 | 30 days   |
| `/cbt-master/mobile`       | Firebase Crashlytics logs (mirrored) | 90 days   |
| `/cbt-master/cdk`          | CDK deployment logs                  | 30 days   |

---

## Metrics Architecture

### Custom NestJS Metrics Endpoint

```typescript
// common/interceptors/metrics.interceptor.ts
@Injectable()
export class MetricsInterceptor implements NestInterceptor {
  private readonly histogram = new Histogram({
    name: 'api_request_duration_seconds',
    help: 'Duration of API requests in seconds',
    labelNames: ['method', 'path', 'status_code'],
    buckets: [0.01, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10],
  });

  private readonly counter = new Counter({
    name: 'api_request_total',
    help: 'Total number of API requests',
    labelNames: ['method', 'path', 'status_code'],
  });

  intercept(context: ExecutionContext, next: CallHandler): Observable<any> {
    const start = Date.now();
    const req = context.switchToHttp().getRequest();
    const method = req.method;
    const path = req.route?.path || req.url;

    return next.handle().pipe(
      tap({
        next: (_) => {
          const duration = (Date.now() - start) / 1000;
          const statusCode = context.switchToHttp().getResponse().statusCode;
          this.histogram.observe(duration, { method, path, statusCode: String(statusCode) });
          this.counter.inc({ method, path, statusCode: String(statusCode) });
        },
        error: (err) => {
          const duration = (Date.now() - start) / 1000;
          this.histogram.observe(duration, { method, path, statusCode: '500' });
          this.counter.inc({ method, path, statusCode: '500' });
        },
      }),
    );
  }
}
```

### Key Metrics

#### Application Metrics

| Metric                               | Type      |     Alert Threshold     | Purpose                |
| ------------------------------------ | --------- | :---------------------: | ---------------------- |
| `api_request_duration_seconds` (p95) | Histogram |         > 500ms         | API response time      |
| `api_request_duration_seconds` (p99) | Histogram |          > 2s           | API tail latency       |
| `api_request_total` (error rate)     | Counter   |          > 5%           | Error rate             |
| `api_request_total` (rate)           | Counter   | < 10/min (per endpoint) | API usage health       |
| `nestjs_active_connections`          | Gauge     |           N/A           | Concurrent connections |
| `nestjs_uptime`                      | Gauge     |           N/A           | Service availability   |

#### Infrastructure Metrics

| Metric                        | Type  |     Alert Threshold      | Purpose                    |
| ----------------------------- | ----- | :----------------------: | -------------------------- |
| `ecs_task_cpu_utilization`    | Gauge |     > 70% for 3 min      | Compute scaling trigger    |
| `ecs_task_memory_utilization` | Gauge |     > 80% for 3 min      | Memory pressure            |
| `rds_cpu_utilization`         | Gauge |          > 60%           | Database scaling           |
| `rds_freeable_memory`         | Gauge |          < 1 GB          | Database memory pressure   |
| `rds_connection_count`        | Gauge | > 80% of max_connections | Connection pool exhaustion |
| `redis_memory_usage_bytes`    | Gauge |    > 80% of maxmemory    | Cache memory pressure      |
| `redis_hit_rate`              | Gauge |          < 75%           | Cache effectiveness        |
| `cloudfront_4xx_rate`         | Gauge |           > 1%           | Client-side errors         |
| `cloudfront_5xx_rate`         | Gauge |          > 0.5%          | Server-side errors         |

#### Business Metrics

| Metric                         | Type    |     Alert Threshold     | Purpose                      |
| ------------------------------ | ------- | :---------------------: | ---------------------------- |
| `practice_tests_completed`     | Counter | < 10/hour (sudden drop) | Platform engagement          |
| `new_registrations`            | Counter |        < 5/hour         | User growth                  |
| `auth_login_failures`          | Counter |        > 50/hour        | Potential brute-force attack |
| `offline_sync_failures`        | Counter |        > 10/hour        | Sync reliability             |
| `question_pack_downloads`      | Counter |           N/A           | Content popularity           |
| `ai_recommendations_requested` | Counter |           N/A           | AI feature adoption          |

### Grafana Dashboards

| Dashboard           | Panels                                                           | Refresh |
| ------------------- | ---------------------------------------------------------------- | ------- |
| **API Overview**    | Request rate, latency (p50/p95/p99), error rate, top endpoints   | 15s     |
| **Backend Health**  | CPU, memory, active connections, GC pauses                       | 15s     |
| **Database Health** | Query count, slow queries, connections, replication lag          | 30s     |
| **Redis Health**    | Memory usage, hit rate, evictions, command latency               | 30s     |
| **CDN Health**      | Cache hit ratio, bandwidth, 4xx/5xx rates, top edge locations    | 60s     |
| **Business KPIs**   | Active users, practice tests, registrations, revenue             | 60s     |
| **AI Engine**       | Recommendation latency, accuracy, model version, training status | 60s     |

### Alerting Rules (Alertmanager → PagerDuty)

```yaml
# alert_rules.yml
groups:
  - name: critical
    rules:
      - alert: HighErrorRate
        expr: rate(api_request_total{status_code=~"5.."}[5m]) / rate(api_request_total[5m]) > 0.05
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: 'API error rate exceeds 5%'
          description: '5xx error rate is {{ $value | humanizePercentage }} over last 5 minutes'

      - alert: DatabaseDown
        expr: up{job="rds"} == 0
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: 'Database is unreachable'

      - alert: HighLatency
        expr: histogram_quantile(0.95, rate(api_request_duration_seconds_bucket[5m])) > 1
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: 'API p95 latency exceeds 1 second'

  - name: warning
    rules:
      - alert: CPUHigh
        expr: avg(aws_ecs_task_cpu_utilization) > 60
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: 'ECS task CPU usage above 60%'

      - alert: CacheHitRateLow
        expr: redis_keyspace_hits_total / (redis_keyspace_hits_total + redis_keyspace_misses_total) < 0.75
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: 'Redis cache hit rate below 75%'
```

---

## Distributed Tracing

### OpenTelemetry Instrumentation

```typescript
// main.ts (NestJS)
import { NodeTracerProvider } from '@opentelemetry/sdk-trace-node';
import { SimpleSpanProcessor } from '@opentelemetry/sdk-trace-base';
import { JaegerExporter } from '@opentelemetry/exporter-jaeger';
import { registerInstrumentations } from '@opentelemetry/instrumentation';
import { HttpInstrumentation } from '@opentelemetry/instrumentation-http';
import { NestJsInstrumentation } from '@opentelemetry/instrumentation-nestjs-core';

const provider = new NodeTracerProvider({
  resource: new Resource({
    [SemanticResourceAttributes.SERVICE_NAME]: 'nestjs-api',
    [SemanticResourceAttributes.DEPLOYMENT_ENVIRONMENT]: process.env.NODE_ENV || 'production',
  }),
});

provider.addSpanProcessor(new SimpleSpanProcessor(new JaegerExporter({
  endpoint: process.env.JAEGER_ENDPOINT || 'http://jaeger:14268/api/traces',
}));

provider.register();

registerInstrumentations({
  instrumentations: [
    new HttpInstrumentation(),
    new NestJsInstrumentation(),
  ],
});
```

### Trace Context Propagation

```mermaid
sequenceDiagram
    participant Mobile as Flutter App
    participant API as NestJS API
    participant DB as PostgreSQL
    participant Cache as Redis
    participant AI as AI Engine

    Mobile->>API: GET /api/v1/ai/recommendations
    Note over Mobile,API: Trace ID: abc123<br/>Span ID: span-a

    API->>API: Validate JWT
    Note over API: Span ID: span-b

    API->>Cache: GET user:analytics:{userId}
    Note over API,Cache: Span ID: span-c (child of span-b)

    Cache-->>API: Cache miss
    API->>DB: SELECT analytics data
    Note over API,DB: Span ID: span-d (child of span-b)

    DB-->>API: Results
    API->>AI: POST /recommend
    Note over API,AI: Span ID: span-e (child of span-b)

    AI->>DB: Query questions
    Note over AI,DB: Span ID: span-f (child of span-e)

    DB-->>AI: Questions
    AI-->>API: Recommendations
    API-->>Mobile: 200 OK
```

---

## Error Tracking

### Sentry Integration

```typescript
// main.ts (NestJS)
import * as Sentry from '@sentry/nestjs';

Sentry.init({
  dsn: process.env.SENTRY_DSN,
  environment: process.env.NODE_ENV,
  tracesSampleRate: 0.2, // 20% of transactions in production
  profilesSampleRate: 0.1,
  attachStacktrace: true,
  integrations: [new Sentry.Integrations.Http({ tracing: true })],
});
```

### Flutter Sentry Integration

```dart
// core/error_handling/error_handler.dart
SentryFlutter.init(
  (options) {
    options.dsn = 'https://...sentry.io/...';
    options.environment = 'production';
    options.tracesSampleRate = 0.2;
    options.attachStacktrace = true;
    options.beforeSend = (event, hint) {
      // Strip sensitive data from error reports
      event.request?.headers.remove('Authorization');
      return event;
    };
  },
  appRunner: () => runApp(MyApp()),
);
```

---

## Monitoring SLIs, SLOs, and SLAs

### Service Level Indicators (SLIs)

| SLI                | Measurement                          | Target             |
| ------------------ | ------------------------------------ | ------------------ |
| **Availability**   | Successful requests / Total requests | 99.9% (API)        |
| **Latency**        | p95 API response time                | < 300ms            |
| **Throughput**     | Requests per second                  | Scales with demand |
| **Error Rate**     | 5xx responses / Total responses      | < 0.1%             |
| **Cache Hit Rate** | Redis hits / Total cache operations  | > 80%              |

### Service Level Objectives (SLOs)

| SLO                    | SLI                                            |     Target      | Burn Rate             |
| ---------------------- | ---------------------------------------------- | :-------------: | --------------------- |
| **API Availability**   | Uptime over 30 days                            |      99.9%      | 43 min/month downtime |
| **API Latency (p95)**  | Request duration < 300ms                       | 99% of requests | —                     |
| **Login Success Rate** | Successful logins / Total login attempts       |      99.5%      | —                     |
| **Sync Reliability**   | Successfully synced operations / Total pending |       95%       | —                     |

### Service Level Agreements (SLAs)

| SLA                        | Commitment                    | Remedy                       |
| -------------------------- | ----------------------------- | ---------------------------- |
| **API Uptime**             | 99.9% monthly                 | Service credit if unmet      |
| **P1 Incident Response**   | Acknowledge within 15 minutes | PagerDuty on-call escalation |
| **P1 Incident Mitigation** | Deploy fix within 1 hour      | Rollback or hotfix           |
| **P2 Incident Response**   | Acknowledge within 2 hours    | Next business day fix        |
| **P3 Incident Response**   | Acknowledge within 4 hours    | Next sprint                  |

### Incident Severity Definitions

| Severity | Definition                                | Response                         | Escalation                              |
| -------- | ----------------------------------------- | -------------------------------- | --------------------------------------- |
| **P1**   | Complete service outage or data loss      | Immediate response; page on-call | Engineering Manager + CTO within 15 min |
| **P2**   | Major feature degraded; workaround exists | Respond within 30 min            | Engineering Lead                        |
| **P3**   | Minor feature degraded; no workaround     | Respond within 2 hours           | Team Lead                               |
| **P4**   | Cosmetic issue or minor non-blocking bug  | Respond within 4 hours           | Team member                             |

---

## Cross-Reference

| Document                 | Reference                                      |
| ------------------------ | ---------------------------------------------- |
| ADR-015                  | OpenTelemetry for Observability                |
| ADR-017                  | CDN with CloudFront                            |
| 07-Mobile Architecture   | Flutter crash reporting (Firebase Crashlytics) |
| 17-Disaster-Recovery     | Backup and recovery monitoring                 |
| 14-Security-Architecture | Security event monitoring                      |
