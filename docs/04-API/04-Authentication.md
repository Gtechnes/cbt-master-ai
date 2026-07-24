# 04 - Authentication

## Provider Flow

Firebase Authentication is the MVP identity provider. The client obtains a Firebase ID token using email/password or Google Sign-In, sends it to the NestJS exchange endpoint, and receives backend access and refresh tokens. Controllers depend only on the internal authenticated-user contract.

```mermaid
sequenceDiagram
    participant App as Flutter/Admin
    participant Firebase as Firebase Auth
    participant API as NestJS
    participant DB as PostgreSQL
    App->>Firebase: Sign in
    Firebase-->>App: Firebase ID token
    App->>API: POST /auth/exchange
    API->>Firebase: Verify signature, issuer, audience, expiry
    API->>DB: Upsert auth identity and user
    API-->>App: JWT access + rotated refresh token
    App->>API: Authorization Bearer JWT
```

## Endpoints

| Endpoint              | Auth               | Purpose                                     |
| --------------------- | ------------------ | ------------------------------------------- |
| `POST /auth/exchange` | Firebase ID token  | Exchange provider token for API session     |
| `POST /auth/refresh`  | Refresh token body | Rotate refresh token and issue access token |
| `POST /auth/logout`   | JWT                | Revoke current refresh token/session        |
| `GET /auth/me`        | JWT                | Return current user and profile             |
| `PATCH /users/me`     | JWT                | Update own profile                          |
| `DELETE /users/me`    | JWT                | Request account deletion                    |

## JWT Claims

```json
{
  "iss": "https://api.example.com",
  "sub": "6e1a8d7b-3f4e-4d37-a559-2d8d9b1f6c10",
  "aud": "cbt-master-api",
  "jti": "session-uuid",
  "role": "STUDENT",
  "iat": 1763985600,
  "exp": 1764072000
}
```

Access tokens expire after 24 hours. Refresh tokens expire after 30 days, are stored hashed, and rotate on every use. Reuse of a revoked refresh token revokes the token family and requires re-authentication.

## Firebase Verification

Verify signature, issuer, audience, `sub`, email state, and token expiry with the Firebase Admin SDK. Never trust a client-supplied UID, role, email, or verification flag. Firebase provider identity maps to `AuthIdentity`; the application uses its own UUID user ID.

## RBAC

| Role      | Scope                                                                    |
| --------- | ------------------------------------------------------------------------ |
| `STUDENT` | Own profile, attempts, downloads, analytics, recommendations             |
| `SME`     | Assigned content review and question workflow                            |
| `ADMIN`   | Content, users, subscriptions, audit, operational views                  |
| `SUPPORT` | Read/support actions explicitly allow-listed; no answer or token secrets |

Use `JwtAuthGuard`, `RolesGuard`, and resource ownership checks. A role is not sufficient for an object-level action such as reviewing an unassigned question.
