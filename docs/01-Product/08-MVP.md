# 08-MVP

## MVP Definition

The Minimum Viable Product (MVP) for CBT Master AI is the smallest set of features that delivers core value to early adopters—JAMB UTME preparation with CBT simulation, practice testing, and basic analytics—while gathering feedback to inform future development.

## MVP Scope

### In Scope `[MVP]`

| Category               | Feature                     | Description                                                                                                         |
| ---------------------- | --------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Exam Simulation**    | JAMB UTME CBT Mode          | Full-length, timed mock exams replicating JAMB's CBT interface                                                      |
| **Question Bank**      | JAMB Past Questions         | 5,000+ curated questions across Mathematics, English Language, Physics, Chemistry, Biology, and CRS/Islamic Studies |
| **Practice Mode**      | Subject & Topic Practice    | Practice questions by subject and topic with immediate feedback                                                     |
| **Analytics**          | Performance Dashboard       | Score history, topic-level accuracy, time-per-question analysis                                                     |
| **Offline Support**    | Download & Practice Offline | Download question packs and practice without internet; sync results when online                                     |
| **User Accounts**      | Auth & Profile              | Email/password registration, profile management                                                                     |
| **Content Management** | Admin Question Upload       | Admin panel for uploading, tagging, and publishing questions                                                        |
| **Notifications**      | Push Notifications          | Daily reminders, new content alerts, result updates                                                                 |
| **UI/UX**              | Flutter Cross-Platform      | Single codebase for Android and iOS with exam-platform-native feel                                                  |
| **Localization**       | English UI                  | English language interface with RTL support readiness                                                               |

### Out of Scope `[FUTURE]`

| Feature                              | Intended Release   |
| ------------------------------------ | ------------------ |
| WAEC SSCE practice                   | v1.1 (Month 7–9)   |
| NECO SSCE practice                   | v1.1 (Month 7–9)   |
| Post-UTME practice                   | v1.2 (Month 10–12) |
| AI adaptive question recommendations | v1.5 (Month 13–18) |
| Tutor/classroom management           | v2.0 (Month 18–24) |
| Yoruba/Hausa/Igbo UI localization    | v2.0 (Month 18–24) |
| Premium subscription                 | v1.1 (Month 7–9)   |
| Live mock examinations               | v2.0 (Month 18+)   |
| Content creator marketplace          | v3.0 (Month 24+)   |

## MVP Feature Prioritization

```
┌─────────────────────────────────────────────────────────┐
│  Priority 1 (MVP Release)                               │
│  ├── JAMB UTME CBT Exam Simulation                     │
│  ├── 5,000+ JAMB Past Questions                       │
│  ├── Subject/Topic Practice with Feedback              │
│  ├── Performance Analytics Dashboard                   │
│  ├── Offline Download & Practice                       │
│  ├── User Registration & Authentication                │
│  ├── Push Notifications                                │
│  └── Admin Content Management                          │
│                                                         │
│  Priority 2 (Post-MVP — v1.1)                          │
│  ├── WAEC SSCE Practice                                │
│  ├── NECO SSCE Practice                                │
│  ├── Premium Subscription                              │
│  └── Exam Packs (one-time purchase)                    │
│                                                         │
│  Priority 3 (v1.2–1.5)                                 │
│  ├── Post-UTME Practice                                │
│  └── AI Adaptive Learning                              │
│                                                         │
│  Priority 4 (v2.0+)                                    │
│  ├── Tutor/Institution Management                      │
│  ├── Localization (Yoruba, Hausa, Igbo)               │
│  └── Content Marketplace                               │
└─────────────────────────────────────────────────────────┘
```

## MVP Success Criteria

| Criterion                   | Target                                     |
| --------------------------- | ------------------------------------------ |
| Download count              | 10,000 within first 3 months               |
| D30 retention               | ≥ 60%                                      |
| App store rating            | ≥ 4.3 / 5.0                                |
| JAMB question accuracy      | ≥ 98% (verified by subject matter experts) |
| Offline functionality       | 100% of core features work offline         |
| Crash-free rate             | ≥ 99.5%                                    |
| Time to first practice test | ≤ 3 minutes from app install               |

## MVP Timeline (Estimated)

| Phase                | Duration    | Deliverable                                       |
| -------------------- | ----------- | ------------------------------------------------- |
| Discovery & Design   | Weeks 1–4   | Finalized designs, wireframes, prototype          |
| Development Sprint 1 | Weeks 5–8   | Auth, user profile, basic UI shell                |
| Development Sprint 2 | Weeks 9–12  | Question bank, practice mode, offline storage     |
| Development Sprint 3 | Weeks 13–16 | CBT exam simulation, timer, scoring               |
| Development Sprint 4 | Weeks 17–20 | Analytics dashboard, notifications, admin panel   |
| QA & Beta Testing    | Weeks 21–22 | Bug fixes, performance optimization, beta release |
| Launch               | Week 23     | Production release to Play Store and App Store    |
| Post-Launch          | Weeks 24–26 | Monitoring, hotfixes, feedback collection         |

## MVP Constraints

| Constraint             | Detail                                                        |
| ---------------------- | ------------------------------------------------------------- |
| **Question Bank Size** | Minimum 5,000 JAMB UTME questions at launch                   |
| **Device Support**     | Android 7.0+ (API 24), iOS 14+; target devices with ≤ 2GB RAM |
| **App Size**           | ≤ 150 MB initial install; downloadable content up to 500 MB   |
| **Data Usage**         | ≤ 5 MB per hour of active use; question downloads compressed  |
| **Team Size**          | 3–5 developers, 1 designer, 1 QA, 1 PM (MVP phase)            |
| **Budget**             | ₦15M–₦25M for MVP development (6 months)                      |
