# 11-Offline Architecture

## Overview

CBT Master AI is designed as an offline-first application. Every user-facing feature must work without connectivity, with sync as an enhancement rather than a requirement. This document details the offline strategy, sync protocol, conflict resolution, and local storage design for the Flutter mobile application.

---

## Offline-First Design Principles

1. **Local-First** — All user data is written to the local SQLCipher database first. The server is a synchronization target, not the source of truth for user actions.
2. **Graceful Degradation** — When offline, the app disables only features that absolutely require connectivity (e.g., real-time competitive features, payment processing). Core features (question practice, test taking, analytics viewing of cached data) remain fully functional.
3. **Background Sync** — Synchronization happens transparently in the background when connectivity is restored. The user does not need to manually trigger sync operations.
4. **Conflict Resolution by Default** — Every data operation has a predefined conflict resolution strategy. Conflicts are resolved automatically using deterministic rules, not by prompting the user.

---

## Offline Storage Architecture

### Local Database (SQLCipher)

The Flutter app uses SQLCipher (encrypted SQLite) as the local database. The schema is a superset of the server PostgreSQL schema, with additional fields for sync tracking:

```sql
-- Local question cache (downloaded for offline use)
CREATE TABLE local_questions (
  id TEXT PRIMARY KEY,
  subject TEXT NOT NULL,
  topic TEXT NOT NULL,
  difficulty TEXT NOT NULL,
  question_text TEXT NOT NULL,
  options_json TEXT NOT NULL,
  correct_option_index INTEGER NOT NULL,
  explanation TEXT,
  source TEXT,
  downloaded_at INTEGER NOT NULL
);

-- Local exam attempts (taken offline)
CREATE TABLE local_exam_attempts (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  subject TEXT NOT NULL,
  topic TEXT NOT NULL,
  mode TEXT NOT NULL,
  score INTEGER NOT NULL,
  accuracy_pct REAL NOT NULL,
  time_spent_seconds INTEGER NOT NULL,
  started_at INTEGER NOT NULL,
  completed_at INTEGER NOT NULL,
  pending_sync BOOLEAN NOT NULL DEFAULT 1,
  local_version INTEGER NOT NULL DEFAULT 1,
  client_timestamp INTEGER NOT NULL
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
  entity_type TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  entity_data TEXT NOT NULL,
  operation_type TEXT NOT NULL,  -- 'create', 'update', 'delete'
  created_at INTEGER NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'queued',  -- queued | syncing | synced | failed
  retry_count INTEGER NOT NULL DEFAULT 0,
  last_error TEXT
);

-- Downloaded content metadata
CREATE TABLE downloaded_packages (
  id TEXT PRIMARY KEY,
  subject TEXT NOT NULL,
  topic TEXT NOT NULL,
  question_count INTEGER NOT NULL,
  file_path TEXT NOT NULL,
  downloaded_at INTEGER NOT NULL,
  total_size_bytes INTEGER NOT NULL,
  server_version INTEGER NOT NULL DEFAULT 1
);

-- Sync cursor (tracks last successful sync point)
CREATE TABLE sync_state (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL,
  updated_at INTEGER NOT NULL
);
```

### Offline Content Downloads

Users can download question packs for specific subjects/topics for offline use:

```
User Action: Tap "Download for Offline" on a topic
  │
  ▼
Flutter → GET /api/v1/questions/download?subject=math&topic=algebra
  │
  ▼
NestJS Backend → Validates request, checks user entitlement
  │
  ▼
Backend → Queries PostgreSQL for published questions matching filters
  │
  ▼
Backend → Returns compressed JSON payload (questions + options + explanations)
  │
  ▼
Flutter → Decrypts response, writes to SQLCipher local_questions table
  │
  ▼
Flutter → Updates downloaded_packages metadata
  │
  ▼
Flutter → Shows "Ready for offline use" badge
```

---

## Sync Protocol

### Sync Manager

The `SyncManager` is a Dart service that orchestrates all offline synchronization:

```dart
class SyncManager {
  final NetworkInfo _networkInfo;
  final SyncQueueRepository _syncQueue;
  final ApiClient _apiClient;
  final Database _localDb;

  /// Start sync process when connectivity is restored
  Future<void> startSync() async {
    if (!await _networkInfo.isConnected) return;

    await _syncPendingQuestions();
    await _syncExamAttempts();
    await _syncAnalyticsEvents();
    await _downloadUpdatedQuestions();

    // Update sync cursor
    await _localDb.upsertSyncState(
      key: 'last_sync_at',
      value: DateTime.now().toIso8601String(),
    );
  }

  Future<void> _syncPendingQuestions() async {
    final pending = await _syncQueue.getByStatus('queued');
    for (final operation in pending) {
      await _processOperation(operation);
    }
  }

  Future<void> _processOperation(SyncOperation op) async {
    await _syncQueue.updateStatus(op.id, 'syncing');
    try {
      switch (op.operationType) {
        case 'create':
          await _apiClient.post('/api/v1/practice/submit', op.entityData);
          break;
        case 'update':
          await _apiClient.patch('/api/v1/practice/attempts/${op.entityId}', op.entityData);
          break;
        case 'delete':
          await _apiClient.delete('/api/v1/practice/attempts/${op.entityId}');
          break;
      }
      await _syncQueue.updateStatus(op.id, 'synced');
      await _localDb.markLocalAttemptAsSynced(op.entityId);
    } catch (e) {
      final retries = op.retryCount + 1;
      if (retries >= 5) {
        await _syncQueue.updateStatus(op.id, 'failed', error: e.toString());
      } else {
        await _syncQueue.incrementRetry(op.id);
      }
    }
  }
}
```

### Sync Triggers

| Trigger                 | Condition                                               | Sync Scope                                       |
| ----------------------- | ------------------------------------------------------- | ------------------------------------------------ |
| **Connectivity change** | `connectivity_plus` detects network restoration         | Full sync (pending operations + content updates) |
| **App foreground**      | User opens the app after it was in background           | Incremental sync (only unsynced operations)      |
| **Manual sync**         | User pulls down on dashboard or taps "Sync Now" button  | Full sync with progress indicator                |
| **Scheduled**           | Every 30 minutes while app is in foreground (if online) | Incremental sync                                 |
| **Test submission**     | User completes a practice test (even offline)           | Queues result for sync when online               |

---

## Conflict Resolution

### Conflict Detection

Conflicts occur when the same data entity has been modified both on the client (offline) and on the server (by another client or admin action). Conflicts are detected using a **last-write-wins with vector clock** approach.

Each entity carries two timestamps:

- `client_timestamp` — Set by the local device at the time of modification.
- `server_timestamp` — Set by the server at the time of acknowledgment.

```dart
ConflictResolution {
  /// Compare client and server timestamps for a conflicted entity
  ConflictResolution resolve({
    required int clientTimestamp,
    required int serverTimestamp,
    required String entityType,
  }) {
    // Test results: client wins (user's experience should not be overwritten)
    if (entityType == 'exam_attempt') {
      return ConflictResolution.clientWins;
    }

    // User profile/account data: server wins (authoritative source)
    if (entityType == 'user_profile') {
      return ConflictResolution.serverWins;
    }

    // Analytics events: merge (both client and server events are kept)
    if (entityType == 'analytics_event') {
      return ConflictResolution.merge;
    }

    // Content (questions): server wins (admin owns content)
    if (entityType == 'question') {
      return ConflictResolution.serverWins;
    }

    // Default: last-write-wins (compare timestamps)
    return clientTimestamp > serverTimestamp
        ? ConflictResolution.clientWins
        : ConflictResolution.serverWins;
  }
}
```

### Conflict Resolution Strategies

| Entity Type           | Strategy    | Rationale                                                                          |
| --------------------- | ----------- | ---------------------------------------------------------------------------------- |
| `exam_attempt`        | Client wins | The user's test-taking experience is authoritative; no admin interference intended |
| `user_profile`        | Server wins | Account data (email, name, subscription) is managed server-side                    |
| `analytics_event`     | Merge       | Both client and server events are appended; no overwrite                           |
| `question_content`    | Server wins | Administrators own content; client never modifies questions                        |
| `downloaded_packages` | Server wins | Content version is controlled by admin publishing                                  |
| `settings`            | Client wins | User preferences (theme, notification settings) are personal                       |

---

## Offline UX Patterns

### Offline Indicator

The app displays a persistent but unobtrusive offline indicator:

```
┌─────────────────────────────────────┐
│ ☁️ Offline    [Sync pending: 3]    │  ← Banner at top
│────────────────────────────────────│
│                                     │
│  📚 Practice                       │
│  ├─ Mathematics (120 Qs downloaded) │
│  ├─ English Language (85 Qs)        │
│  └─ Physics (0 Qs — go online)     │  ← Grayed out if not downloaded
│                                     │
│  📊 Analytics (cached)              │  ← Works with cached data
│  ⚙️ Settings                        │  ← Always available
│                                     │
└─────────────────────────────────────┘
```

### Sync Status Badge

| Badge                      | Meaning                                                |
| -------------------------- | ------------------------------------------------------ |
| 🟢 `Synced`                | All local changes have been acknowledged by the server |
| 🟡 `Syncing...`            | A background sync is in progress                       |
| 🔴 `2 pending`             | Two operations are queued for sync                     |
| 🔵 `Downloaded`            | Content is available offline                           |
| ⚫ `Not available offline` | Content has not been downloaded for offline use        |

### Graceful Offline Handling in Practice Flow

```
User opens Practice Test:
  │
  ├── Online ──▶ Fetch questions from server → Cache locally → Start test
  │
  └── Offline ──▶ Check local SQLCipher for downloaded questions
                   │
                   ├── Questions found ──▶ Proceed normally
                   │                         (all answers saved locally)
                   │                         (score calculated locally)
                   │                         (results displayed immediately)
                   │
                   └── Questions not downloaded ──▶ Show "Download required" screen
                                                     with download button
```

---

## Offline Data Storage Limits

| Constraint                    | Value   | Rationale                                        |
| ----------------------------- | ------- | ------------------------------------------------ |
| Max local storage per subject | 50 MB   | Prevents filling device storage on budget phones |
| Max concurrent downloads      | 3       | Limits network contention on mobile data         |
| Download retry attempts       | 3       | Transient network failures are common on mobile  |
| Local DB max size             | 500 MB  | SQLCipher performance degrades beyond this       |
| Sync queue max entries        | 1,000   | Prevents unbounded queue growth                  |
| Pending sync max age          | 30 days | Old unsynced data is purged automatically        |

---

## Mobile Sync State Machine

```
┌───────────┐     Network detected      ┌───────────┐
│  Offline  │ ─────────────────────────▶ │  Syncing  │
│  (Idle)   │                           │  (Active)  │
└─────┬─────┘                           └─────┬─────┘
      │                                       │
      │  App enters background                │  All ops synced
      │                                       │  or max retries
      ▼                                       ▼
┌───────────┐                          ┌───────────┐
│  Offline  │ ◀───────────────────────│  Sync     │
│  (Paused) │     App backgrounded     │  Complete │
└───────────┘                          └─────┬─────┘
                                            │
                                            │  Failed ops remain queued
                                            ▼
                                      ┌───────────┐
                                      │  Offline  │
                                      │  (Pending)│
                                      └───────────┘
```

---

## Security Considerations (Offline)

1. **SQLCipher Encryption** — All local data is encrypted with AES-256. The encryption key is derived from the device hardware key + user credentials, ensuring that even a rooted device cannot access the database without the user's credentials.
2. **Secure Token Storage** — JWT tokens and refresh tokens are stored in Flutter secure storage (Android Keystore / iOS Keychain).
3. **No Sensitive Data in Logs** — Sync operations do not log question content or user answers in plaintext.
4. **Sync Integrity** — Each sync operation includes a HMAC signature to prevent tampering with the sync payload during transmission.
5. **Remote Wipe** — On admin action (account deletion, security breach), the server can push a "remote wipe" command that deletes all local data via FCM message.

---

## Cross-Reference

| Document    | Section                                      | Reference                                           |
| ----------- | -------------------------------------------- | --------------------------------------------------- |
| ADR-011     | SQLCipher for Encrypted Local Storage        | `docs/02-Architecture/02-Architecture-Decisions.md` |
| Data Flow 5 | Offline Sync (Test Results Upload)           | `docs/02-Architecture/05-Data-Flow.md`              |
| NFR-OFF-001 | Offline functionality for practice tests     | `docs/01-Product/11-Functional-Requirements.md`     |
| NFR-OFF-002 | Offline content download with storage limits | `docs/01-Product/11-Functional-Requirements.md`     |
