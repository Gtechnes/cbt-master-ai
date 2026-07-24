# 10-AI Architecture

## Overview

The AI module for CBT Master AI provides personalized question recommendations, adaptive difficulty adjustment, and study plan generation. The AI engine processes user performance data to create adaptive learning paths that improve with continued use.

---

## AI System Architecture

```mermaid
graph TB
    subgraph "AI System"
        REQ["API Gateway<br/>REST: /api/v1/ai/*"]
        ENGINE["AI Recommendation Engine<br/>Python (FastAPI)"]
        MODEL["ML Model<br/>Collaborative Filtering + Content-Based"]
        PIPELINE["Data Pipeline<br/>Batch + Real-time"]
        FEATURE_STORE["Feature Store<br/>(Redis + PostgreSQL)"]
        TRAINING["Model Training Pipeline"]
        MONITOR["AI Monitoring<br/>Drift Detection, Accuracy"]
    end

    Flutter["Flutter Mobile App"] -->|"GET /api/v1/ai/recommendations"| REQ
    Flutter -->|"GET /api/v1/ai/study-plan"| REQ

    REQ -->|"gRPC"| ENGINE
    ENGINE -->|"Query"| FEATURE_STORE
    ENGINE -->|"Inference"| MODEL
    ENGINE -->|"Recommendations"| REQ
    ENGINE -->|"Logs"| MONITOR

    PIPELINE -->|"Batch: user performance agg"| FEATURE_STORE
    PIPELINE -->|"Batch: model retraining triggers"| TRAINING
    TRAINING -->|"Updated model artifact"| MODEL
    PIPELINE -->|"Stream: real-time performance events"| FEATURE_STORE
```

---

## Service Architecture

### AI Engine (Python FastAPI) — Separate Microservice

The AI engine is deployed as a separate microservice (container) on AWS ECS Fargate that communicates with the NestJS backend via HTTP/gRPC.

```
┌──────────────────────────────────────────────────────┐
│                     AI Engine                        │
│                                                      │
│  ┌────────────────────────────────────────────────┐  │
│  │           FastAPI Application                  │  │
│  │  ┌─────────┐  ┌──────────────┐  ┌──────────┐ │  │
│  │  │/recs   │  │/study-plan   │  │/weak-areas│ │  │
│  │  │endpoint│  │endpoint      │  │endpoint   │ │  │
│  │  └────┬────┘  └──────┬───────┘  └─────┬────┘ │  │
│  │       │              │                 │       │  │
│  │  ┌────▼──────────────▼─────────────────▼────┐  │  │
│  │  │         Recommendation Engine            │  │  │
│  │  │  1. Fetch user performance data          │  │  │
│  │  │  2. Identify weak areas (<50% accuracy)   │  │  │
│  │  │  3. Calculate score weighting per topic   │  │  │
│  │  │  4. Query question pool (difficulty match)│  │  │
│  │  │  5. Apply diversity/deduplication rules   │  │  │
│  │  │  6. Return ranked question list           │  │  │
│  │  └───────────────────────────────────────────┘  │  │
│  └────────────────────────────────────────────────┘  │
│                                                      │
│  ┌────────────────────────────────────────────────┐  │
│  │  Model Serving (future: TensorFlow/PyTorch)    │  │
│  │  Currently: rule-based heuristic engine        │  │
│  │  Future: trained collaborative filtering model │  │
│  └────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────┘
```

---

## Phase 1: Rule-Based Recommendation Engine (MVP)

### Algorithm Overview

The MVP recommendation engine uses a scoring heuristic based on:

1. **Weak Area Priority** — Topics with accuracy < 50% get highest priority weight.
2. **Difficulty Calibration** — Questions match the user's average difficulty level, with a slight bias toward slightly harder questions to promote growth.
3. **Spacing Factor** — Questions that haven't been seen by the user recently are prioritized (to avoid repetition).
4. **Diversity** — The recommended set distributes across weak topics rather than concentrating on one.

### Recommendation Algorithm (Pseudocode)

```
Algorithm: RecommendQuestions(user_id, N=10)
Input: user_id, number of recommendations N
Output: ranked list of N question IDs

1. Fetch user analytics for user_id:
   - topic_accuracy: map<topic, accuracy_pct>
   - total_questions_attempted: int
   - recent_question_ids: set of question IDs seen in last 30 days

2. Identify weak areas:
   - weak_topics = {topic for topic, acc in topic_accuracy.items()
                    if acc < 0.50 and attempted_questions > 5}

3. If no weak topics:
   - weak_topics = topics with lowest accuracy (top 3 by default)

4. Calculate topic_weights:
   - For each weak_topic:
     weight = (1.0 - topic_accuracy[weak_topic]) * 10
     weight *= exam_subject_weight[weak_topic.subject]
   - Normalize weights to sum to 1.0

5. Query questions:
   - For each weak_topic (proportional to weight):
     pool = SELECT id, question_text, difficulty
     FROM questions
     WHERE subject = weak_topic.subject
       AND topic = weak_topic.name
       AND status = 'published'
       AND id NOT IN recent_question_ids
     ORDER BY RANDOM()
     LIMIT (N * weight) + 2  (oversample for dedup)

6. Deduplicate and fill:
   - selected = []
   - For each question in all pools:
     If question.id not in selected:
       selected.append(question)
     If len(selected) >= N: break

7. Return selected
```

---

## Phase 2: Machine Learning Model (v1.5)

### Model Architecture

| Component             | Technology                                                                          | Purpose                                              |
| --------------------- | ----------------------------------------------------------------------------------- | ---------------------------------------------------- |
| **Model Type**        | LightGBM (gradient boosted trees)                                                   | Tabular data; works well with sparse features        |
| **Features**          | user_id, topic, recent_accuracy, avg_time, difficulty, question_source, question_id | Predict probability of user answering correctly      |
| **Target Variable**   | `is_correct` (binary: 1/0)                                                          | Whether the user answers correctly                   |
| **Training Data**     | Historical question attempt records from PostgreSQL                                 |                                                      |
| **Training Schedule** | Weekly retraining (batch) + daily incremental update (stream)                       |                                                      |
| **Model Serving**     | ONNX Runtime (fast inference)                                                       | Sub-10ms per prediction                              |
| **Feedback Loop**     | Model accuracy monitored via prediction vs actual outcome                           | Model recalibrated if accuracy drops below threshold |

### Feature Engineering Pipeline

```
Raw Data (PostgreSQL) → Transform → Feature Store → Model Training

Features:
├── User Features
│   ├── overall_accuracy (last 30 days)
│   ├── accuracy_by_subject (vector)
│   ├── accuracy_by_topic (vector)
│   ├── avg_time_per_question (last 30d)
│   ├── total_attempts_last_30d
│   ├── days_since_last_practice
│   └── consecutive_days_active
│
├── Question Features
│   ├── difficulty (categorical: Easy/Medium/Hard)
│   ├── topic (categorical → embedding)
│   ├── subject (categorical → embedding)
│   ├── source (categorical)
│   └── question_id (categorical → embedding)
│
└── Context Features
    ├── time_of_day (categorical)
    ├── is_weekend (boolean)
    └── practice_mode (practice/mock)
```

### Model Serving Architecture

```mermaid
graph LR
    A[NestJS Backend] -->|HTTP POST /predict| B(AI Engine FastAPI)
    B --> C[ONNX Runtime]
    C -->|model_weights.onnx| D[Feature Vector]
    D --> E[Prediction: p(correct)]
    E -->|score 0-1| B
    B -->|ranked recommendations| A

    F[Batch Training Job] -->|weekly| G[Training Pipeline<br/>(Python + sklearn)]
    G -->|evaluate on holdout| H{Accuracy > threshold?}
    H -->|Yes| I[Register model in<br/>Model Registry (S3)]
    H -->|No| J[Alert + keep current model]
    I --> K[Deploy new model artifact<br/>to AI Engine container]
    K --> C
```

---

## API Contracts

### GET /api/v1/ai/recommendations

| Field                 | Type                     | Description                                   |
| --------------------- | ------------------------ | --------------------------------------------- |
| `user_id`             | string (path)            | User UUID                                     |
| `count`               | int (query, default 10)  | Number of recommendations to return           |
| `subject`             | string (query, optional) | Filter by subject                             |
| `exclude_recent_days` | int (query, default 7)   | Exclude questions attempted in this many days |

**Response (200):**

```json
{
  "success": true,
  "data": {
    "recommendations": [
      {
        "question_id": "uuid",
        "subject": "Mathematics",
        "topic": "Algebra",
        "difficulty": "Medium",
        "score": 0.72,
        "rationale": "You scored 45% in Algebra. This medium-difficulty question targets your weak area."
      }
    ],
    "summary": {
      "weak_areas_identified": ["Algebra", "Geometry"],
      "recommendation_strategy": "weak_area_priority",
      "generated_at": "2026-07-24T13:00:00Z"
    }
  }
}
```

### GET /api/v1/ai/study-plan

| Field     | Type                    | Description                       |
| --------- | ----------------------- | --------------------------------- |
| `user_id` | string (path)           | User UUID                         |
| `days`    | int (query, default 14) | Number of days for the study plan |

**Response (200):**

```json
{
  "success": true,
  "data": {
    "plan": [
      {
        "day": 1,
        "date": "2026-07-25",
        "subject": "Mathematics",
        "topic": "Algebra",
        "estimated_minutes": 30,
        "questions_count": 15,
        "difficulty_target": "Medium"
      }
    ],
    "total_estimated_minutes": 420,
    "generated_at": "2026-07-24T13:00:00Z"
  }
}
```

### GET /api/v1/ai/weak-areas

**Response (200):**

```json
{
  "success": true,
  "data": {
    "weak_areas": [
      {
        "subject": "Mathematics",
        "topic": "Algebra",
        "accuracy": 0.45,
        "questions_attempted": 22,
        "priority_score": 0.82
      }
    ],
    "strong_areas": [
      {
        "subject": "English Language",
        "topic": "Vocabulary",
        "accuracy": 0.88,
        "questions_attempted": 45
      }
    ],
    "generated_at": "2026-07-24T13:00:00Z"
  }
}
```

---

## Data Flow: AI Recommendation Request

```mermaid
sequenceDiagram
    participant Student as Student (Mobile)
    participant Flutter as Flutter App
    participant Backend as NestJS API
    participant AI as AI Engine
    participant DB as PostgreSQL
    participant Cache as Redis

    Student->>Flutter: Opens dashboard (requests recommendations)
    Flutter->>Backend: GET /api/v1/ai/recommendations (JWT)
    Backend->>Backend: Verify JWT, extract user_id
    Backend->>Cache: GET user_features:{user_id}

    alt Cache Hit
        Cache-->>Backend: Cached user features
    else Cache Miss
        Backend->>DB: SELECT analytics data for user_id
        Backend->>Cache: SET user_features:{user_id} TTL=3600
        Cache-->>Backend: Stored for next request
    end

    Backend->>AI: POST /recommend {user_id, features}
    AI->>AI: Compute recommendations (rule-based or ML)
    AI->>DB: Query matching questions
    DB-->>AI: Candidate question pool
    AI-->>Backend: 200 {recommendations: [...]}
    Backend-->>Flutter: 200 OK {recommendations}

    Flutter->>Student: Display recommendations
    Note over Student: "You scored 45% in Algebra — try these"
```

---

## AI Model Lifecycle

| Stage                   | Activity                                             | Frequency                 | Owner         |
| ----------------------- | ---------------------------------------------------- | ------------------------- | ------------- |
| **Data Collection**     | Aggregate question attempts, user performance data   | Continuous                | AI Service    |
| **Feature Engineering** | Compute features from raw data, update feature store | Daily                     | Data Pipeline |
| **Model Training**      | Train LightGBM model on latest features              | Weekly                    | ML Engineer   |
| ** Model Evaluation**   | Evaluate on holdout set; compare with previous model | Post-training             | ML Engineer   |
| **Model Registration**  | Register passing model in model registry             | Post-evaluation           | ML Engineer   |
| **Model Deployment**    | Deploy new model artifacts to AI Engine container    | Manual or CI/CD-triggered | DevOps        |
| **Monitoring**          | Track prediction accuracy, drift detection, latency  | Continuous                | AI Service    |
| **Model Retirement**    | Archive models older than 30 days                    | Monthly                   | DevOps        |

---

## Non-Goals (MVP)

The following AI capabilities are NOT in scope for MVP:

- Natural language question generation (NLG)
- Essay grading / free-text answer evaluation
- Voice-based interaction or pronunciation feedback
- Computer vision / handwriting recognition
- Reinforcement learning from user behavior (beyond basic heuristics)
- Personalized motivational messages (planned as future engagement feature)
