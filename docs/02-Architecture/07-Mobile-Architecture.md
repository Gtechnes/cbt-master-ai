# 07-Mobile Architecture

## Overview

The Flutter mobile application follows Clean Architecture with Feature-First organization and Riverpod for state management. The app is structured as a collection of independent feature modules, each with its own layers (data, domain, presentation) and dependency injection setup.

---

## Architectural Pattern

### Clean Architecture Layers (Mobile)

```
┌─────────────────────────────────────────┐
│          Presentation Layer              │
│  (Screens, Widgets, Riverpod Providers)│
│  Depends on: Domain                     │
│  Depends on: Application Core           │
├─────────────────────────────────────────┤
│          Domain Layer                    │
│  (Entities, Repository Interfaces,      │
│   Use Cases, Value Objects)             │
│  Depends on: Nothing                    │
├─────────────────────────────────────────┤
│          Data Layer                      │
│  (Repository Implementations,           │
│   Remote Data Sources, Local Data       │
│   Sources, Models)                      │
│  Depends on: Domain (implements         │
│  repository interfaces)                 │
└─────────────────────────────────────────┘
```

### Dependency Direction Rule

> Source code dependencies must point only toward the center (Domain Layer). The Domain Layer has zero knowledge of Data Layer or Presentation Layer.

---

## Core Layer (Shared Cross-Cutting Concerns)

```
core/
├── network/
│   ├── api_client.dart              # Dio HTTP client factory with interceptors
│   ├── network_info.dart            # Connectivity detection (connectivity_plus)
│   ├── api_interceptor.dart         # Auth token injection, logging, retry logic
│   └── offline_queue.dart           # Queues requests when offline, syncs later
├── storage/
│   ├── database_helper.dart         # SQLCipher database initialization
│   └── secure_storage.dart          # Flutter secure storage for tokens
├── theme/
│   ├── app_theme.dart               # Material 3 theme definition
│   ├── app_colors.dart              # Color palette
│   └── app_typography.dart          # Typography scale
├── router/
│   └── app_router.dart              # go_router configuration with nested routes
└── utils/
    ├── constants.dart               # App constants (API base URL, keys)
    ├── validators.dart              # Input validation utilities
    └── formatters.dart              # Date, number, score formatters
```

---

## Feature Module Structure (Example: Questions Module)

```
features/questions/
├── data/
│   ├── datasources/
│   │   ├── questions_remote_datasource.dart
│   │   │   # Calls REST API via Dio (NestJS Backend)
│   │   │   # Returns raw JSON → maps to QuestionModel
│   │   │   # Handles network errors, retries, timeouts
│   │   └── questions_local_datasource.dart
│   │       # Reads/writes to SQLCipher database
│   │       # Implements offline data access
│   │       # Returns local QuestionModel or CachedQuestionEntity
│   ├── models/
│   │   └── question_model.dart
│   │       # Data Model: maps to/from JSON/DB rows
│   │       # Implements toEntity() → QuestionEntity
│   └── repositories/
│       └── questions_repository_impl.dart
│           # Implements QuestionsRepository interface
│           # Orchestrates remote + local data sources
│           # Caching logic, offline fallback
├── domain/
│   ├── entities/
│   │   └── question.dart
│   │       # Domain Entity: pure business object
│   │       # No framework imports (no Dio, no Prisma)
│   ├── repositories/
│   │   └── questions_repository.dart
│   │       # Repository Interface (abstract)
│   │       # Depends only on domain entities
│   └── usecases/
│       ├── get_questions_by_topic.dart
│       ├── submit_practice_test.dart
│       └── get_mock_exam.dart
├── presentation/
│   ├── providers/
│   │   ├── questions_provider.dart
│   │   │   # Riverpod FutureProvider/StateNotifierProvider
│   │   │   # Orchestrates use cases; exposes state to UI
│   │   ├── practice_test_provider.dart
│   │   └── question_navigator_provider.dart
│   ├── screens/
│   │   ├── subject_list_screen.dart
│   │   ├── topic_list_screen.dart
│   │   ├── question_screen.dart
│   │   ├── practice_test_screen.dart
│   │   ├── mock_exam_screen.dart
│   │   ├── results_screen.dart
│   │   └── offline_banner.dart
│   └── widgets/
│       ├── question_card.dart
│       ├── option_tile.dart
│       ├── timer_widget.dart
│       ├── progress_indicator.dart
│       └── result_chart_widget.dart
└── di/
    └── questions_injection.dart
        # get_it registrations for all dependency graph
```

---

## State Management (Riverpod v2)

### Provider Hierarchy

```
ProviderContainer
├── authProvider (StateNotifier<UserAuthState>)
│   ├── loginStateProvider (AsyncValue<User?>)
│   └── authStatusProvider (AuthStatus: authenticated/unauthenticated/loading)
│
├── questionsProvider (FutureProvider<List<Question>>)
│   ├── questionsBySubjectProvider (Family<Future<List<Question>>, Subject>)
│   ├── questionsByTopicProvider (Family<Future<List<Question>>, Topic>)
│   └── questionByIdProvider (FutureProvider<Question?>)
│
├── practiceProvider (StateNotifier<PracticeState>)
│   ├── currentQuestionProvider (StateProvider<int>)
│   ├── timerProvider (StateProvider<Duration>)
│   ├── selectedAnswersProvider (StateProvider<Map<int, int>>)
│   └── flaggedQuestionsProvider (StateProvider<Set<int>>)
│
├── analyticsProvider (FutureProvider<AnalyticsData>)
│   ├── scoreTrendProvider (FutureProvider<List<ScorePoint>>)
│   ├── subjectAccuracyProvider (FutureProvider<Map<Subject, double>>)
│   └── topicAccuracyProvider (Family<Future<double>, Topic>)
│
├── offlineProvider (StateNotifier<OfflineState>)
│   ├── downloadStatusProvider (AsyncValue<Map<String, DownloadStatus>>)
│   └── syncStatusProvider (StateProvider<SyncStatus>)
│
└── settingsProvider (StateNotifier<SettingsState>)
    ├── themeProvider (Provider<AppTheme>)
    ├── notificationSettingsProvider (StateProvider<NotificationSettings>)
    └── premiumStatusProvider (AsyncValue<PremiumStatus>)
```

### Riverpod + Clean Architecture Integration

```dart
// Domain: Use Case
class GetQuestionsByTopic {
  final QuestionsRepository _repository;
  GetQuestionsByTopic(this._repository);

  Future<List<Question>> call({
    required String subject,
    required String topic,
    int limit = 20,
  }) => _repository.getQuestionsBySubjectAndTopic(
    subject: subject,
    topic: topic,
    limit: limit,
  );
}

// Presentation: Provider
final questionsByTopicProvider = FutureProvider.family<
  List<QuestionEntity>, (String subject, String topic)
>((ref, subject, topic) async {
  // Repository is injected via get_it and overridden in tests
  final repository = ref.read(questionsRepositoryProvider);
  final useCase = GetQuestionsByTopic(repository);
  return useCase(subject: subject, topic: topic);
});
```

---

## Navigation Architecture (go_router)

### Route Structure (Feature-First)

```dart
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // Auth Flow
    GoRoute(
      path: '/',
      builder: (context, state) => SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => RegisterScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => OnboardingScreen(),
    ),

    // Authenticated Tab Navigator
    ShellRoute(
      builder: (context, state, child) => MainNavigationShell(child: child),
      routes: [
        AuthRoute(
          // All routes below require authentication
          routes: [
            GoRoute(
              path: '/practice',
              builder: (context, state) => PracticeHomeScreen(),
              routes: [
                GoRoute(
                  path: 'subjects',
                  builder: (context, state) => SubjectListScreen(),
                ),
                GoRoute(
                  path: 'subjects/:subject/topics',
                  builder: (context, state) => TopicListScreen(),
                ),
                GoRoute(
                  path: 'subjects/:subject/topics/:topic',
                  builder: (context, state) => QuestionListScreen(),
                ),
                GoRoute(
                  path: 'practice-test',
                  builder: (context, state) => PracticeTestScreen(),
                ),
                GoRoute(
                  path: 'mock-exam',
                  builder: (context, state) => MockExamScreen(),
                ),
                GoRoute(
                  path: 'results/:attemptId',
                  builder: (context, state) => ResultsScreen(),
                ),
              ],
            ),
            GoRoute(
              path: '/analytics',
              builder: (context, state) => AnalyticsDashboard(),
            ),
            GoRoute(
              path: '/offline',
              builder: (context, state) => OfflineDownloadScreen(),
            ),
            GoRoute(
              path: '/settings',
              builder: (context, state) => SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
```

### Deep Linking

Deep links from push notifications, WhatsApp shares, or web URLs are handled by go_router:

```
cbtmasterai://practice/subjects/mathematics
cbtmasterai://mock-exam/jamb-utme-2024
cbtmasterai://analytics
cbtmasterai://download-complete/pack-id
```

---

## Network Layer Architecture

### Dio Interceptors

```
Request → AuthInterceptor → LoggingInterceptor → RetryInterceptor → Dio.send()
                              │                      │
                              ▼                      ▼
                          Adds: "Authorization: Bearer <token>"  Retries: 2 attempts
                                                                Backoff strategy: Exponential
                                                                Condition: 401, 429, 5xx only
```

### Offline Queue

When the device is offline, requests that cannot be fulfilled locally are queued:

```
Queue Entry Structure:
{
  id: UUID,
  method: 'POST',
  url: '/api/v1/practice/submit',
  body: { attempt_data: {...} },
  createdAt: ISO8601 timestamp,
  retryCount: 0,
  maxRetries: 5,
}
```

Sync Process (background):

1. `ConnectivityObserver` detects network restoration.
2. `OfflineSyncEngine` picks all `pending_sync=true` entries.
3. Each entry is retried with exponential backoff (1s, 2s, 4s, 8s, 16s).
4. On success (2xx), entry status → `synced`.
5. On all retries exhausted, entry remains `failed` with error logged.
6. User is notified of any sync failures.

---

## Database (SQLCipher) Schema

```sql
-- Downloaded content tracking
CREATE TABLE downloaded_packages (
  id TEXT PRIMARY KEY,
  subject TEXT NOT NULL,
  topic TEXT NOT NULL,
  question_count INTEGER NOT NULL,
  file_path TEXT NOT NULL,
  downloaded_at INTEGER NOT NULL,  -- Unix timestamp
  total_size_bytes INTEGER NOT NULL
);

-- Local question cache
CREATE TABLE local_questions (
  id TEXT PRIMARY KEY,
  subject TEXT NOT NULL,
  topic TEXT NOT NULL,
  difficulty TEXT NOT NULL,
  question_text TEXT NOT NULL,
  options_json TEXT NOT NULL,  -- JSONB array
  correct_index INTEGER NOT NULL,
  explanation TEXT,
  source TEXT,
  downloaded_at INTEGER NOT NULL
);

-- Offline exam attempts
CREATE TABLE local_exam_attempts (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  subject TEXT NOT NULL,
  topic TEXT NOT NULL,
  mode TEXT NOT NULL,  -- 'practice' or 'mock'
  score INTEGER NOT NULL,
  accuracy_pct REAL NOT NULL,
  time_spent_seconds INTEGER NOT NULL,
  started_at INTEGER NOT NULL,
  completed_at INTEGER NOT NULL,
  pending_sync BOOLEAN NOT NULL DEFAULT 1
);

-- Local answer records
CREATE TABLE local_question_answers (
  id TEXT PRIMARY KEY,
  attempt_id TEXT NOT NULL,
  question_id TEXT NOT NULL,
  selected_option_index INTEGER NOT NULL,
  is_correct BOOLEAN NOT NULL,
  time_spent_ms INTEGER NOT NULL,
  FOREIGN KEY (attempt_id) REFERENCES local_exam_attempts(id)
);

-- Pending sync queue
CREATE TABLE pending_sync_queue (
  id TEXT PRIMARY KEY,
  entity_type TEXT NOT NULL,  -- 'exam_attempt', 'analytics_event'
  entity_data TEXT NOT NULL,  -- JSON string
  created_at INTEGER NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'queued',  -- queued | syncing | synced | failed
  retry_count INTEGER NOT NULL DEFAULT 0,
  last_error TEXT
);
```

---

## Testing Architecture

### Test Layers

| Layer             | Approach                                 | Tools                                |                Coverage Target                 |
| ----------------- | ---------------------------------------- | ------------------------------------ | :--------------------------------------------: |
| Unit Tests        | Pure Dart tests; no Flutter dependency   | `flutter_test`, `mockito`            |                     ≥ 80%                      |
| Widget Tests      | Test UI rendering with mock providers    | `flutter_test`, `widget_tester`      |                     ≥ 70%                      |
| Integration Tests | End-to-end user flows on device/emulator | `integration_test`, `flutter_driver` | Key flows (login, practice test, offline sync) |
| Repository Tests  | Mock data sources, test repository logic | `mockito`, `bloc_test` pattern       |                     ≥ 85%                      |
| Use Case Tests    | Mock repositories, test business logic   | `flutter_test`                       |                      100%                      |

### Repository Pattern (Testability)

```dart
// Repository interface — pure Dart, testable
abstract class QuestionsRepository {
  Future<List<Question>> getQuestionsByTopic({
    required String subject;
    required String topic;
    required int limit;
  });
}

// Unit test — mock repository
test('GetQuestionsByTopic returns questions', () async {
  final mockRepo = MockQuestionsRepository();
  when(mockRepo.getQuestionsByTopic(any(
    subject: 'math', topic: 'algebra', limit: 20,
  )))
    .thenAnswer((_) async => [Question(...), Question(...)]);

  final useCase = GetQuestionsByTopic(mockRepo);
  final result = await useCase(subject: 'math', topic: 'algebra', limit: 20);

  expect(result.length, 2);
});
```

---

## Mobile CI/CD Pipeline

```
  Push to main branch → GitHub Actions → ┐
                                          │
                          ┌───────────────┼────────────────┐
                          ▼               ▼                ▼
                    flutter analyze   flutter test    flutter build
                                                          (android/ios)
                          │               │                │
                          ▼               ▼                ▼
                    Lint check    Unit + Widget    APK/AAB + IPA
                                   Tests            generation
                                                    │
                                                    ▼
                                              Upload to
                                              Firebase App Distribution
                                              (beta channel)
                                                    │
                                                    ▼
                                              Manual QA review
                                                    │
                                                    ▼
                                              Promote to
                                              production release
                                              (Google Play/App Store)
```
