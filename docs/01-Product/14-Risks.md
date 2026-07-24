# 14-Risks

## Risk Register

| Risk ID | Risk Description                                                                           | Category               | Probability |  Impact  |  Risk Level  | Mitigation Strategy                                                                                                                                                                                          | Owner                 |
| ------- | ------------------------------------------------------------------------------------------ | ---------------------- | :---------: | :------: | :----------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------- |
| R-001   | **Low internet adoption in target regions** limits offline usage and data sync             | Technical / Market     |    High     |   High   | **Critical** | Offline-first architecture ensures core features work without connectivity; lightweight download packs (< 5 MB per subject); compress all content                                                            | Engineering Lead      |
| R-002   | **Content quality and accuracy** — incorrect or outdated questions damage trust            | Content / Reputational |   Medium    |   High   |   **High**   | SME review workflow (REQ-QB-003); automated validation on upload; user feedback mechanism for reporting errors; annual content audit                                                                         | Content Lead          |
| R-003   | **Competitor copycat or well-funded competitor** enters market                             | Competitive            |   Medium    |   High   |   **High**   | Differentiate through AI personalization and offline-first; build strong brand and community; maintain content moat with continuous question bank growth                                                     | Product Lead          |
| R-004   | **Low user retention** — users install but do not return after 30 days                     | Business               |   Medium    |   High   |   **High**   | Push notification engagement strategy; gamification (streaks, badges); in-app reminders; cohort-based onboarding; NPS monitoring with rapid response to negative feedback                                    | Product Lead          |
| R-005   | **App store rejection** due to policy violations                                           | Operational            |     Low     |   High   |  **Medium**  | Pre-submission checklist aligned with Google Play and App Store guidelines; content review for policy compliance; legal review of privacy policy and terms of service                                        | Engineering Lead      |
| R-006   | **Device fragmentation** — app does not perform well on low-end devices                    | Technical              |    High     |  Medium  |   **High**   | Target 2 GB RAM minimum; optimize images and assets; lazy loading for question lists; test on minimum-spec devices (Redmi 4A, Infinix Hot); use Flutter's performance profiling tools                        | Engineering Lead      |
| R-007   | **Data loss or corruption** during offline sync                                            | Technical              |     Low     |   High   |  **Medium**  | Local encrypted SQLite (SQLCipher); conflict-free sync with timestamp-based resolution; periodic backups; transactional operations in sync queue                                                             | Engineering Lead      |
| R-08    | **Security breach** — user data compromised                                                | Security               |     Low     | Critical |   **High**   | HTTPS enforced; bcrypt password hashing; JWT token rotation; SQLCipher for local storage; annual penetration testing; NDPR/GDPR compliance; 2FA for admin panel                                              | Security Lead         |
| R-009   | **Payment integration failure** — subscription or exam pack purchases not processing       | Business / Technical   |   Medium    |   High   |   **High**   | Use platform-native payment (Google Play Billing, Apple IAP); implement purchase restore flow; monitor payment success rates daily; fallback to manual receipt validation                                    | Engineering Lead      |
| R-010   | **Exam body policy change** — JAMB/WAEC/NECO changes CBT format or question patterns       | Regulatory             |     Low     |   High   |  **Medium**  | Maintain active communication channels with examination bodies; flexible question schema to accommodate format changes; content update SLA of ≤ 30 days for format changes                                   | Product Lead          |
| R-011   | **Insufficient initial question bank** — < 5,000 questions at launch delays adoption       | Content                |   Medium    |   High   |   **High**   | Content creation sprint in Month 1–2 (pre-development); partner with subject matter experts and past question publishers; user-generated content pipeline (v2.0)                                             | Content Lead          |
| R-012   | **Burnout on small team** — 3–5 developers working 6 months straight on MVP with no breaks | Operational            |   Medium    |  Medium  |  **Medium**  | Clear sprint cadence (2-week sprints); allocate 20% capacity for refactoring; celebrate milestones; document knowledge in this PRD to reduce bus factor                                                      | PM / Engineering Lead |
| R-013   | **Negative app store reviews** due to bugs or poor UX at launch                            | Reputational           |   Medium    |   High   |   **High**   | Beta testing with 500+ users before launch; crash monitoring from Day 1; rapid hotfix release process (≤ 48 hours); in-app feedback mechanism                                                                | QA Lead               |
| R-014   | **Vendor lock-in** with Firebase and Flutter platform dependencies                         | Technical              |   Medium    |  Medium  |  **Medium**  | Abstract Firebase dependencies behind repository pattern; maintain a backend abstraction layer; avoid platform-specific plugins unless critical; evaluate open-source alternatives for each Firebase service | Engineering Lead      |
| R-015   | **Market timing miss** — exam calendar changes or competitor launches a feature we planned | Business               |     Low     |  Medium  |   **Low**    | Monitor JAMB/WAEC/NECO calendar and announcements; maintain quarterly competitive analysis; maintain 2-sprint buffer for priority pivots                                                                     | Product Lead          |

## Risk Heat Map

```
         Low Impact    Medium Impact    High Impact    Critical Impact
         ──────────────────────────────────────────────────────────────
High     │  R-015      │  R-002,       │  R-004,       │
Prob.    │             │   R-011       │   R-009,      │
         │             │               │   R-013       │
  │      │             │               │               │
Medium   │             │  R-008,       │  R-003,       │
         │             │   R-012       │   R-010       │
  │      │             │               │               │
Low      │             │               │  R-006        │
         ──────────────────────────────────────────────────────────────
          Low           Medium          High           Critical
           Probability → → → → → → → → → →
```

## Risk Escalation Process

1. **Identify** — Any team member identifies a new risk or a change in existing risk status.
2. **Assess** — Update probability and impact ratings; recalculate risk level.
3. **Mitigate** — If risk level is High or Critical, the owner implements mitigation within 1 sprint.
4. **Communicate** — Product Lead reviews risks weekly in the team sync.
5. **Retire** — Risks that are no longer applicable (e.g., mitigated or resolved) are marked as Closed.

## Monitored Risks (Post-Launch)

After launch, the following risks will be monitored continuously via dashboards:

- Crash-free rate (Firebase Crashlytics)
- API latency and error rates (backend monitoring)
- Subscription churn rate (payment analytics)
- Negative app store review rate (store console)
- Content accuracy rate (SME review cycle)
- User NPS score (quarterly survey)
