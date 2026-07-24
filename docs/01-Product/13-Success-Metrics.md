# 13-Success Metrics

## Key Performance Indicators (KPIs)

### 1. User Acquisition Metrics

| Metric                        | Definition                                      | Measurement              | Target (Month 12) |
| ----------------------------- | ----------------------------------------------- | ------------------------ | ----------------- |
| Downloads                     | Total app installs from Play Store + App Store  | Store console + Firebase | 100,000           |
| New Users (Monthly)           | Unique first-time installs per month            | Firebase Analytics       | 15,000/month      |
| Organic vs Paid Install Ratio | % of organic vs paid installs                   | Attribution (AppsFlyer)  | ≥ 60% organic     |
| Cost Per Install (CPI)        | Total marketing spend / new installs            | Marketing finance        | ≤ ₦200            |
| Viral Coefficient             | Average invites sent per user × conversion rate | Referral tracking        | ≥ 0.3             |

### 2. Engagement Metrics

| Metric                     | Definition                              | Measurement        | Target (Month 12) |
| -------------------------- | --------------------------------------- | ------------------ | ----------------- |
| DAUs                       | Daily Active Users                      | Firebase Analytics | 20,000            |
| MAUs                       | Monthly Active Users                    | Firebase Analytics | 100,000           |
| DAU/MAU Ratio              | Stickiness metric                       | Firebase Analytics | ≥ 0.40 (40%)      |
| D1 Retention               | % of users active on day after install  | Firebase Analytics | ≥ 65%             |
| D30 Retention              | % of users active 30 days after install | Firebase Analytics | ≥ 60%             |
| D90 Retention              | % of users active 90 days after install | Firebase Analytics | ≥ 20%             |
| Sessions per User per Week | Average number of sessions              | Firebase Analytics | ≥ 3               |
| Session Duration           | Average minutes per session             | Firebase Analytics | ≥ 20 min          |

### 3. Product Engagement Metrics

| Metric                                   | Definition                             | Measurement          | Target (Month 12) |
| ---------------------------------------- | -------------------------------------- | -------------------- | ----------------- |
| Practice Tests Started per User per Week | Average practice tests initiated       | Backend analytics    | ≥ 2               |
| Mock Exams Completed per User per Month  | Average full-length mock exams         | Backend analytics    | ≥ 3               |
| Questions Answered per User per Day      | Average questions attempted            | Backend analytics    | ≥ 15              |
| Offline Usage Rate                       | % of sessions that use offline mode    | Local event tracking | ≥ 40%             |
| Feature Adoption                         | % of users who use analytics dashboard | Firebase Analytics   | ≥ 70%             |

### 4. Monetization Metrics

| Metric                          | Definition                                    | Measurement            | Target (Month 12)    |
| ------------------------------- | --------------------------------------------- | ---------------------- | -------------------- |
| Free → Premium Conversion Rate  | % of free users who subscribe                 | Backend analytics      | ≥ 3%                 |
| Monthly Recurring Revenue (MRR) | Sum of all active subscriptions               | Payment system         | ₦1.5M (Month 12)     |
| Annual Recurring Revenue (ARR)  | MRR × 12                                      | Financial reporting    | ₦50M (Month 24)      |
| Average Revenue Per User (ARPU) | Total revenue / total users                   | Financial reporting    | ₦500/year            |
| Customer Lifetime Value (LTV)   | ARPU × average subscription lifetime (months) | Financial modeling     | ≥ ₦3,000             |
| Churn Rate (Monthly)            | % of subscribers who cancel in a month        | Subscription analytics | ≤ 5%                 |
| LTV:CAC Ratio                   | LTV / Customer Acquisition Cost               | Financial modeling     | ≥ 3:1                |
| Exam Pack Revenue               | Revenue from one-time exam packs              | Payment system         | ₦500/month (Month 6) |

### 5. Quality Metrics

| Metric            | Definition                                                                | Measurement          | Target    |
| ----------------- | ------------------------------------------------------------------------- | -------------------- | --------- |
| Crash-Free Rate   | % of sessions without crashes                                             | Firebase Crashlytics | ≥ 99.5%   |
| ANR Rate          | % of sessions with Application Not Responding                             | Firebase Crashlytics | ≤ 0.5%    |
| App Store Rating  | Weighted average rating (Play + App Store)                                | Store consoles       | ≥ 4.5/5.0 |
| Bug Escape Rate   | Bugs found in production / (bugs found in production + bugs caught in QA) | Bug tracking         | ≤ 2%      |
| Question Accuracy | % of questions with verified correct answers                              | SME review process   | ≥ 99%     |
| Content Freshness | % of questions updated or reviewed in the last 12 months                  | Content audit        | ≥ 90%     |

### 6. Impact Metrics

| Metric                   | Definition                                     | Measurement               | Target                 |
| ------------------------ | ---------------------------------------------- | ------------------------- | ---------------------- |
| Score Improvement Rate   | % of users who report score improvement        | In-app survey (monthly)   | ≥ 70%                  |
| Average Score Increase   | Mean score improvement across active users     | Backend analytics         | ≥ 10%                  |
| Time to First Exam       | Time from install to first completed mock exam | Analytics event           | ≤ 1 hour               |
| NPS (Net Promoter Score) | User satisfaction score (-100 to +100)         | In-app survey (quarterly) | ≥ 50                   |
| Support Ticket Volume    | Number of support tickets per 1,000 users      | Support system tracking   | ≤ 10/1,000 users/month |

## Analytics Infrastructure

| Component              | Tool                                               | Purpose                                                  |
| ---------------------- | -------------------------------------------------- | -------------------------------------------------------- |
| Behavioral Analytics   | Firebase Analytics                                 | Track user flows, feature adoption, retention            |
| Crash Reporting        | Firebase Crashlytics                               | Monitor crashes and ANRs in production                   |
| Performance Monitoring | Firebase Performance Monitoring                    | Track app startup, screen loads, API latency             |
| Custom Analytics       | Backend analytics dashboard (Node.js + PostgreSQL) | Business-specific metrics (scores, streaks, conversions) |
| Attribution            | AppsFlyer or Branch                                | Track install attribution (organic vs paid)              |
| A/B Testing            | Firebase Remote Config + A/B Testing               | Test UI variants, feature flags, pricing                 |

## Reporting Cadence

| Report                    | Frequency | Audience                    |
| ------------------------- | --------- | --------------------------- |
| Daily Metrics             | Daily     | Product, Engineering        |
| Weekly KPI Dashboard      | Weekly    | Product, Management         |
| Monthly Business Review   | Monthly   | All stakeholders            |
| Quarterly Strategy Review | Quarterly | Executive team              |
| Annual Impact Report      | Annually  | All stakeholders, investors |

## Metric Definition Notes

- **Active User** = a device that opens the app and performs at least one screen render (not just a background launch).
- **Practice Test** = any test with ≥ 5 questions.
- **Mock Exam** = a full-length exam session matching an official exam structure.
- **Score Improvement** = self-reported in a post-survey; validated by comparing first and last mock exam scores with ≥ 10% difference.
