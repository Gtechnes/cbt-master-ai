# 04-System-Diagram

## 4.1 C4 Context Diagram

```mermaid
graph TB
    U["👥 Users"]
    U1["Students<br/>(Mobile App)"]
    U2["Tutors<br/>(Mobile + Web)"]
    U3["Admins<br/>(Web Dashboard)"]

    A["CBT Master AI"]
    M["Flutter Mobile App<br/>(Android + iOS)"]
    B["NestJS Backend<br/>(API Services)"]
    AD["Next.js Admin<br/>(Dashboard)"]
    AI_SVC["AI Recommendation<br/>Engine"]

    I["Infrastructure"]
    DB[("PostgreSQL<br/>RDS")]
    CACHE[("Redis<br/>ElastiCache")]
    S3[("S3<br/>File Storage")]
    CLOUDFRONT["CloudFront CDN"]
    FIREBASE["Firebase Auth<br/>+ FCM"]
    MONITOR["Observability<br/>(Prometheus + Grafana)"]

    U1 -->|"HTTPS"| M
    U2 -->|"HTTPS"| M
    U3 -->|"HTTPS"| CLOUDFRONT
    CLOUDFRONT --> AD
    M -->|"REST API"| B
    M -->|"JWT + Firebase"| FIREBASE
    M -->|"HTTPS"| CLOUDFRONT
    AD -->|"REST API"| B
    B --> DB
    B --> CACHE
    B --> S3
    B --> AI_SVC
    AI_SVC --> DB
    CLOUDFRONT --> S3
    CLOUDFRONT --> B
    MONITOR -.-> B
    MONITOR -.-> DB
    MONITOR -.-> CACHE
```

**C4 Level: Context** — Shows the system boundary and its relationships with external actors and infrastructure.

---

## 4.2 C4 Container Diagram

```mermaid
graph TB
    subgraph "CBT Master AI - Containers"
        M["📱 Flutter Mobile<br/>Android + iOS<br/>Dart"]
        B["🖥️ NestJS Backend<br/>Node.js Container<br/>API Gateway + Services"]
        AD["🌐 Next.js Admin<br/>React Dashboard<br/>Node.js SSR"]
    end

    subgraph "External Services"
        FB_Auth["🔐 Firebase Auth<br/>Google Sign-In<br/>Email/Password"]
        FCM["📲 Firebase Cloud Messaging<br/>Push Notifications"]
        AWS[RDS / ElastiCache / S3<br/>AWS Managed Services]
    end

    M -->|"HTTPS + JWT"| B
    AD -->|"HTTPS + JWT"| B
    M -->|"OAuth"| FB_Auth
    M -->|"FCM Token"| FCM
    B -->|"Queries"| AWS
    AD -->|"Admin API"| B
```

**C4 Level: Container** — Shows the major technology choices and how the system is structured at the container level.

---

## 4.3 C4 Component Diagram (Backend - Questions Module)

```mermaid
graph TB
    subgraph "Questions Module (NestJS)"
        QC["QuestionController<br/>REST endpoints"]
        QS["QuestionService<br/>Business logic"]
        QR["QuestionRepository<br/>Interface (Domain)"]
        QRI["QuestionRepositoryImpl<br/>Prisma client"]
        QM["Question Model<br/>Prisma schema"]
        QValidator["Validation Pipe<br/>class-validator"]
    end

    QB[("PostgreSQL<br/>RDS")]
    QC --> QValidator
    QValidator --> QS
    QS --> QR
    QR -. "interface" .-> QRI
    QRI --> QM
    QM --> QB
```

**C4 Level: Component** — Shows the internal structure of the Questions module with Clean Architecture layers.

---

## 4.4 C4 Component Diagram (Mobile - Practice Module)

```mermaid
graph TB
    subgraph "Practice Module (Flutter)"
        PS["PracticeScreen<br/>UI Layer"]
        PP["PracticeProvider<br/>Riverpod State"]
        PU["PracticeUseCase<br/>Domain Layer"]
        PR["PracticeRepository<br/>Interface (Domain)"]
        PRI["PracticeRepositoryImpl<br/>Remote + Local Data Sources"]
        PRD["QuestionsRemoteDataSource<br/>REST API"]
        PRD2["QuestionsLocalDataSource<br/>SQLCipher DB]
    end

    PS --> PP
    PP --> PU
    PU --> PR
    PR -. "interface" .-> PRI
    PRI --> PRD
    PRI --> PRD2
    PRD -->|"HTTPS"| BKN["NestJS Backend"]
```

**C4 Level: Component** — Shows the internal structure of the Practice module on the mobile side with Clean Architecture layers.

---

## 4.5 Deployment Diagram

```mermaid
graph TB
    subgraph "AWS Regions"
        AF["Africa West<br/>(Lagos - Primary)"]
        US["US East - Ohio<br/>(Secondary/DR)"]
    end

    subgraph "Production - AWS"
        CF[CloudFront CDN]
        ALB["Application Load Balancer"]
        ECS["ECS Fargate<br/>NestJS Containers (3+ tasks)"]
        RDS[("RDS PostgreSQL<br/>Multi-AZ")]
        REDIS[("ElastiCache Redis<br/>Cluster Mode")]
        S3Buckets["S3 Buckets<br/>Question Packs + Static Assets"]
    end

    subgraph "Staging"
        ECS_STG["ECS Fargate<br/>Staging"]
        RDS_STG[("RDS PostgreSQL<br/>Staging")]
    end

    subgraph "CI/CD"
        GH["GitHub Repo"]
        ACTIONS["GitHub Actions"]
        ECR["ECR Registry"]
    end

    Users["👥 Users (Nigeria + West Africa)"]
    AdminUsers["👩‍💼 Admins (Web)"]

    Users --> CF
    CF --> ALB
    ALB --> ECS
    ECS --> RDS
    ECS --> REDIS
    ECS --> S3Buckets
    CF --> S3Buckets

    AdminUsers --> CF
    CF --> AD_DASH["Next.js Admin Dashboard<br/>(S3 + CloudFront)"]
    AD_DASH --> ALB
    ALB --> ECS

    GH --> ACTIONS
    ACTIONS --> ECR
    ACTIONS --> ECS_STG
    ACTIONS --> ECS
    ECS -->|"Auto-scale"| CF
```

---

## 4.6 Key Sequence Diagram: User Takes a Practice Test

```mermaid
sequenceDiagram
    actor Student
    participant Flutter as Flutter App
    participant Backend as NestJS API
    participant DB as PostgreSQL
    participant Cache as Redis
    participant FCM as Firebase (Push)

    Student->>Flutter: Opens Practice Mode → selects subject/topic
    Flutter->>Cache: Check cached questions for topic
    alt Cache Hit
        Cache-->>Flutter: Return cached questions (local store)
    else Cache Miss / Offline Pack Not Downloaded
        Flutter->>Backend: GET /api/v1/questions?subject=math&topic=algebra&limit=20
        Backend->>DB: SELECT questions WHERE ... (Prisma)
        DB-->>Backend: Query results
        Backend->>Cache: SET key=questions:math:algebra TTL=1h
        Cache-->>Backend: OK
        Backend-->>Flutter: JSON response (20 questions)
        Flutter->>Flutter: Store in SQLCipher local DB
    end

    Flutter->>Student: Display first question with timer
    Student->>Flutter: Selects option B, taps "Next"
    Flutter->>Flutter: Save answer locally (pending sync)

    loop For each question
        Flutter->>Student: Show question + options
        Student->>Flutter: Select answer
        Flutter->>Flutter: Cache answer locally
    end

    Student->>Flutter: Taps "Submit Test"
    Flutter->>Flutter: Calculate score locally (immediate feedback)
    Flutter-->>Student: Display results screen (score + breakdown)

    Flutter->>Backend: POST /api/v1/practice/submit
    Note over Flutter,Backend: When online; offline queue holds submission
    Backend->>DB: INSERT exam_attempt + question_answers
    Backend->>DB: UPDATE user_analytics (topic accuracy)
    DB-->>Backend: Success
    Backend-->>Flutter: 201 Created with result summary

    Backend->>Cache: HINCRBY user:analytics:math:correct_count
    Backend->>Cache: EXPIRE user:analytics key 86400

    Backend-->>Flutter: Result confirmed; sync status = "synced"
```

## Key Sequence Diagram: Admin Publishes a Question

```mermaid
sequenceDiagram
    actor Admin
    participant Dashboard as Next.js Admin
    participant AdminAPI as Admin API (NestJS)
    participant DB as PostgreSQL
    participant Queue as Email Queue
    participant SME as Subject Expert (Email)

    Admin->>Dashboard: Upload CSV with questions
    Dashboard->>AdminAPI: POST /api/v1/admin/questions/bulk (auth)
    AdminAPI->>AdminAPI: Validate CSV format + field mapping
    AdminAPI->>DB: INSERT questions (status=Draft, batch_id)
    DB-->>AdminAPI: Rows inserted
    AdminAPI-->>Dashboard: 201 Created (success/failure counts)

    Admin->>Dashboard: Clicks "Send for Review"
    Dashboard->>AdminAPI: PATCH /api/v1/admin/questions/{id}/review
    AdminAPI->>DB: UPDATE questions SET status=Review WHERE id IN (...)
    DB-->>AdminAPI: Updated rows

    AdminAPI->>Queue: Enqueue notification emails to SMEs
    Queue-->>SME: Email notification

    Expert->>Dashboard: Logs in, reviews question
    Expert->>Dashboard: Approves or Rejects with reason
    Dashboard->>AdminAPI: PATCH /api/v1/admin/questions/{id}/status
    AdminAPI->>DB: UPDATE questions SET status=Approved/Rejected
    DB-->>AdminAPI: Updated

    Admin->>Dashboard: Clicks "Publish" (on approved batch)
    Dashboard->>AdminAPI: PATCH /api/v1/admin/questions/batch/{id}/publish
    AdminAPI->>DB: UPDATE questions SET status=Published, publish_date=NOW()
    DB-->>AdminAPI: Updated
    AdminAPI-->>Dashboard: 200 OK (published count)
```

## Key Sequence Diagram: AI Recommendation Request

```mermaid
sequenceDiagram
    actor Student
    participant Flutter as Flutter App
    participant Backend as NestJS API (AI Module)
    participant AI as AI Recommendation Engine
    participant DB as PostgreSQL
    participant Cache as Redis

    Student->>Flutter: Opens dashboard (requests recommendations)

    Flutter->>Backend: GET /api/v1/ai/recommendations (JWT)
    Backend->>Backend: Verify JWT, extract user_id

    Backend->>Cache: GET user:analytics:{user_id}
    Cache-->>Backend: Cached analytics (or miss)

    Backend->>DB: SELECT topic_accuracy, avg_time, last_n_tests FROM user_analytics WHERE user_id

    DB-->>Backend: Performance data
    Backend->>Cache: SET user:analytics:{user_id} TTL=3600

    Backend->>AI: POST /recommend — {user_id, performance_data}
    AI->>AI: Load model, compute recommendation scores
    AI->>DB: Query questions matching weak areas + appropriate difficulty
    DB-->>AI: Candidate questions
    AI->>AI: Rank by relevance, diversity, spacing (avoid recent questions)
    AI-->>Backend: Ranked list of 10 recommended questions
    Backend-->>Flutter: 200 OK { recommendations: [...questions] }

    Flutter->>Student: Display recommended questions with rationale: "You scored 45% in Algebra — try these"
```

## Key Sequence Diagram: Offline Sync

```mermaid
sequenceDiagram
    participant Mobile as Flutter App
    participant Backend as NestJS API
    participant DB as PostgreSQL

    Mobile->>Mobile: User takes practice test (offline)
    Mobile->>Mobile: Save attempt + answers to SQLCipher (pending_sync=true)

    Note over Mobile: User regains connectivity

    Mobile->>Backend: GET /api/v1/sync/pending
    Backend-->>Mobile: { pending_operations: [...] }

    loop Each pending operation
        Mobile->>Backend: POST /api/v1/sync/upload — { attempt_data, timestamp }
        Backend->>Backend: Conflict check (client timestamp vs server timestamp)

        alt No conflict (client timestamp is newer)
            Backend->>DB: INSERT exam_attempt + question_answers
            Backend->>DB: UPDATE user_analytics
            DB-->>Backend: Success
            Backend-->>Mobile: { status: "accepted", server_timestamp }
        else Conflict (server has newer data)
            Backend-->>Mobile: { status: "conflict", server_data }
            Mobile->>Mobile: Resolve conflict (server-wins for account data; client-wins for test results)
        end
    end

    Backend-->>Mobile: { sync_token: "next_sync_marker" }
    Mobile->>Mobile: Mark synced operations as synced (pending_sync=false)
    Mobile->>Mobile: Delete any operations older than 30 days that synced successfully
```
