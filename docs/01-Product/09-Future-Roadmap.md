# 09-Future-Roadmap

## Product Roadmap Overview

```
Phase 1 (MVP)     Phase 2          Phase 3          Phase 4          Phase 5
─────────────────────────────────────────────────────────────────────────────
Months 1–6         Months 7–12      Months 13–18     Months 19–24     Months 25–36
   JAMB UTME          WAEC NECO        AI Adaptive      B2B Platform     Ecosystem
   Core CBT           Post-UTME        Recommendations  Tutor Tools      & Marketplace
```

## Phase 1: MVP (Months 1–6)

**Focus:** JAMB UTME CBT preparation — core functionality and initial user acquisition.

| Milestone | Deliverable           | Success Criteria                                      |
| --------- | --------------------- | ----------------------------------------------------- |
| M1.1      | Auth & User Profiles  | Registration, login, profile management               |
| M1.2      | JAMB Question Bank    | 5,000+ questions, tagged by subject and topic         |
| M1.3      | Practice Mode         | Subject/topic practice with immediate answer feedback |
| M1.4      | CBT Exam Simulation   | Timed full-length JAMB mock exam with CBT UI          |
| M1.5      | Performance Analytics | Score history, topic accuracy, time analysis          |
| M1.6      | Offline Mode          | Download packs, practice offline, sync results        |
| M1.7      | Admin Panel           | Question CRUD, publish workflow, analytics            |
| M1.8      | Push Notifications    | Reminders, new content alerts                         |
| M1.9      | Launch                | Play Store + App Store release                        |

## Phase 2: Expansion (Months 7–12)

**Focus:** Expand exam coverage and introduce monetization.

| Milestone | Deliverable          | Success Criteria                                                  |
| --------- | -------------------- | ----------------------------------------------------------------- |
| M2.1      | WAEC SSCE Practice   | Full WAEC subject coverage, 10,000+ questions                     |
| M2.2      | NECO SSCE Practice   | Full NECO subject coverage, 5,000+ questions                      |
| M2.3      | Premium Subscription | ₦1,500/mo or ₦12,000/yr with unlimited access                     |
| M2.4      | Exam Packs           | Subject-specific one-time purchases (₦500–₦2,000)                 |
| M2.5      | Enhanced Analytics   | Comparative analysis, trend identification, study recommendations |
| M2.6      | Community Features   | Study groups, leaderboards, result sharing                        |

## Phase 3: AI & Intelligence (Months 13–18)

**Focus:** AI-driven adaptive learning and personalization.

| Milestone | Deliverable              | Success Criteria                                                |
| --------- | ------------------------ | --------------------------------------------------------------- |
| M3.1      | AI Recommendation Engine | Personalized question suggestions based on performance          |
| M3.2      | Adaptive Difficulty      | Questions adjust difficulty based on real-time performance      |
| M3.3      | Weak Area Detection      | Automatic identification of weak topics with targeted exercises |
| M3.4      | Study Planner            | AI-generated study schedule based on exam date and performance  |
| M3.5      | Post-UTME Practice       | Post-UTME CBT simulation for university admission prep          |

## Phase 4: Platform & B2B (Months 19–24)

**Focus:** Tutor/institution tools and localization.

| Milestone | Deliverable       | Success Criteria                              |
| --------- | ----------------- | --------------------------------------------- |
| M4.1      | Tutor Dashboard   | Class creation, assignment, progress tracking |
| M4.2      | Institution Plan  | B2B pricing for schools and coaching centers  |
| M4.3      | Localization      | Yoruba, Hausa, Igbo UI language support       |
| M4.4      | Content API       | API for third-party content providers         |
| M4.5      | Enhanced Security | Secure exam mode with proctoring features     |

## Phase 5: Ecosystem (Months 25–36)

**Focus:** Platform ecosystem and market expansion.

| Milestone | Deliverable             | Success Criteria                                     |
| --------- | ----------------------- | ---------------------------------------------------- |
| M5.1      | Content Marketplace     | Educators can create and sell question packs         |
| M5.2      | Live Mock Exams         | Proctored, real-time mock examinations               |
| M5.3      | Other African Exams     | TSC, KCX, and other West African examination support |
| M5.4      | API Ecosystem           | Public API for partners and integrators              |
| M5.5      | International Expansion | Ghana, Kenya, South Africa markets                   |

## Roadmap Principles

1. **Evidence-Driven** — Each phase is gated by data from the previous phase; no feature ships without validated user need.
2. **Customer Feedback Loop** — Beta testing and user feedback directly influence roadmap priorities.
3. **Incremental Delivery** — Features are shipped in small, testable increments rather than large batches.
4. **Maintainability** — Technical debt is explicitly tracked and allocated in each phase.
5. **Market Responsiveness** — Roadmap is reviewed quarterly and adjusted based on market dynamics.

## Dependency Map

```
Phase 1 ──► Phase 2 ──► Phase 3
  │              │              │
  ▼              ▼              ▼
  Auth    ──►  Payment  ──►  AI Model Training
  Question   ──►  Exam     ──►  Personalization
  Bank        Coverage       Engine
  Analytics  ──►  B2B      ──►  Marketplace
  Offline    ──►  Local.   ──►  API Platform
```
