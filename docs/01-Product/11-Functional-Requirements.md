# 11-Functional-Requirements

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                    Client (Flutter App)                 │
│  ┌──────────┐ ┌──────────┐ ┌───────────┐ ┌──────────┐ │
│  │  Auth    │ │  Practice │ │  Analytics │ │  Offline │ │
│  │  Module  │ │  Module   │ │  Module    │ │  Storage │ │
│  └──────────┘ └──────────┘ └───────────┘ └──────────┘ │
│  ┌──────────┐ ┌──────────┐ ┌───────────┐ ┌──────────┐ │
│  │  AI      │ │  Notify  │ │  Settings  │ │  UI/UX   │ │
│  │  Engine  │ │  Module  │ │  Module    │ │  Layer   │ │
│  └──────────┘ └──────────┘ └───────────┘ └──────────┘ │
└───────────────────────┬───────────────────────────────┘
                        │ REST API / WebSocket / Local DB
                        ▼
┌─────────────────────────────────────────────────────────┐
│                  Backend (Node.js / Firebase)           │
│  ┌──────────┐ ┌──────────┐ ┌───────────┐ ┌──────────┐ │
│  │ Auth     │ │ Questions│ │ Analytics  │ │ Push     │ │
│  │ Service  │ │ Service  │ │ Service    │ │ Notifications│
│  └──────────┘ └──────────┘ └───────────┘ └──────────┘ │
│  ┌──────────┐ ┌──────────┐ ┌───────────┐             │
│  │ Payment  │ │ AI Service│ │ Admin API │             │
│  │ Service  │ │ Engine   │ │ Service  │             │
│  └──────────┘ └──────────┘ └───────────┘             │
└───────────────────────┬───────────────────────────────┘
                        │
┌───────────────────────▼───────────────────────────────┐
│              Data Layer                                │
│  ┌──────────┐ ┌──────────┐ ┌───────────┐ ┌──────────┐ │
│  │Firebase   │ │ Cloud SQL│ │ Redis     │ │ S3 / GCS │ │
│  │ Auth     │ │ Questions│ │ Analytics │ │ File     │ │
│  │ Firestore│ │ PostgreSQL│ │ Cache     │ │ Storage  │ │
│  └──────────┘ └──────────┘ └───────────┘ └──────────┘ │
└─────────────────────────────────────────────────────────┘
```

## Module: Authentication & User Management

### REQ-AUTH-001: Email/Password Registration

| Attribute            | Detail                                                                                                            |
| -------------------- | ----------------------------------------------------------------------------------------------------------------- |
| **ID**               | REQ-AUTH-001                                                                                                      |
| **Description**      | The system shall allow users to register with a valid email address and a password meeting strength requirements. |
| **Version**          | MVP                                                                                                               |
| **Dependencies**     | Firebase Authentication, Email Service                                                                            |
| **Validation Rules** | Email: RFC 5322 compliant. Password: min 8 chars, ≥1 uppercase, ≥1 lowercase, ≥1 digit.                           |
| **Error Handling**   | Inline validation messages for each field; generic error on server failure.                                       |
| **Security**         | Passwords hashed with bcrypt on server; no plaintext storage.                                                     |

### REQ-AUTH-002: Email Verification

| Attribute       | Detail                                                                                                                 |
| --------------- | ---------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-AUTH-002                                                                                                           |
| **Description** | Upon registration, the system shall send a verification email; the account is activated only after email verification. |
| **Version**     | MVP                                                                                                                    |

### REQ-AUTH-003: JWT Session Management

| Attribute       | Detail                                                                                                             |
| --------------- | ------------------------------------------------------------------------------------------------------------------ |
| **ID**          | REQ-AUTH-003                                                                                                       |
| **Description** | The system shall issue a JWT upon successful login with a 24-hour expiry and a refresh token with a 30-day expiry. |
| **Version**     | MVP                                                                                                                |

### REQ-AUTH-004: Social Login (Google)

| Attribute       | Detail                                                                                    |
| --------------- | ----------------------------------------------------------------------------------------- |
| **ID**          | REQ-AUTH-004                                                                              |
| **Description** | The system shall support Google Sign-In via OAuth 2.0 for both Android and iOS platforms. |
| **Version**     | v1.1                                                                                      |

### REQ-AUTH-005: Account Lockout

| Attribute       | Detail                                                                                     |
| --------------- | ------------------------------------------------------------------------------------------ |
| **ID**          | REQ-AUTH-005                                                                               |
| **Description** | The system shall lock an account for 15 minutes after 5 consecutive failed login attempts. |
| **Version**     | MVP                                                                                        |

## Module: Question Bank & Content

### REQ-QB-001: Question Entity Schema

| Attribute       | Detail                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-QB-001                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
| **Description** | Each question in the system shall have the following fields: `question_id` (UUID), `text` (string), `options` (array of 4 strings), `correct_option_index` (integer 0–3), `subject` (enum), `topic` (string), `difficulty` (enum: Easy, Medium, Hard), `explanation` (string, optional), `source` (enum: JAMB, WAEC, NECO, Custom), `tags` (array of strings), `status` (enum: Draft, Review, Approved, Published), `created_at` (timestamp), `updated_at` (timestamp). |
| **Version**     | MVP                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |

### REQ-QB-002: Question CRUD (Admin)

| Attribute       | Detail                                                                                                                        |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-QB-002                                                                                                                    |
| **Description** | The admin panel shall support Create, Read, Update, and Delete operations for questions, including bulk upload via CSV/Excel. |
| **Version**     | MVP                                                                                                                           |

### REQ-QB-003: Question Publish Workflow

| Attribute       | Detail                                                                                                                           |
| --------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-QB-003                                                                                                                       |
| **Description** | Questions shall follow a publish workflow: Draft → Review → Approved → Published. Only Published questions are visible to users. |
| **Version**     | MVP                                                                                                                              |

### REQ-QB-004: Subject and Topic Taxonomy

| Attribute       | Detail                                                                                                                                                                                                                                                                                                                                                             |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **ID**          | REQ-QB-004                                                                                                                                                                                                                                                                                                                                                         |
| **Description** | The system shall maintain a subject and topic taxonomy: JAMB subjects (English Language, Mathematics, Physics, Chemistry, Biology, CRS/Islamic Studies), WAEC subjects (English Language, Mathematics, Further Mathematics, Physics, Chemistry, Biology, Agricultural Science, etc.), NECO subjects (comparable list), Post-UTME subjects (varies by institution). |
| **Version**     | MVP                                                                                                                                                                                                                                                                                                                                                                |

### REQ-QB-005: Question Retrieval API

| Attribute       | Detail                                                                                                                                                               |
| --------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-QB-005                                                                                                                                                           |
| **Description** | The system shall expose a REST API endpoint to retrieve questions filtered by subject, topic, difficulty, and source, with pagination support (default 20 per page). |
| **Version**     | MVP                                                                                                                                                                  |

## Module: Practice Mode

### REQ-PRC-001: Subject Practice Session

| Attribute       | Detail                                                                                                                                                  |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-PRC-001                                                                                                                                             |
| **Description** | The system shall allow users to start a practice session for a specific subject and topic, selecting random questions from the published question bank. |
| **Version**     | MVP                                                                                                                                                     |

### REQ-PRC-002: Configurable Test Parameters

| Attribute       | Detail                                                                                                                                                            |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-PRC-002                                                                                                                                                       |
| **Description** | The system shall allow users to configure the number of questions (10–100), time per question (30s–3 min), and whether to enable a time limit (or no time limit). |
| **Version**     | MVP                                                                                                                                                               |

### REQ-PRC-003: Single-Question Presentation

| Attribute       | Detail                                                                                                                                                                                          |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-PRC-003                                                                                                                                                                                     |
| **Description** | Questions shall be presented one at a time with all four options displayed. Navigation between questions shall be supported via "Next" and "Previous" buttons, plus a question navigator panel. |
| **Version**     | MVP                                                                                                                                                                                             |

### REQ-PRC-004: Flag for Review

| Attribute       | Detail                                                                                                                                                              |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-PRC-004                                                                                                                                                         |
| **Description** | The system shall allow users to flag questions for review during a practice session. Flagged questions are visually distinct and grouped at the end of the session. |
| **Version**     | MVP                                                                                                                                                                 |

### REQ-PRC-005: Timer and Auto-Submit

| Attribute       | Detail                                                                                                                                                                                                                                                                        |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-PRC-005                                                                                                                                                                                                                                                                   |
| **Description** | The system shall enforce the configured time limit per question and for the overall test. When time expires (per question or per test), unanswered questions are auto-submitted. Tests cannot be submitted before the first timer expires unless the user explicitly submits. |
| **Version**     | MVP                                                                                                                                                                                                                                                                           |

### REQ-PRC-006: Session Resume (Offline Sync)

| Attribute       | Detail                                                                                                                                                                                          |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-PRC-006                                                                                                                                                                                     |
| **Description** | If a user navigates away from a practice session, the system shall save progress and allow resumption from the last unanswered question. Progress is saved locally with cloud sync when online. |
| **Version**     | MVP                                                                                                                                                                                             |

### REQ-PRC-007: Result Computation and Display

| Attribute       | Detail                                                                                                                                                                                                                           |
| --------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-PRC-007                                                                                                                                                                                                                      |
| **Description** | Upon test completion, the system shall compute and display: total score (correct/total), accuracy percentage, time taken, and per-question review with correct answer highlighted in green and user's answer highlighted in red. |
| **Version**     | MVP                                                                                                                                                                                                                              |

### REQ-PRC-008: Full-Length JAMB Mock Exam

| Attribute       | Detail                                                                                                                            |
| --------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-PRC-008                                                                                                                       |
| **Description** | The system shall support a full-length JAMB UTME mock exam: 180 questions, 2-hour total duration, following JAMB paper structure. |
| **Version**     | MVP                                                                                                                               |

## Module: Analytics & Performance Tracking

### REQ-ANA-001: Performance Dashboard

| Attribute       | Detail                                                                                                                                                                                                                   |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **ID**          | REQ-ANA-001                                                                                                                                                                                                              |
| **Description** | The system shall display a performance dashboard with: score trend chart (last 30 days), subject-wise accuracy bar chart, daily practice streak counter, and weak area indicators (subjects/topics with < 50% accuracy). |
| **Version**     | MVP                                                                                                                                                                                                                      |

### REQ-ANA-002: Topic-Level Accuracy Tracking

| Attribute       | Detail                                                                                                                                                                                           |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **ID**          | REQ-ANA-002                                                                                                                                                                                      |
| **Description** | The system shall track and display accuracy at the topic level within each subject, showing historical trends with sparkline charts. Topics below 50% accuracy are flagged as "Needs Attention." |
| **Version**     | MVP                                                                                                                                                                                              |

### REQ-ANA-003: Test History | Attribute | Detail |

| **ID** | REQ-ANA-003 |
| **Description** | The system shall maintain a complete test history for each user, including: test type (subject practice, mock exam), date, duration, score, accuracy, and per-question results. |
| **Version** | MVP |

### REQ-ANA-004: Time-Per-Question Analysis

| Attribute       | Detail                                                                                                                                                    |
| --------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**          | REQ-ANA-004                                                                                                                                               |
| **Description** | The system shall track the average time each user spends per question and per topic, and compare it against the recommended time allocation for the exam. |
| **Version**     | v1.1                                                                                                                                                      |

### REQ-ANA-005: Comparative Analytics (v1.1) | Attribute | Detail |

| **ID** | REQ-ANA-005 |
| **Description** | The system shall allow users to compare performance across different time ranges (Last 7 days, Last 30 days, Last 90 days, All time) with overlapping charts. |
| **Version** | v1.1 |

## Module: Offline & Content Management

### REQ-OFF-001: Question Pack Download | Attribute | Detail |

| **ID** | REQ-OFF-001 |
| **Description** | The system shall allow users to download question packs (by subject or topic) as compressed, encrypted files for offline use. Downloaded packs are stored in local encrypted SQLite storage. |
| **Version** | MVP |
| **Constraints** | Max 3 concurrent downloads; storage monitoring with < 100 MB warning. |

### REQ-OFF-002: Offline Practice | Attribute | Detail |

| **ID** | REQ-OFF-002 |
| **Description** | All practice functionality (question display, test taking, answer submission, result viewing) shall work fully offline for downloaded content. Test results are stored locally and synced to the server when connectivity is restored. |
| **Version** | MVP |

### REQ-OFF-003: Background Sync | Attribute | Detail |

| **ID** | REQ-OFF-003 |
| **Description** | The system shall queue all local actions (test submissions, analytics events) and sync them with the server in the background when connectivity is restored. Conflict resolution: server-wins for account data, timestamp-based for test results. |
| **Version** | MVP |

## Module: Notifications

### REQ-NTF-001: Daily Practice Reminder | Attribute | Detail |

| **ID** | REQ-NTF-001 |
| **Description** | The system shall send a daily push notification at the user's configured time (default: 8:00 PM local time) with personalized content based on weak areas and streak count. No notifications between 10:00 PM and 6:00 AM. |
| **Version** | MVP |

### REQ-NTF-002: Milestone Notifications | Attribute | Detail |

| **ID** | REQ-NTF-002 |
| **Description** | The system shall emit push notifications for milestone achievements: 7-day streak, 30-day streak, first mock exam, 100 questions in a subject, > 80% accuracy in a topic. Maximum 3 milestone notifications per 24 hours. |
| **Version** | v1.1 |

## Module: AI & Recommendations (Future)

### REQ-AI-001: Personalized Question Recommendations | Attribute | Detail |

| **ID** | REQ-AI-001 |
| **Description** | The system shall analyze user performance data and generate personalized question recommendations that target weak areas and gradually increase in difficulty. |
| **Version** | v1.5 |
| **Dependencies** | AI recommendation engine model, performance data pipeline |

### REQ-AI-002: Adaptive Difficulty Engine | Attribute | Detail |

| **ID** | REQ-AI-002 |
| **Description** | The system shall dynamically adjust question difficulty in real-time based on the user's recent performance: correct consecutive answers increase difficulty; incorrect answers decrease difficulty. |
| **Version** | v1.5 |

### REQ-AI-003: Study Plan Generator | Attribute | Detail |

| **ID** | REQ-AI-003 |
| **Description** | The system shall generate a 14-day personalized study plan with daily targets weighted by the user's weakest areas and the exam's subject weighting. |
| **Version** | v1.5 |

### REQ-AI-004: Weak Area Detection | Attribute | Detail |

| **ID** | REQ-AI-004 |
| **Description** | The system shall automatically detect weak areas (topics with accuracy below 50% over the last 30 days) and surface them prominently in the UI with targeted practice suggestions. |
| **Version** | v1.1 (basic); v1.5 (AI-enhanced) |

## Module: Admin & Content Management

### REQ-ADMIN-001: Admin Dashboard

| Attribute          | Detail                                                                                                                                                                                                                                      |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **ID**             | REQ-ADMIN-001                                                                                                                                                                                                                               |
| **Description**    | The system shall provide a web-based admin dashboard for managing users, questions, and content. The dashboard shall include: question upload (single and bulk), publish workflow management, user analytics, and system health monitoring. |
| **Version**        | MVP                                                                                                                                                                                                                                         |
| **Access Control** | Role-based (Admin, SME). Accessible only via IP whitelist and 2FA.                                                                                                                                                                          |

### REQ-ADMIN-002: Publish Workflow Management | Attribute | Detail |

| **ID** | REQ-ADMIN-002 |
| **Description** | The admin panel shall support the question publish workflow: Draft → Review → Approved → Published. Admins can assign questions to SMEs, override workflow status, and bulk publish. |
| **Version** | MVP |

### REQ-ADMIN-003: User Management | Attribute | Detail |

| **ID** | REQ-ADMIN-003 |
| **Description** | The admin panel shall display user metrics: total users, active users, retention rates, premium conversions, and top-performing users. |
| **Version** | MVP |

## Module: Subscription & Monetization (Future)

### REQ-PAY-001: Premium Subscription | Attribute | Detail |

| **ID** | REQ-PAY-001 |
| **Description** | The system shall support in-app premium subscription purchases (₦1,500/month or ₦12,000/year) via Google Play Billing and Apple In-App Purchase. Premium unlocks: unlimited practice tests, AI recommendations, custom study plans, unlimited downloads. |
| **Version** | v1.1 |

### REQ-PAY-002: One-Time Exam Packs | Attribute | Detail |

| **ID** | REQ-PAY-002 |
| **Description** | The system shall support one-time purchases of exam-specific or subject-specific question packs (₦500–₦2,000). |
| **Version** | MVP |

### REQ-PAY-003: Purchase Restore | Attribute | Detail |

| **ID** | REQ-PAY-003 |
| **Description** | Premium subscribers shall be able to restore their purchases on a new device via the subscription restoration flow provided by each platform's store SDK. |
| **Version** | v1.1 |
