# 06-Authentication Architecture

## Overview

CBT Master AI uses Firebase Authentication as the primary identity provider for the MVP. The architecture includes email/password registration, Google Sign-In OAuth 2.0, JWT-based session management with token refresh, and a clear auth abstraction layer for future provider migration.

---

## Authentication Flow

### 1. Email/Password Registration

```mermaid
sequenceDiagram
    participant Student as Student (Mobile)
    participant Flutter as Flutter App
    participant Firebase as Firebase Auth
    participant Backend as NestJS Backend
    participant DB as PostgreSQL

    Student->>Flutter: Enters email + password
    Flutter->>Firebase: createUserWithEmailAndPassword(email, password)
    Firebase->>Firebase: Validate password strength (min 8 chars, 1 upper, 1 lower, 1 digit)
    Firebase->>Firebase: Send verification email
    Firebase-->>Flutter: UserCredential (uid, accessToken, refreshToken)
    Flutter->>Backend: POST /api/v1/auth/register (with Firebase ID token)
    Backend->>Backend: Verify Firebase ID token (admin SDK)
    Backend->>Backend: Extract uid, email, name from token payload
    Backend->>DB: INSERT INTO users (id, email, name, ...) VALUES (...)
    DB-->>Backend: User created
    Backend->>Backend: Generate JWT (access + refresh pair)
    Backend-->>Flutter: 201 Created { access_token, refresh_token, user }
    Flutter->>Flutter: Store tokens (secure storage)
    Flutter-->>Student: Navigate to onboarding screen
```

### 2. Email/Password Login

```mermaid
sequenceDiagram
    participant Student as Student (Mobile)
    participant Flutter as Flutter App
    participant Firebase as Firebase Auth
    participant Backend as NestJS Backend
    participant DB as PostgreSQL

    Student->>Flutter: Enters email + password
    Flutter->>Firebase: signInWithEmailAndPassword(email, password)
    Firebase->>Firebase: Validate credentials
    alt Invalid credentials
        Firebase-->>Flutter: AuthException
        Flutter-->>Student: Show "Invalid email or password"
    else Valid credentials
        Firebase-->>Flutter: UserCredential (uid, accessToken)
        Flutter->>Backend: POST /api/v1/auth/login (with Firebase ID token)
        Backend->>Backend: Verify token via Firebase Admin SDK
        Backend->>DB: SELECT * FROM users WHERE firebase_uid = ...
        alt User exists
            DB-->>Backend: User record
            Backend->>Backend: Generate JWT (access: 24h, refresh: 30d)
            Backend->>Backend: Store refresh token in Redis (for revocation)
            Backend-->>Flutter: 200 OK { access_token, refresh_token, user }
            Flutter->>Flutter: Store tokens in secure storage
            Flutter-->>Student: Navigate to home screen
        else User does not exist (account linking)
            Backend-->>Flutter: 404 User Not Found
            Flutter-->>Student: Prompt to link account
        end
        alt Account locked (5 failed attempts)
            Firebase-->>Flutter: TooManyRequestsException
            Flutter-->>Student: "Account temporarily locked. Try again later."
        end
    end
```

### 3. Google Sign-In (OAuth 2.0)

```mermaid
sequenceDiagram
    participant Student as Student (Mobile)
    participant Flutter as Flutter App
    participant Google as Google OAuth
    participant Firebase as Firebase Auth
    participant Backend as NestJS Backend
    participant DB as PostgreSQL

    Student->>Flutter: Tap "Sign in with Google"
    Flutter->>Google: Google Sign-In SDK (platform-native on iOS/Android)
    Google-->>Flutter: Google ID Token + Access Token
    Flutter->>Firebase: signInWithCredential(GoogleAuthProvider.credential)
    Firebase->>Firebase: Verify Google ID Token
    Firebase-->>Flutter: UserCredential

    alt First-time Google user
        Flutter->>Backend: POST /api/v1/auth/google (FIR token)
        Backend->>Backend: Verify Firebase token
        Backend->>DB: SELECT * FROM users WHERE firebase_uid = ...
        alt No matching user — new account
            Backend->>DB: INSERT INTO users (firebase_uid, email, ...)
            Backend->>Backend: Generate JWT pair
            Backend-->>Flutter: 201 Created
        else Existing user (account linking)
            Backend-->>Flutter: 200 OK (existing user)
        end
    else Returning Google user
        Flutter->>Backend: POST /api/v1/auth/login (FIR token)
        Backend->>DB: SELECT user
        Backend->>Backend: Generate JWT pair
        Backend-->>Flutter: 200 OK
    end
```

---

## Token Management

### Token Structure

| Token                  | Lifetime                       | Storage                                             | Purpose                                                    |
| ---------------------- | ------------------------------ | --------------------------------------------------- | ---------------------------------------------------------- |
| **Access Token (JWT)** | 24 hours                       | Flutter secure storage (in-memory + encrypted disk) | API authorization header (`Authorization: Bearer <token>`) |
| **Refresh Token**      | 30 days                        | Flutter secure storage (encrypted)                  | Obtain new access tokens without re-authentication         |
| **Firebase ID Token**  | 1 hour (auto-refreshed by SDK) | Flutter secure storage (in-memory)                  | Firebase service authentication                            |

### Token Refresh Flow

```mermaid
sequenceDiagram
    participant App as Flutter App
    participant Backend as NestJS Backend
    participant Cache as Redis
    participant DB as PostgreSQL

    App->>Backend: API request with expired/expiring access_token
    Backend->>Backend: JWT middleware validates token
    alt Token valid
        Backend-->>App: 200 OK (request proceeds)
    else Token expired
        Backend-->>App: 401 Unauthorized { error: "token_expired" }
        App->>App: Check if refresh_token exists and is valid
        alt Refresh token valid (not in blacklist, not expired)
            App->>Backend: POST /api/v1/auth/refresh { refresh_token }
            Backend->>Cache: HGET refresh_tokens:{refresh_token}
            Cache-->>Backend: Token metadata (user_id, issued_at)
            alt Token found (not revoked)
                Backend->>Backend: Generate new access_token (24h)
                Backend->>Cache: DEL refresh_tokens:{old_refresh_token}
                Backend->>Cache: HSET refresh_tokens:{new_refresh_token} user_id ttl:2592000
                Backend-->>App: 200 OK { access_token, refresh_token }
                App->>App: Store new tokens, retry original request
            else Token revoked or blacklisted
                Backend-->>App: 401 Unauthorized { error: "token_revoked" }
                App->>App: Redirect to login screen
            end
        else Refresh token expired or missing
            App->>App: Redirect to login screen
        end
    end
```

### Token Blacklist (Logout)

```mermaid
sequenceDiagram
    participant App as Flutter App
    participant Backend as NestJS Backend
    participant Cache as Redis

    App->>App: User taps "Logout"
    App->>Cache: SET session:{jti} BLACKLISTED TTL=<24h>
    App->>Cache: DEL refresh_tokens:{current_refresh_token}
    App->>App: Clear local secure storage tokens
    App->>App: Navigate to login screen
```

---

## Auth Provider Abstraction Layer

The NestJS backend uses an `AuthService` abstraction that decouples the API from the specific auth provider:

```typescript
// Domain interface
interface AuthProvider {
  verifyToken(token: string): Promise<AuthUser>;
  getUserInfo(uid: string): Promise<UserInfo>;
}

// Firebase implementation
class FirebaseAuthProvider implements AuthProvider {
  async verifyToken(token: string): Promise<AuthUser> {
    const decoded = await admin.auth().verifyIdToken(token);
    return { uid: decoded.uid, email: decoded.email, name: decoded.name };
  }
}

// Future Cognito implementation would implement the same interface
class CognitoAuthProvider implements AuthProvider { ... }

// NestJS guard using the abstraction
@Injectable()
export class JwtAuthGuard extends AuthGuard('jwt') {
  async canActivate(context: ExecutionContext) {
    const result = await super.canActivate(context);
    const request = context.switchToHttp().getRequest();
    const user = request.user;
    // AuthProvider abstraction is injected at this point
    return result;
  }
}
```

The mobile client always receives the same JWT format regardless of the underlying auth provider. This enables provider migration without API changes on either client or server.

---

## Account Lockout Policy

| Condition                           | Action             | Cooldown   |
| ----------------------------------- | ------------------ | ---------- |
| 5 consecutive failed login attempts | Lock account       | 15 minutes |
| After lockout expires               | Reset counter to 0 | N/A        |
| Admin override                      | Unlock immediately | Immediate  |

The lockout is implemented in NestJS via a rate-limiting interceptor that uses Redis to track failed attempts per user ID per IP.

---

## Firebase Auth Security Configuration

| Setting                 | Value                                        | Rationale                            |
| ----------------------- | -------------------------------------------- | ------------------------------------ |
| Password minimum length | 8 characters                                 | Matches NFR-SEC-001 PRD requirement  |
| Password complexity     | 1 uppercase + 1 lowercase + 1 digit          | Enforced client-side and server-side |
| Email verification      | Required before first practice test          | Matches US-001 acceptance criteria   |
| Account deletion        | Supported via GDPR/NDPR data export + delete | NFR-Legal-003                        |
| Token refresh           | Automatic (Firebase SDK handles rotation)    | Ensures tokens stay fresh            |
| Blocklist               | Block disposable email domains (optional)    | Configurable                         |

---

## Mobile Auth Implementation (Flutter)

```
lib/features/auth/
├── data/
│   ├── datasources/
│   │   ├── auth_remote_datasource.dart     # Firebase Auth calls
│   │   └── token_local_datasource.dart     # Secure storage for tokens
│   ├── models/
│   │   └── user_model.dart                 # User DTO
│   └── repositories/
│       └── auth_repository_impl.dart        # AuthRepository implementation
├── domain/
│   ├── entities/
│   │   └── user.dart                       # User domain entity
│   ├── repositories/
│   │   └── auth_repository.dart            # AuthRepository interface
│   └── usecases/
│       ├── sign_up.dart
│       ├── sign_in.dart
│       ├── sign_in_google.dart
│       ├── sign_out.dart
│       └── refresh_token.dart
├── presentation/
│   ├── providers/
│   │   └── auth_provider.dart              # Riverpod provider
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── onboarding_screen.dart
│   │   └── forgot_password_screen.dart
│   └── widgets/
│       ├── email_input.dart
│       ├── password_input.dart
│       └── google_sign_in_button.dart
└── di/
    └── auth_injection.dart                 # get_it registration
```

---

## Security Considerations

1. **Token Storage** — Flutter secure storage (`flutter_secure_storage`) uses Android Keystore and iOS Keychain to protect tokens at rest.
2. **HTTPS Only** — All API communication uses HTTPS with certificate pinning on mobile via custom `Dio` interceptor.
3. **No Sensitive Data in Logs** — Auth tokens are masked in all log output.
4. **CSRF Protection** — State parameter in OAuth flow; JWT is used for API calls (stateless).
5. **XSS Prevention** — Not directly applicable to mobile, but the admin dashboard (Next.js) escapes all user input.
6. **Replay Protection** — JWT `jti` (JWT ID) claim prevents token reuse; refresh token rotation invalidates old tokens on use.
