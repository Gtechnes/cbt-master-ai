# 15-Deployment Architecture

## Overview

CBT Master AI uses AWS as its cloud provider with infrastructure as code (IaC) for reproducible deployments. The deployment strategy follows a blue-green approach for zero-downtime releases, with environment parity across stages and automated CI/CD pipelines via GitHub Actions.

---

## Infrastructure as Code (IaC)

### Tool Selection

| Tool                        | Purpose                   | Rationale                                                       |
| --------------------------- | ------------------------- | --------------------------------------------------------------- |
| **AWS CDK (TypeScript)**    | Infrastructure definition | Type-safe; uses familiar TypeScript; generates CloudFormation   |
| **Docker**                  | Container packaging       | Standard container format; consistent build across environments |
| **github-actions**          | CI/CD orchestration       | Native GitHub integration; free for private repos               |
| **Terraform (alternative)** | IaC for non-AWS resources | Only if multi-cloud or non-AWS resources needed                 |

### CDK Stack Structure

```
infra/
├── bin/
│   └── cbt-master-ai.ts          # CDK app entry point
├── lib/
│   ├── stack.ts                   # Base stack with shared resources
│   ├── api-stack.ts               # NestJS backend (ECS, RDS, Redis)
│   ├── admin-stack.ts             # Next.js admin (S3, CloudFront, ECS)
│   ├── ai-stack.ts                # AI Engine service
│   ├── database-stack.ts          # RDS Aurora + Redis ElastiCache
│   ├── networking-stack.ts        # VPC, subnets, security groups
│   ├── cdn-stack.ts               # CloudFront distributions
│   ├── secrets-stack.ts           # Secrets Manager + SSM parameters
│   └── monitoring-stack.ts        # CloudWatch alarms + dashboards
├── cdk.json                       # CDK configuration
├── package.json                   # CDK dependencies
└── tsconfig.json
```

### CDK Stack Dependencies

```
networking-stack (VPC, subnets, security groups)
    │
    ├── database-stack (RDS, ElastiCache) ───┐
    │                                        │
    ├── api-stack (ECS + NestJS) ─────────────┤
    │                                        │
    ├── admin-stack (ECS + Next.js) ──────────┤
    │                                        │
    ├── ai-stack (ECS + FastAPI) ─────────────┤
    │                                        │
    ├── cdn-stack (CloudFront + S3) ──────────┤
    │                                        │
    └── monitoring-stack (CloudWatch + alarms) │
                                               │
secrets-stack (shared across all stacks) ◄────┘
```

---

## Environment Strategy

### Environment Matrix

| Environment                | Purpose                                   | AWS Region                                                             | Infrastructure                         |
| -------------------------- | ----------------------------------------- | ---------------------------------------------------------------------- | -------------------------------------- |
| **Development**            | Local development; unit/integration tests | Local (Docker Compose) or `us-east-1`                                  | Minimal: 1 ECS task, dev DB, dev Redis |
| **Staging**                | Pre-production testing; QA; UAT           | Primary region selected for Nigerian latency and provider availability | Scaled-down production config          |
| **Production**             | Live serving users                        | Primary region + multi-zone deployment                                 | Full production config                 |
| **DR (Disaster Recovery)** | Standby region for failover               | Independent secondary region                                           | Warm standby (scaled-down)             |

### Environment Parity

All environments share the same infrastructure topology (VPC layout, security groups, ECS task definitions). Differences are limited to:

| Parameter       | Dev                  | Staging                        | Production                             |
| --------------- | -------------------- | ------------------------------ | -------------------------------------- |
| **ECS tasks**   | 1                    | 3                              | 3+ (auto-scaling)                      |
| **Database**    | db.t3.micro          | db.r5.large                    | db.r5.xlarge + Aurora                  |
| **Redis**       | cache.t3.micro (dev) | cache.t3.small                 | cluster.t3.medium (sharded)            |
| **CloudFront**  | No CDN (direct ALB)  | CloudFront                     | CloudFront + WAF                       |
| **Backup**      | No automated backup  | Daily backup (7-day retention) | Daily backup (30-day retention) + PITR |
| **Monitoring**  | Basic CloudWatch     | Advanced + alerts              | Full observability stack               |
| **CDK context** | `env: dev`           | `env: staging`                 | `env: production`                      |

### CDK Environment Context

```typescript
// bin/cbt-master-ai.ts
const app = new cdk.App();

const env = app.node.tryGetContext('env') || 'dev';

const envConfig = {
  dev: {
    region: process.env.DEV_REGION,
    account: process.env.CDK_DEFAULT_ACCOUNT,
  },
  staging: {
    region: process.env.PRIMARY_REGION,
    account: process.env.CDK_DEFAULT_ACCOUNT,
  },
  production: {
    region: process.env.PRIMARY_REGION,
    account: process.env.CDK_DEFAULT_ACCOUNT,
  },
}[env];

new ApiStack(app, 'ApiStack', { env: envConfig });
new AdminStack(app, 'AdminStack', { env: envConfig });
new DatabaseStack(app, 'DatabaseStack', { env: envConfig });
```

---

## CI/CD Pipeline

### Pipeline Overview

```mermaid
graph TB
    subgraph "GitHub Flow"
        Dev["Feature Branch<br/>(git checkout -b feature/...)"].
        Dev -->|"Push / PR"| CI["CI Pipeline"]
    end

    subgraph "CI Pipeline"
        CI --> Lint["Lint & Format<br/>(eslint, prettier)"]
        Lint --> Test["Run Tests<br/>(unit, widget, integration)"]
        Test --> Build["Build Artifacts<br/>(Docker images)"].
        Build --> Upload["Upload to ECR<br/>(container registry)"].
        Upload --> Staging["Deploy to Staging<br/>(ECS + RDS staging)"]
    end

    subgraph "QA/Approval"
        Staging --> QA["QA Testing<br/>(manual + automated)"].
        QA -->|"Approved"| Promote["Promote to Production"]
    end

    subgraph "Production Deployment"
        Promote --> BlueGreen["Blue-Green Deployment"]
        BlueGreen -->|"Health check passes"| Traffic["Shift traffic to new version"]
        Traffic --> Monitor["Post-deploy monitoring<br/>(15 min observation)"]
        Monitor -->|"No issues" | Complete["Deployment complete"]
        Monitor -->|"Issues detected" | Rollback["Rollback to previous version"]
        Rollback --> Complete
    end
```

### GitHub Actions Workflow

```yaml
# .github/workflows/deploy.yml
name: Deploy to Staging

on:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        service: [mobile, backend, admin]
    steps:
      - uses: actions/checkout@v4
      - name: Run Tests
        run: |
          case ${{ matrix.service }} in
            mobile) flutter test --coverage ;;
            backend) npm run test:unit && npm run test:integration ;;
            admin) npm run test ;;
          esac

  build:
    needs: test
    runs-on: ubuntu-latest
    strategy:
      matrix:
        service: [backend, admin, ai-engine]
    steps:
      - uses: actions/checkout@v4
      - name: Build Docker Image
        run: |
          docker build -t cbt-master-ai/${{ matrix.service }}:${{ github.sha }} ./docker/${{ matrix.service }}
      - name: Push to ECR
        run: |
          aws ecr get-login-password | docker login --username AWS --password-stdin ${{ secrets.ECR_REGISTRY }}
          docker push ${{ secrets.ECR_REGISTRY }}/cbt-master-ai/${{ matrix.service }}:${{ github.sha }}

  deploy-staging:
    needs: build
    environment: staging
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Deploy via CDK
        run: |
          npx cdk deploy --context env=staging --require-approval never

  deploy-production:
    needs: [build, deploy-staging]
    environment: production
    runs-on: ubuntu-latest
    steps:
      - name: Manual Approval
        # GitHub Environments require manual approval for production
      - name: Blue-Green Deploy
        run: |
          npx cdk deploy --context env=production --require-approval never
```

---

## Blue-Green Deployment Strategy

### How Blue-Green Works with ECS

```mermaid
graph TB
    subgraph "Current State (Blue)"
        BlueTask1["ECS Task<br/>v1.2.3 (Blue)"]
        BlueTask2["ECS Task<br/>v1.2.3 (Blue)"]
        BlueTask3["ECS Task<br/>v1.2.3 (Blue)"]
    end

    subgraph "New Version (Green)"
        GreenTask1["ECS Task<br/>v1.3.0 (Green)"]
        GreenTask2["ECS Task<br/>v1.3.0 (Green)"]
        GreenTask3["ECS Task<br/>v1.3.0 (Green)"]
    end

    subgraph "Traffic Routing (ALB)"
        ALB["Application Load Balancer"]
        BlueTG["Blue Target Group<br/>(100% traffic)"]
        GreenTG["Green Target Group<br/>(0% traffic)"]
        ALB --> BlueTG
        ALB --> GreenTG
    end

    subgraph "Transition: Shift 10% → 50% → 100%"
        step1["Step 1: Canary<br/>Green gets 10%"]
        step2["Step 2: 50% Traffic<br/>Green gets 50%"]
        step3["Step 3: Full Cutover<br/>Green gets 100%"]

        step1 --> step2 --> step3
        step3 -->|"Blue deregistered"| BlueDecom["Blue tasks<br/>stopped/deregistered"]
    end
```

### Deployment Steps

1. **Deploy green tasks** — New ECS tasks are started with the new Docker image, but receive 0% of ALB traffic.
2. **Health check validation** — New tasks must pass ALB health checks before traffic is shifted.
3. **Canary deployment** — 10% of traffic is routed to green for 5 minutes.
4. **Monitoring** — Check error rates, latency, and business metrics during canary.
5. **Progressive cutover** — If canary is healthy, increase traffic to 50%, then 100%.
6. **Rollback** — If error rate increases > 1% or latency degrades > 20%, immediately shift traffic back to blue.
7. **Blue decommission** — After successful cutover, blue ECS tasks are stopped and deregistered.

### Rolling Update Strategy (Alternative)

For smaller deployments where blue-green is too resource-intensive:

```yaml
# ECS Service Deployment Configuration
DeploymentConfiguration:
  DeploymentContoller:
    Type: ECS
  MaximumPercent: 200 # Allow 2x desired tasks during deployment
  MinimumHealthyPercent: 50 # At least 50% of tasks must remain healthy
```

---

## Docker Configuration

### Backend Dockerfile

```dockerfile
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
COPY prisma ./prisma/
RUN npm ci
RUN npx prisma generate
COPY . .
RUN npm run build

FROM node:20-alpine
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package.json ./package.json
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/.env.production ./.env
ENV NODE_ENV=production
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1
CMD ["node", "dist/main.js"]
```

### Admin Dashboard Dockerfile

```dockerfile
FROM node:20-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production

FROM node:20-alpine AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN npm run build

FROM node:20-alpine
WORKDIR /app
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=deps /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./package.json
ENV NODE_ENV=production
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1
CMD ["npx", "next", "start"]
```

---

## Infrastructure Security in Deployment

### Network Isolation

| Network Component   | Configuration                         | Purpose                                      |
| ------------------- | ------------------------------------- | -------------------------------------------- |
| **VPC**             | CIDR 10.0.0.0/16                      | Isolated network for all resources           |
| **Public Subnets**  | 10.0.1.0/24, 10.0.2.0/24 (AZ-a, AZ-b) | ALB, NAT Gateway, Bastion Host               |
| **Private Subnets** | 10.0.3.0/24, 10.0.4.0/24 (AZ-a, AZ-b) | ECS tasks, RDS, ElastiCache, Secrets Manager |
| **Security Groups** | Least privilege ingress/egress        | Control traffic between services             |
| **NACLs**           | Default allow, with explicit denies   | Defense in depth for subnet-level control    |

### Security Groups

| Resource                | Inbound                                      | Outbound                              |
| ----------------------- | -------------------------------------------- | ------------------------------------- |
| **ALB**                 | HTTPS 443 from 0.0.0.0/0                     | HTTP 80 → ECS tasks (private subnets) |
| **ECS Tasks (Backend)** | HTTP 3000 from ALB security group only       | All outbound (to RDS, Redis, S3)      |
| **RDS**                 | PostgreSQL 5432 from ECS security group only | All outbound                          |
| **ElastiCache**         | Redis 6379 from ECS security group only      | All outbound                          |
| **S3**                  | S3 VPC endpoint (no internet gateway needed) | All outbound                          |

### IAM Least Privilege

| ECS Task                | IAM Permissions                                                                                                     |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Backend**             | Read S3 (question packs), Read/Write CloudWatch logs, Read Secrets Manager (DB creds, JWT secret), Read ElastiCache |
| **Admin**               | Read S3 (static assets), Read CloudWatch logs, Read Secrets Manager                                                 |
| **AI Engine**           | Read S3 (model artifacts), Read/Write CloudWatch logs, Read Secrets Manager, Read ElastiCache                       |
| **CDK Deployment Role** | Full EC2, ECS, RDS, ElastiCache, S3, IAM, CloudFront (scoped to CBT Master AI resources)                            |

---

## Deployment Runbook

### Pre-Deployment Checklist

- [ ] All tests pass in CI pipeline
- [ ] Docker images built and pushed to ECR with correct tags
- [ ] Database migrations reviewed and tested on staging
- [ ] Secrets are up to date in AWS Secrets Manager
- [ ] DNS records confirmed for target environment
- [ ] SSL/TLS certificates valid and not expiring
- [ ] Rollback plan documented and tested
- [ ] Monitoring dashboards are active and alerting configured
- [ ] Change window communicated to stakeholders
- [ ] Backup of production database completed (if applicable)

### Post-Deployment Verification

1. **Health Check** — `GET /health` returns `200 OK` on all ECS tasks
2. **Smoke Test** — `POST /api/v1/auth/register` creates a valid user
3. **API Validation** — `GET /api/v1/questions?subject=math` returns expected data
4. **Monitoring** — Verify CloudWatch dashboards show expected traffic and no error spikes
5. **Log Review** — Check CloudWatch Logs for `ERROR` level entries in last 15 minutes
6. **Performance** — Verify P95 latency is within acceptable thresholds (< 200ms API response)
7. **CDN** — Verify CloudFront cache hit ratio is increasing

---

## Cross-Reference

| Document                 | Reference                                    |
| ------------------------ | -------------------------------------------- |
| ADR-009                  | AWS ECS Fargate deployment                   |
| ADR-014                  | GitHub Actions CI/CD                         |
| ADR-017                  | CDN with CloudFront                          |
| ADR-015                  | OpenTelemetry (monitoring during deployment) |
| 16-Logging-Monitoring    | Post-deployment monitoring                   |
| 17-Disaster-Recovery     | DR deployment procedures                     |
| 14-Security-Architecture | Infrastructure security in deployment        |
