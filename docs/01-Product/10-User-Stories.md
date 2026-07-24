# 10-User-Stories

## User Story Format

```
As a [persona],
I want to [action],
so that [benefit].

Acceptance Criteria:
1. [Criterion]
2. [Criterion]
...

Story Points (Est): [X]
Priority: [High / Medium / Low]
Version: [MVP / v1.1 / v1.5 / v2.0]
```

---

## Authentication & Onboarding

### US-001: User Registration

> As a new user, I want to register with my email and password so that I can create a personalized account to track my progress.

**Acceptance Criteria:**

1. User can register with email and password (minimum 8 characters, at least one uppercase, one lowercase, one digit).
2. Email is validated via verification link sent to the provided email address.
3. Upon successful registration, user is redirected to the onboarding screen.
4. Error messages are displayed inline for invalid inputs (email format, password strength, duplicate email).
5. Registration is successful within 3 seconds on a stable connection.
6. User cannot take a practice test before completing onboarding.

**Story Points (Est):** 8  
**Priority:** High  
**Version:** MVP

---

### US-002: User Login

> As a registered user, I want to log in with my email and password so that I can access my account and continue my preparation.

**Acceptance Criteria:**

1. User can log in with registered email and password.
2. JWT-based session management with token refresh.
3. "Remember me" option persists session for 30 days.
4. Invalid credentials display a clear error message without revealing which field is incorrect.
5. Account lockout after 5 consecutive failed attempts (15-minute cooldown).
6. Login works offline (cached session) with graceful handling when token expires.

**Story Points (Est):** 5  
**Priority:** High  
**Version:** MVP

---

### US-003: Social Login (Google)

> As a user, I want to log in with my Google account so that I can register quickly without remembering another password.

**Acceptance Criteria:**

1. Google Sign-In OAuth 2.0 flow is available on the login screen.
2. User's Google profile name and email are used to pre-fill registration.
3. Account linking: if a user with the same email exists, prompt to link accounts.
4. Google Sign-In works on both Android and iOS.
5. Fallback to email/password login is available if Google Sign-In fails.

**Story Points (Est):** 5  
**Priority:** Medium  
**Version:** v1.1

---

## Question Bank & Practice Mode

### US-004: Browse Questions by Subject and Topic

> As a user, I want to browse JAMB past questions organized by subject and topic so that I can focus my practice on areas I need to improve.

**Acceptance Criteria:**

1. Subjects are listed on the main practice screen (Mathematics, English Language, Physics, Chemistry, Biology, CRS/Islamic Studies).
2. Expanding a subject reveals its constituent topics (e.g., Mathematics → Algebra, Geometry, Trigonometry).
3. Selecting a topic displays a paginated list of available questions (20 per page).
4. Each question shows the question text, options (A–D), and a "Start" button.
5. Questions are marked as "Completed" if the user has attempted them.
6. The UI is responsive and performs smoothly on devices with 2GB RAM.

**Story Points (Est):** 13  
**Priority:** High  
**Version:** MVP

---

### US-005: Take a Practice Test (Timed)

> As a user, I want to start a timed practice test with a set number of questions so that I can simulate the real exam experience.

**Acceptance Criteria:**

1. User can start a practice test for any subject or topic.
2. Test configuration allows users to select: number of questions (10–100), time limit per question (30s–3min), or no time limit.
3. A countdown timer is displayed prominently during the test.
4. Questions are presented one at a time with all four options displayed.
5. User can navigate between questions (flag for review, mark as answered).
6. Once all questions are answered or time expires, results are displayed immediately.
7. Results show: total score, correct/incorrect count, time taken, and per-question review with correct answers.
8. Test progress is saved if the user exits mid-test; can resume from the last unanswered question.

**Story Points (Est):** 21  
**Priority:** High  
**Version:** MVP

---

### US-006: Take Full-Length JAMB Mock Exam

> As a user, I want to take a full-length JAMB UTME mock exam so that I can experience the actual exam format and time pressure.

**Acceptance Criteria:**

1. Mock exam replicates JAMB UTME structure: 180 questions, total duration of 2 hours.
2. Sections follow JAMB paper structure (English + one from each of other subjects).
3. Timer counts down from 2 hours with visual warning at 15 minutes remaining.
4. User cannot revisit questions after the time expires.
5. Results are computed automatically and displayed with section-by-section breakdown.
6. Mock exam results are saved to the user's history and reflected in analytics.
7. Mock exam can only be started if the device has sufficient battery charge (>20%).

**Story Points (Est):** 13  
**Priority:** High  
**Version:** MVP

---

### US-007: View Answer Explanations

> As a user, I want to see explanations for each question after submitting my answers so that I can learn from my mistakes.

**Acceptance Criteria:**

1. After test submission, each question shows the user's selected answer and the correct answer.
2. Incorrect answers are highlighted in red; correct answers in green.
3. For each question, an explanation is displayed (sourced from the question content metadata).
4. If no explanation exists for a question, a placeholder message shows: "No explanation available yet."
5. User can toggle between "Review All" and "Review Incorrect Only" views.
6. Explanations load within 1 second of the results screen rendering.

**Story Points (Est):** 5  
**Priority:** Medium  
**Version:** MVP

---

## Analytics & Performance Tracking

### US-008: View Performance Dashboard

> As a user, I want to view a performance dashboard that shows my scores, accuracy, and progress over time so that I can understand my strengths and weaknesses.

**Acceptance Criteria:**

1. Dashboard displays: overall score trend (line chart, last 30 days), subject-wise accuracy (bar chart), and daily practice streak.
2. Each subject shows: total questions attempted, correct count, accuracy percentage, average time per question.
3. Weak areas are highlighted with a visual indicator (e.g., red ring on subject icon).
4. Dashboard data is cached and displayable offline; latest data is synced when online.
5. Dashboard loads within 2 seconds on a 3G connection.
6. Chart interactions (tap for details, pinch to zoom) work fluidly.
7. Data is preserved across app reinstalls (synced from cloud).

**Story Points (Est):** 13  
**Priority:** High  
**Version:** MVP

---

### US-009: Track Topic-Level Accuracy

> As a user, I want to see my accuracy for individual topics within each subject so that I can pinpoint exact areas I need to study.

**Acceptance Criteria:**

1. From the subject view, drilling down into a topic shows accuracy over time.
2. Topics with < 50% accuracy are flagged as "Needs Attention."
3. Topic accuracy is calculated as: (correct answers / total attempted) × 100, for attempted questions only.
4. Historical accuracy data is displayed as a sparkline or mini-chart per topic.
5. User can tap on any topic to start a practice session for that topic directly.

**Story Points (Est):** 8  
**Priority:** High  
**Version:** MVP

---

### US-010: View Performance Comparison Over Time

> As a user, I want to compare my performance across different time periods so that I can see if my preparation is improving.

**Acceptance Criteria:**

1. Users can select time ranges: Last 7 days, Last 30 days, Last 90 days, All time.
2. Comparison view shows overlapping score lines or bar groups for the selected periods.
3. A summary shows: improvement/decline percentage, number of tests taken, average score change per test.
4. Time range selector is consistently placed and accessible from the dashboard.
5. Comparison data is computed client-side from locally stored results (offline-capable).

**Story Points (Est):** 5  
**Priority:** Medium  
**Version:** v1.1

---

## Offline & Content Management

### US-011: Download Question Packs for Offline Use

> As a user, I want to download question packs while on WiFi so that I can practice offline without using mobile data.

**Acceptance Criteria:**

1. Download button on each subject/topic screen initiates a compressed content download.
2. Download progress is shown with percentage and estimated time remaining.
3. Downloaded packs are accessible from the "My Downloads" section.
4. Users can delete downloaded packs to free device storage.
5. Total downloaded content is displayed with device storage remaining.
6. Maximum 3 downloads concurrently; queue is managed with priority (user-initiated first).
7. Downloaded packs use local encrypted SQLite storage.
8. App prompts user when storage falls below 100 MB free space.

**Story Points (Est):** 13  
**Priority:** High  
**Version:** MVP

---

### US-012: Practice Offline

> As a user, I want to practice and take tests offline so that my preparation is not dependent on internet connectivity.

**Acceptance Criteria:**

1. All downloaded content (questions, explanations) is accessible without internet.
2. Practice tests can be started and completed offline.
3. Test results are stored locally and synced to the server when connectivity is restored.
4. Offline mode is clearly indicated in the UI (e.g., banner "You are offline").
5. Syncing uses a conflict-free strategy (server-wins for account data; client-wins for test results with timestamps).
6. No functionality is blocked because of offline status; only real-time features (leaderboards, chat) are unavailable.

**Story Points (Est):** 13  
**Priority:** High  
**Version:** MVP

---

## Notifications

### US-013: Daily Practice Reminder

> As a user, I want to receive a daily reminder to practice so that I maintain a consistent study habit.

**Acceptance Criteria:**

1. Push notification is sent once daily at a user-configurable time (default: 8:00 PM).
2. Notification content includes: daily streak count, suggested subject based on weak areas, and a deep link to open the app.
3. User can dismiss the notification or snooze for 1 hour.
4. Tapping the notification opens the app directly to the suggested practice screen.
5. Users can configure notification frequency (Daily / Every Other Day / Weekly) in settings.
6. No notifications are sent between 10:00 PM and 6:00 AM local time.
7. iOS and Android notification permission flows follow platform guidelines.

**Story Points (Est):** 5  
**Priority:** Medium  
**Version:** MVP

---

### US-014: Achievement & Milestone Notifications

> As a user, I want to receive notifications when I achieve milestones so that I feel motivated to continue using the app.

**Acceptance Criteria:**

1. Milestones tracked: 7-day streak, 30-day streak, first mock exam, 100 questions answered in a subject, accuracy > 80% in a topic.
2. Notification is sent immediately upon milestone achievement.
3. Notifications include an achievement badge icon and congratulatory message.
4. Achievement badges are displayed in the user profile.
5. Users can view all earned and locked achievements in a dedicated section.
6. No more than 3 achievement notifications per 24-hour period.

**Story Points (Est):** 8  
**Priority:** Medium  
**Version:** v1.1

---

## Admin & Content Management

### US-015: Admin Upload Questions

> As an admin, I want to upload new questions with metadata (subject, topic, difficulty, explanation) so that the question bank grows and stays current.

**Acceptance Criteria:**

1. Admin panel accessible via secure web dashboard (not in the Flutter app).
2. Admin can bulk upload questions via CSV or Excel file with predefined column mappings.
3. Each question requires: question text, 4 options (A–D), correct answer, subject, topic, difficulty level, and explanation.
4. Questions are validated on upload: no missing fields, correct option count, valid subject/topic references.
5. Invalid rows in a bulk upload are reported with line numbers and error descriptions.
6. Admin can set a publish date; questions are not visible to users before this date.
7. Admin can edit, deactivate, or delete individual questions.
8. Duplicate question detection: similar questions flagged for review during upload.

**Story Points (Est):** 13  
**Priority:** High  
**Version:** MVP

---

### US-016: Admin Review and Publish Questions

> As an admin, I want to review and publish questions in a workflow so that question quality is maintained before content reaches users.

**Acceptance Criteria:**

1. Questions default to "Draft" status after upload.
2. Admin assigns a question to a subject matter expert (SME) for review.
3. SME can "Approve" or "Reject" with a reason.
4. Rejected questions return to the admin with the rejection reason.
5. Approved questions move to "Queued for Publish" and are automatically published on the scheduled date.
6. Admin can override the workflow and publish directly.
7. All status changes are logged with timestamps and actor information.
8. Dashboard shows counts of questions by status (Draft, Under Review, Approved, Published, Rejected).

**Story Points (Est):** 8  
**Priority:** High  
**Version:** MVP

---

## Study Planner (AI Feature)

### US-017: Generate Personalized Study Plan

> As a user preparing for JAMB, I want the app to generate a personalized study plan based on my performance so that I can study efficiently with a clear focus.

**Acceptance Criteria:**

1. User can request a study plan from the dashboard (Button: "Create Study Plan").
2. The plan covers the next 14 days with daily study targets (subject + topic combinations).
3. Study targets are weighted by the user's weakest areas (lowest accuracy) and the exam's subject weighting.
4. Each daily goal includes: estimated time (15–45 min), subject, topic, and number of questions.
5. Users can accept the plan, modify daily targets, or dismiss it.
6. Completed days are marked with a checkmark; missed days show "Catch Up" suggestion.
7. Plan resets or can be regenerated at any time.
8. Plan generation completes within 3 seconds.

**Story Points (Est):** 21  
**Priority:** High  
**Version:** v1.5 (AI Phase)

---

## Premium Features

### US-018: Unlock Unlimited Practice (Premium)

> As a premium subscriber, I want unlimited access to all practice tests, analytics, and AI features without restriction so that I can prepare without limits.

**Acceptance Criteria:**

1. Premium subscribers can take unlimited practice tests and mock exams.
2. Premium subscribers have access to AI-driven question recommendations.
3. Premium subscribers can create and save custom study plans.
4. Premium subscribers can download unlimited question packs.
5. UI clearly indicates which features are premium-locked for free-tier users.
6. Subscription status is verified on each app launch (online) and cached for offline use.
7. Premium users can restore purchases on a new device.
8. Premium features are clearly documented in an in-app "Premium vs Free" comparison screen.

**Story Points (Est):** 13  
**Priority:** Medium  
**Version:** v1.1 (Monetization)

---

## Community & Social

### US-019: Share Test Results

> As a user, I want to share my test results and achievements on WhatsApp and social media so that I can motivate others and build study accountability.

**Acceptance Criteria:**

1. Results can be shared as an image card with: score, subject, date, and app branding.
2. Share via WhatsApp, Twitter/X, Facebook, and device share sheet.
3. Share card is visually appealing with a color-coded performance indicator (green ≥ 70%, yellow 50–69%, red < 50%).
4. Shared image includes a deep link that opens the app on the receiver's device.
5. User can preview the share card before sharing.
6. No personal identifiable information is shared without explicit user consent.

**Story Points (Est):** 5  
**Priority:** Low  
**Version:** v1.1

---

### US-020: Study Group Creation

> As a user, I want to create a study group and invite friends so that we can prepare together and share resources.

**Acceptance Criteria:**

1. User can create a study group with a name and invite code.
2. Group invite link can be shared via WhatsApp, SMS, or any messaging app.
3. Group members can see each other's activity (optional, with privacy controls).
4. Group owner can assign practice tasks to all members.
5. Group has a shared chat (in-app, local-only for MVP).
6. Maximum 50 members per group.
7. User can leave a group and group owner can transfer ownership.

**Story Points (Est):** 21  
**Priority:** Low  
**Version:** v2.0
