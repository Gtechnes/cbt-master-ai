# 12-NonFunctional-Requirements

## Performance Requirements

| ID           | Requirement         | Metric                                                    | Target                                     | Measurement Method              |
| ------------ | ------------------- | --------------------------------------------------------- | ------------------------------------------ | ------------------------------- |
| NFR-PERF-001 | App launch time     | Cold start (app killed → first frame rendered)            | ≤ 3 seconds on mid-range device            | XCTest / Android Profiler       |
| NFR-PERF-002 | Screen navigation   | Time to render first frame on navigation                  | ≤ 200 ms                                   | Fluttering frame timeline       |
| NFR-PERF-003 | Question load time  | Time from question request to full render                 | ≤ 1 second (cached), ≤ 3 seconds (network) | Instrumented traces             |
| NFR-PERF-004 | Test submission     | Time to process and display results after test submission | ≤ 3 seconds                                | Backend latency monitoring      |
| NFR-PERF-005 | Analytics dashboard | Load time for dashboard view                              | ≤ 2 seconds                                | A/B measurement                 |
| NFR-PERF-006 | Concurrent users    | System capacity for concurrent active sessions            | ≥ 10,000 concurrent                        | Load testing (k6 / Locust)      |
| NFR-PERF-007 | API response time   | P99 latency for REST API endpoints                        | ≤ 500 ms                                   | Backend monitoring (Prometheus) |
| NFR-PERF-008 | Database query      | P95 query execution time                                  | ≤ 100 ms                                   | Database profiler               |

## Scalability Requirements

| ID           | Requirement          | Metric                            | Target                                              |
| ------------ | -------------------- | --------------------------------- | --------------------------------------------------- |
| NFR-SCAL-001 | User growth          | Horizontal scaling capability     | Support 100,000 MAU with auto-scaling backend       |
| NFR-SCAL-002 | Question bank growth | Storage efficiency                | Support 100,000+ questions with < 50 ms retrieval   |
| NFR-SCAL-003 | Regional expansion   | Multi-region deployment readiness | Deploy to AWS West Africa (Lagos) region            |
| NFR-SCAL-004 | Offline content      | Local storage efficiency          | Compress question packs to ≤ 10 MB per exam subject |

## Security Requirements

| ID          | Requirement                | Description                                                                             | Implementation                                    |
| ----------- | -------------------------- | --------------------------------------------------------------------------------------- | ------------------------------------------------- |
| NFR-SEC-001 | Authentication Security    | All user authentication shall use Firebase Auth with email verification                 | Firebase Auth SDK                                 |
| NFR-SEC-002 | Data Encryption at Rest    | Local SQLite database storing questions and results shall be encrypted                  | SQLCipher for Flutter                             |
| NFR-SEC-003 | Data Encryption in Transit | All API communication shall use HTTPS with TLS 1.3                                      | HTTPS enforcement                                 |
| NFR-SEC-004 | JWT Token Security         | Access tokens shall have a 24-hour expiry; refresh tokens shall be rotated on use       | JWT with rotation                                 |
| NFR-SEC-005 | Input Validation           | All user inputs shall be validated and sanitized on both client and server              | Server-side validation, client-side validation    |
| NFR-SEC-006 | Rate Limiting              | API endpoints shall be rate-limited to prevent abuse (100 requests/min per user)        | Firebase Cloud Functions + rate limiting          |
| NFR-SEC-007 | Content Integrity          | Downloaded question packs shall be integrity-checked with SHA-256 checksum              | Checksum comparison on download complete          |
| NFR-SEC-008 | Data Privacy               | User data shall be handled in compliance with Nigeria Data Protection Regulation (NDPR) | Privacy policy, consent flows, data export/delete |
| NFR-SEC-009 | Admin Access Control       | Admin panel shall require 2FA and IP whitelisting                                       | MFA via TOTP, IP allowlist                        |
| NFR-SEC-010 | Penetration Testing        | Application shall undergo penetration testing before production launch                  | Third-party security audit                        |

## Usability Requirements

| ID           | Requirement                 | Metric                                                                        | Target                        |
| ------------ | --------------------------- | ----------------------------------------------------------------------------- | ----------------------------- |
| NFR-USAB-001 | Time to First Practice Test | Time from app install to completing first practice test                       | ≤ 3 minutes                   |
| NFR-USAB-002 | Accessibility               | Support for screen readers (TalkBack on Android, VoiceOver on iOS)            | WCAG 2.1 AA compliance        |
| NFR-USAB-003 | Touch Targets               | Interactive elements shall have minimum touch target of 48×48 dp              | Flutter Material 3 guidelines |
| NFR-USAB-004 | Font Size                   | Minimum font size of 14 sp; support system font size scaling                  | Flutter typography scale      |
| NFR-USAB-005 | Color Contrast              | Text-to-background contrast ratio ≥ 4.5:1                                     | WCAG 2.1 AA                   |
| NFR-USAB-006 | Orientation                 | Support both portrait and landscape; default portrait                         | Responsive layout             |
| NFR-USAB-007 | Error Recovery              | Users can undo accidental test submission with a 5-second confirmation window | Undo action pattern           |
| NFR-USAB-008 | Onboarding                  | First-time users complete onboarding in ≤ 60 seconds                          | 3-step onboarding wizard      |

## Reliability Requirements

| ID          | Requirement           | Metric                                                                                        | Target                                              |
| ----------- | --------------------- | --------------------------------------------------------------------------------------------- | --------------------------------------------------- |
| NFR-REL-001 | Crash-Free Rate       | Percentage of sessions without crashes                                                        | ≥ 99.5%                                             |
| NFR-REL-002 | App Uptime            | Backend service availability                                                                  | ≥ 99.9% (3 nines)                                   |
| NFR-REL-003 | Offline Functionality | Percentage of core features that work offline                                                 | 100% for practice mode; analytics partially offline |
| NFR-REL-004 | Data Loss             | Zero data loss for user test results                                                          | Local persistence + cloud sync both functional      |
| NFR-REL-005 | Graceful Degradation  | App functions with limited features when offline; never crashes due to network unavailability | Network-aware feature flags                         |

## Compatibility Requirements

| ID           | Requirement             | Metric                                                    | Target                                                        |
| ------------ | ----------------------- | --------------------------------------------------------- | ------------------------------------------------------------- |
| NFR-COMP-001 | Android Version         | Minimum Android API level                                 | API 24 (Android 7.0)                                          |
| NFR-COMP-002 | iOS Version             | Minimum iOS version                                       | iOS 14                                                        |
| NFR-COMP-003 | Screen Sizes            | Support for phones (4–7 inches) and tablets (7–13 inches) | Responsive layout with breakpoints                            |
| NFR-COMP-004 | RAM                     | Minimum device RAM                                        | 2 GB                                                          |
| NFR-COMP-005 | Storage                 | Minimum free storage for app                              | 150 MB initial install; 500 MB downloadable content           |
| NFR-COMP-006 | Devices Tested          | Physical device coverage                                  | At least 5 physical devices (3 Android, 2 iOS)                |
| NFR-COMP-007 | Flutter Version         | Flutter SDK version                                       | Stable channel, latest LTS release                            |
| NFR-COMP-008 | OS Feature Requirements | Required OS features                                      | Camera (for profile photo, optional), storage, network access |

## Internationalization (i18n) and Localization (l10n)

| ID           | Requirement               | Details                                                                                  |
| ------------ | ------------------------- | ---------------------------------------------------------------------------------------- |
| NFR-I18N-001 | English UI                | Primary interface language is English                                                    |
| NFR-I18N-002 | RTL Readiness             | UI architecture shall support right-to-left text direction for future language additions |
| NFR-I18N-003 | Localization Framework    | Use Flutter's `flutter_localizations` and `intl` packages for all user-facing strings    |
| NFR-I18N-004 | Date/Time Formatting      | Dates and times shall use Nigeria locale format (DD/MM/YYYY, 12-hour clock with AM/PM)   |
| NFR-I18N-005 | Yoruba/Hausa/Igbo Support | [Future] UI translation to Yoruba, Hausa, and Igbo languages                             |

## Maintainability Requirements

| ID            | Requirement           | Metric                                                                 | Target                                      |
| ------------- | --------------------- | ---------------------------------------------------------------------- | ------------------------------------------- |
| NFR-MAINT-001 | Code Coverage         | Unit + widget test coverage                                            | ≥ 80%                                       |
| NFR-MAINT-002 | Static Analysis       | Zero lint errors in CI pipeline                                        | `flutter analyze` passes                    |
| NFR-MAINT-003 | Documentation         | All public functions and classes shall have dartdoc comments           | CI check for missing dartdoc on public APIs |
| NFR-MAINT-004 | Dependency Management | All dependencies shall be reviewed for security and license compliance | `dart pub audit` in CI                      |
| NFR-MAINT-005 | Build Pipeline        | CI/CD pipeline for automated testing and deployment                    | GitHub Actions or Codemagic                 |

## Deployment Requirements

| ID             | Requirement   | Details                                                                             |
| -------------- | ------------- | ----------------------------------------------------------------------------------- |
| NFR-DEPLOY-001 | CI/CD         | Automated build, test, and deploy pipeline for both Android (APK/AAB) and iOS (IPA) |
| NFR-DEPLOY-002 | Versioning    | SemVer versioning (MAJOR.MINOR.PATCH) for each release                              |
| NFR-DEPLOY-003 | Rollback      | Ability to rollback to previous version within 1 hour of a failed release           |
| NFR-DEPLOY-004 | Staging       | Separate staging environment for pre-production testing                             |
| NFR-DEPLOY-005 | Release Notes | Every release shall include a changelog with user-facing release notes              |

## Legal & Compliance

| ID            | Requirement          | Details                                                                                                           |
| ------------- | -------------------- | ----------------------------------------------------------------------------------------------------------------- |
| NFR-Legal-001 | Privacy Policy       | App shall display a privacy policy on first launch and accessible from settings                                   |
| NFR-Legal-002 | Terms of Service     | App shall display Terms of Service during registration                                                            |
| NFR-Legal-003 | NDPR Compliance      | Compliance with Nigeria Data Protection Regulation 2023                                                           |
| NFR-Legal-004 | GDPR Readiness       | Architecture shall support GDPR requirements (right to erasure, data portability) in preparation for EU expansion |
| NFR-Legal-005 | COPPA Compliance     | App does not knowingly collect data from children under 13                                                        |
| NFR-Legal-006 | App Store Compliance | All app store guidelines are followed for both Google Play and Apple App Store                                    |
