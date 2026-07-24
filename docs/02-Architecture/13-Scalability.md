# 13-Scalability

## Overview

This document defines the scalability strategy for CBT Master AI, covering horizontal scaling of the backend, database scaling patterns, CDN optimization, and capacity planning for growth from MVP (10K MAU) through enterprise (1M+ MAU).

---

## Scaling Architecture Overview

```mermaid
graph TB
    subgraph "Growth Phases"
        MVP["Phase 1: MVP<br/>10K MAU<br/>3 ECS tasks"] --> GROWTH["Phase 2: Growth<br/>100K MAU<br/>6 ECS tasks + Read Replicas"]
        GROWTH --> ENTERPRISE["Phase 3: Enterprise<br/>1M+ MAU<br/>12+ ECS tasks + Aurora<br/>+ ElastiCache Cluster"]
    end

    subgraph "Horizontal Scaling"
        ALB["Application Load Balancer"]
        ECS1["ECS Task 1<br/>NestJS API"]
        ECS2["ECS Task 2<br/>NestJS API"]
        ECS3["ECS Task N<br/>NestJS API"]
        ALB --> ECS1
        ALB --> ECS2
        ALB --> ECS3
    end

    subgraph "Database Scaling"
        DB_PRIMARY["RDS PostgreSQL<br/>Primary (Write)"]
        DB_REPLICA1["RDS PostgreSQL<br/>Read Replica 1"]
        DB_REPLICA2["RDS PostgreSQL<br/>Read Replica 2"]
        DB_PRIMARY --> DB_REPLICA1
        DB_PRIMARY --> DB_REPLICA2
    end

    subgraph "Cache Scaling"
        REDIS1["ElastiCache Redis<br/>Primary Node"]
        REDIS2["ElastiCache Redis<br/>Read Replica"]
        REDIS1 --> REDIS2
    end
```

---

## Phase 1: MVP Scaling (0–10K MAU)

### Compute

| Component          | Configuration                                | Scaling Strategy                                |
| ------------------ | -------------------------------------------- | ----------------------------------------------- |
| **NestJS Backend** | 3 ECS Fargate tasks (t3.small: 2 vCPU, 4 GB) | Task count fixed; CPU-based auto-scaling at 70% |
| **Next.js Admin**  | 2 ECS Fargate tasks (t3.small)               | Task count fixed; scale with backend            |
| **Network**        | ALB with health checks                       | Distributes traffic across tasks                |
| **Database**       | RDS PostgreSQL db.r5.large (2 vCPU, 16 GB)   | Single instance; Multi-AZ for HA                |
| **Cache**          | ElastiCache Redis cache.t3.medium (1主节点)  | Single shard; sufficient for MVP                |

### Scaling Triggers (Phase 1)

| Metric                      |    Scale-Up Threshold    |  Scale-Down Threshold  | Cooldown    |
| --------------------------- | :----------------------: | :--------------------: | ----------- |
| ECS Task CPU Utilization    |   > 70% for 3 minutes    |  < 30% for 10 minutes  | 300 seconds |
| ECS Task Memory Utilization |   > 80% for 3 minutes    |  < 40% for 10 minutes  | 300 seconds |
| ALB Request Count           | > 1,000 req/min per task | < 200 req/min per task | —           |
| Database CPU                |          > 60%           |         < 20%          | —           |

### Connection Pooling (Phase 1)

```
NestJS App (per task) → PgBouncer (transaction mode) → RDS PostgreSQL

PgBouncer Configuration:
  - Pool size: 20 connections per task
  - Total pools: 3 tasks × 20 = 60 max connections
  - Default PostgreSQL max_connections: 100 (sufficient for MVP)
  - Reserve 10 connections for admin/maintenance
```

---

## Phase 2: Growth Scaling (10K–500K MAU)

### Compute

| Component          | Configuration                                                  | Scaling Strategy                                       |
| ------------------ | -------------------------------------------------------------- | ------------------------------------------------------ |
| **NestJS Backend** | 6 ECS Fargate tasks (t3.medium: 2 vCPU, 4 GB)                  | Horizontal auto-scaling with target tracking (CPU 60%) |
| **Next.js Admin**  | 2 ECS Fargate tasks (t3.medium)                                | Fixed; admin traffic is low                            |
| **Network**        | ALB with cross-zone load balancing                             | Even distribution across AZs                           |
| **Database**       | RDS PostgreSQL db.r5.xlarge + 2 read replicas                  | Read/write splitting; replicas for analytics queries   |
| **Cache**          | ElastiCache Redis cluster.t3.medium (3 shards, 1 replica each) | Cluster mode enabled; sharded by key prefix            |

### Read/Write Splitting

```typescript
// NestJS Database Module
@Module({
  providers: [
    {
      provide: 'PRISMA_PRIMARY',
      useValue: prismaPrimary, // Write operations
    },
    {
      provide: 'PRISMA_REPLICA',
      useValue: prismaReplica, // Read operations
    },
  ],
})
export class DatabaseModule {}

// Usage in Repositories
@Injectable()
export class QuestionsRepository {
  constructor(
    @Inject('PRISMA_PRIMARY') private readonly writeDb: PrismaClient,
    @Inject('PRISMA_REPLICA') private readonly readDb: PrismaClient,
  ) {}

  async createQuestion(dto: CreateQuestionDto) {
    return this.writeDb.question.create({ data: dto });
  }

  async findMany(filter: QuestionFilterDto) {
    return this.readDb.question.findMany({ where: filter });
  }
}
```

### Database Scaling Strategy (Phase 2)

```
Write Operations → Primary Instance (db.r5.xlarge)
                        │
Read Operations  → ┌────┤
                  │     ├── Replica 1 (us-west-2a)
                  │     ├── Replica 2 (us-west-2b)
                  │
Analytics  →      └───── Read Replica 2 (dedicated for analytics queries)
                         │
                    Materialized Views (REFRESH every 5 min)
```

---

## Phase 3: Enterprise Scaling (500K–5M MAU)

### Compute

| Component          | Configuration                                      | Scaling Strategy                       |
| ------------------ | -------------------------------------------------- | -------------------------------------- |
| **NestJS Backend** | 12+ ECS Fargate tasks (t3.large)                   | Target tracking + predictive scaling   |
| **Next.js Admin**  | 4 ECS Fargate tasks (t3.large)                     | Auto-scaling with request count target |
| **AI Engine**      | 4 ECS Fargate tasks (compute-optimized: c6g.large) | Scales independently from API tier     |
| **Async Workers**  | ECS Fargate tasks for background jobs              | Scaled via SQS queue depth             |

### Database Scaling (Phase 3)

For Phase 3, PostgreSQL RDS may hit capacity limits. The migration path is:

| Component            | Phase 2                     | Phase 3                                                    | Migration Trigger                               |
| -------------------- | --------------------------- | ---------------------------------------------------------- | ----------------------------------------------- |
| **Primary Instance** | RDS PostgreSQL db.r5.xlarge | Amazon Aurora PostgreSQL (db.r6g.2xlarge)                  | When primary CPU > 70% sustained for 7 days     |
| **Read Replicas**    | 2 RDS replicas              | 4 Aurora Replicas (1 writer + 4 readers)                   | When read replica lag > 5 seconds               |
| **Connection Pool**  | PgBouncer                   | Amazon RDS Proxy                                           | When connection exhaustion occurs               |
| **Sharding**         | Not needed                  | Citus (PostgreSQL extension) or application-level sharding | When single instance cannot handle write volume |

#### Aurora Migration Path

```
Phase 2 (RDS) → Phase 3 (Aurora) Migration:

1. Create Aurora PostgreSQL cluster in same VPC
2. Set up read replicas (4 Aurora Replicas)
3. Configure RDS Proxy for connection pooling
4. Use AWS DMS (Database Migration Service) for zero-downtime migration
5. Switch read traffic to Aurora replicas (canary → full)
6. Switch write traffic to Aurora writer endpoint
7. Decommission RDS instance
8. Update Prisma datasource URL
```

### Caching at Scale

| Cache Layer     | Phase 2                        | Phase 3                                                           |
| --------------- | ------------------------------ | ----------------------------------------------------------------- |
| **CDN**         | CloudFront single distribution | CloudFront with multiple origin groups (failover + latency-based) |
| **Redis**       | Cluster mode (3 shards)        | Elasticsearch/Redis Cluster (6+ nodes, cross-AZ)                  |
| **Client**      | SQLCipher local cache          | Same; client caching is always local                              |
| **API Gateway** | ALB only                       | AWS API Gateway + ALB (API Gateway for WebSocket, ALB for REST)   |

### CDN Multi-Region Strategy

```mermaid
graph TB
    Users["👥 Users (Nigeria, West Africa, Global)"]

    subgraph "CDN Edge Locations"
        AF["Africa Edge<br/>(Lagos, Johannesburg, Nairobi)"]
        EU["Europe Edge<br/>(London, Frankfurt)"]
        US["US Edge<br/>(Virginia, Ohio, Oregon)"]
        AP["Asia Edge<br/>(Mumbai, Singapore, Tokyo)"]
    end

    subgraph "Origin"
        S3["S3 Bucket<br/>(Nigeria Region: af-south-1)"]
        ECS["ECS API<br/>(Nigeria Region: af-south-1)"]
    end

    Users --> AF
    Users --> EU
    Users --> US
    Users --> AP

    AF -->|Cache miss + latency check| AF_LB["Regional Load Balancer"]
    AF_LB --> ECS
    EU -->|Cache miss| S3
    US -->|Cache miss| S3
    AP -->|Cache miss| S3

    S3 -->|Cross-region replication| EU_S3["S3 Replica (EU)"]
    S3 -->|Cross-region replication| US_S3["S3 Replica (US)"]
    S3 -->|Cross-region replication| AP_S3["S3 Replica (Asia)"]
```

---

## Async Processing for Scalability

Heavy operations are offloaded to background workers to avoid blocking API request/response cycles:

```mermaid
graph LR
    API["NestJS API"] -->|"Publish event to SQS"| SQS["SQS Queue"]
    SQS -->|"Poll"| Worker1["Worker Task 1"]
    SQS -->|"Poll"| Worker2["Worker Task 2"]
    SQS -->|"Poll"| Worker3["Worker Task 3"]

    Worker1 -->|"Process"| DB[(PostgreSQL)]
    Worker2 -->|"Process"| DB
    Worker3 -->|"Process"| DB

    Worker1 -->|"Send notification"| SNS["SNS Topic"]
    Worker2 -->|"Send notification"| SNS
    SNS -->|"Push"| FCM_Flag["FCM (Push)"]
    SNS -->|"Email"| SES["SES (Email)"]
```

### Background Worker Tasks

| Task                          | Queue                 | Worker Count | Processing Time               | Notes                                                      |
| ----------------------------- | --------------------- | ------------ | ----------------------------- | ---------------------------------------------------------- |
| **Bulk question upload**      | `question-processing` | 2            | 1–10 min (CSV size dependent) | Validates, transforms, inserts questions in batches        |
| **Analytics aggregation**     | `analytics`           | 1            | Nightly                       | Materialized view refresh + dashboard data pre-computation |
| **AI model retraining**       | `ai-training`         | 1            | 2–4 hours                     | Weekly batch training job                                  |
| **Question pack compression** | `content-processing`  | 2            | 1–5 min                       | Compress question packs for CDN download                   |
| **Email notifications**       | `notifications`       | 2            | < 5 seconds per email         | SES integration for transactional emails                   |
| **Sync queue processing**     | `sync-processing`     | 3            | Per-operation                 | Processes offline sync upload batches                      |

### SQS Queue Configuration

```yaml
# CloudFormation / CDK configuration
QuestionProcessingQueue:
  Type: AWS::SQS::Queue
  Properties:
    QueueName: question-processing-queue
    VisibilityTimeout: 900 # 15 minutes (for large CSV processing)
    MessageRetentionPeriod: 86400 # 24 hours
    MaxReceiveCount: 3 # Retry 3 times before DLQ
    RedrivePolicy:
      deadLetterTargetArn: !GetAtt QuestionProcessingDLQ.Arn
      maxReceiveCount: 3

AnalyticsQueue:
  Type: AWS::SQS::Queue
  Properties:
    QueueName: analytics-queue
    VisibilityTimeout: 300
    MessageRetentionPeriod: 3600
    MaxReceiveCount: 1 # Analytics jobs should not fail silently
```

---

## Auto-Scaling Configuration (ECS)

### Target Tracking Scaling Policy

```typescript
// NestJS infrastructure configuration (Infra as Code)

const apiService = new ecs.FargateService(this, 'ApiService', {
  taskCount: 3, // Minimum tasks
  capacityProviderStrategies: [
    {
      capacityProvider: 'FARGATE_SPOT',
      weight: 100, // Prefer Spot for cost savings (70% cheaper)
    },
  ],
});

// Auto-scaling based on CPU utilization
apiService.autoScaleTaskCount({
  minCapacity: 3,
  maxCapacity: 20,
});

apiService.scaleOnCpuUtilization('CpuScaling', {
  targetUtilizationPercent: 60,
  scaleInCooldown: cdk.Duration.minutes(10),
  scaleOutCooldown: cdk.Duration.minutes(2),
});

// Auto-scaling based on request count (ALB)
apiService.scaleOnRequestCount('RequestScaling', {
  targetRequestsPerTask: 1000, // requests per minute per task
  scaleInCooldown: cdk.Duration.minutes(10),
  scaleOutCooldown: cdk.Duration.minutes(2),
});
```

### Spot vs On-Demand Strategy

| Instance Type         | Percentage | Rationale                                                                      |
| --------------------- | :--------: | ------------------------------------------------------------------------------ |
| **Fargate Spot**      |    70%     | Cost savings (up to 70% discount); tasks are stateless and can be interrupted  |
| **Fargate On-Demand** |    30%     | Ensures minimum capacity; protects against Spot interruptions during scale-out |

Spot interruptions are handled by ECS automatically — interrupted tasks are replaced within seconds by the scheduler.

---

## Capacity Planning

### Projected Resource Growth

| Metric                   |    MVP (10K MAU)    |   Growth (100K MAU)   |        Enterprise (1M MAU)         |
| ------------------------ | :-----------------: | :-------------------: | :--------------------------------: |
| **ECS Tasks**            |          3          |          12           |                50+                 |
| **DB Instance**          |     db.r5.large     | db.r5.xlarge + Aurora | Aurora db.r6g.4xlarge + 4 replicas |
| **Redis Nodes**          | 1 (cache.t3.medium) | 3 (cluster.t3.medium) |       6 (cluster.r6g.xlarge)       |
| **CloudFront Bandwidth** |     50 GB/month     |     500 GB/month      |             5 TB/month             |
| **S3 Storage**           |        10 GB        |        100 GB         |                1 TB                |
| **Monthly Cost (AWS)**   |        ~$200        |        ~$1,500        |              ~$8,000               |

### Capacity Alerts

| Metric                 | Warning               | Critical              | Action                                         |
| ---------------------- | --------------------- | --------------------- | ---------------------------------------------- |
| CPU Utilization        | > 65% sustained 5 min | > 85% sustained 5 min | Scale up; investigate inefficient queries      |
| Memory Utilization     | > 75%                 | > 90%                 | Scale up; check for memory leaks               |
| Database Connections   | > 70% of max          | > 90% of max          | Add read replicas; optimize connection pooling |
| Disk Usage (RDS)       | > 70%                 | > 85%                 | Increase storage; archive old data             |
| Queue Depth (SQS)      | > 1,000 messages      | > 10,000 messages     | Add workers; check processing latency          |
| Cache Hit Rate (Redis) | < 80%                 | < 60%                 | Increase cache size; review eviction policy    |
| CDN Cache Hit Rate     | < 85%                 | < 70%                 | Review cache-control headers; increase TTLs    |

---

## Database Scaling Decision Tree

```
Is single RDS instance sufficient?
│
├── Write throughput < 500 TPS → YES (scale up instance size instead)
│
├── Read throughput > 1,000 QPS → ADD READ REPLICAS
│   │
│   └── Are replicas sufficient?
│       ├── YES → Continue with replicas
│       └── NO → Migrate to Aurora with more replicas
│
├── Storage > 500 GB → UPGRADE instance storage or migrate to Aurora
│                       (Aurora auto-scales storage up to 128 TB)
│
└── Connection exhaustion → ADD RDS Proxy (connection pooling)
    │
    └── Still exhausted → CONSIDER application-level sharding (by tenant/region)
```

---

## Cross-Reference

| Document                 | Reference                                |
| ------------------------ | ---------------------------------------- |
| ADR-009                  | AWS ECS Fargate deployment               |
| ADR-013                  | Auth Provider Abstraction Layer          |
| ADR-014                  | GitHub Actions CI/CD                     |
| ADR-017                  | CDN with CloudFront                      |
| ADR-018                  | Auth Provider Migration Path             |
| 14-Security-Architecture | Security considerations for scaling      |
| 16-Logging-Monitoring    | Monitoring metrics for scaling decisions |
