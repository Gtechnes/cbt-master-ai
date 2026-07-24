# 14-Security Architecture

## Overview

CBT Master AI implements a defense-in-depth security architecture with multiple layers of protection spanning the mobile client, backend API, infrastructure, and data storage. This document covers the threat model, encryption strategy, authentication security, authorization model, compliance requirements, and incident response procedures.

---

## Threat Model

### STRIDE Analysis for CBT Master AI

| Threat Category            | Threat                                                | Likelihood |  Impact  | Mitigation                                                                                     |
| -------------------------- | ----------------------------------------------------- | :--------: | :------: | ---------------------------------------------------------------------------------------------- |
| **Spoofing**               | Impersonation of users via stolen JWT tokens          |   Medium   |   High   | Token expiration (24h), refresh token rotation, device fingerprinting                          |
| **Tampering**              | Manipulation of exam answers during sync              |   Medium   |   High   | HMAC signatures on sync payloads, server-side score validation                                 |
| **Repudiation**            | User denies completing a practice test                |    Low     |  Medium  | Immutable audit log of all exam submissions with timestamps                                    |
| **Information Disclosure** | Exposure of user data via API vulnerabilities         |   Medium   |   High   | TLS 1.3 everywhere, input validation, output encoding, principle of least privilege            |
| **Denial of Service**      | API rate limiting by malicious actor or traffic spike |   Medium   |  Medium  | Rate limiting (100 req/min), CloudFront DDoS protection, ECS auto-scaling                      |
| **Elevation of Privilege** | User accessing admin endpoints or another user's data |    Low     | Critical | Role-based access control (RBAC), JWT claims validation, admin guard on all `/admin/**` routes |

### Attack Surface Analysis

```
┌─────────────────────────────────────────────────────────────┐
│                      Attack Surface                         │
│                                                               │
│  Mobile (Flutter)                                           │
│  ├── Insecure data storage → SQLCipher AES-256 encryption  │
│  ├── Certificate pinning → MITM prevention                 │
│  ├── Token theft → Secure storage (Keystore/Keychain)      │
│  └── Reverse engineering → Code obfuscation (obfuscate+)   │
│                                                               │
│  API (NestJS)                                               │
│  ├── Injection → Parameterized queries (Prisma)            │
│  ├── Broken auth → JWT + Firebase token verification       │
│  ├── Excessive data exposure → Response filtering          │
│  ├── Rate limiting → Per-user/IP rate limiter              │
│  └── CORS misconfig → Strict allow-list origins            │
│                                                               │
│  Admin Dashboard (Next.js)                                   │
│  ├── XSS → React auto-escaping + Zod validation            │
│  ├── CSRF → NextAuth.js built-in protection               │
│  ├── RBAC bypass → Server-side role checking              │
│  └── Session hijack → JWT short expiry + HTTP-only cookies │
│                                                               │
│  Infrastructure (AWS)                                        │
│  ├── Unauthorized access → IAM least privilege            │
│  ├── Data at rest → S3 server-side encryption + RDS       │
│  │   encryption + SQLCipher local encryption                 │
│  ├── Data in transit → TLS 1.3 everywhere                 │
│  └── Misconfiguration → AWS Config + GuardDuty            │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

## Encryption Strategy

### Data at Rest

| Data Location           | Encryption Method           | Key Management                                          |
| ----------------------- | --------------------------- | ------------------------------------------------------- |
| **PostgreSQL (RDS)**    | AES-256 (RDS encryption)    | AWS KMS (Customer Managed Key)                          |
| **SQLCipher (Mobile)**  | AES-256 (SQLCipher default) | Key derived from device hardware key + user credentials |
| **S3 Buckets**          | AES-256 (SSE-S3)            | AWS-managed keys (SSE-S3)                               |
| **Redis (ElastiCache)** | In-transit encryption (TLS) | AWS-managed; data is ephemeral                          |
| **CloudWatch Logs**     | Server-side encryption      | AWS-managed                                             |
| **Secrets Manager**     | AES-256                     | AWS KMS with automatic rotation                         |
| **EBS Volumes**         | AES-256 (default for EBS)   | AWS KMS                                                 |

### Data in Transit

| Channel                     | Protocol        | Encryption                                 |
| --------------------------- | --------------- | ------------------------------------------ |
| Mobile ↔ API                | HTTPS (TLS 1.3) | AWS Certificate Manager (ACM) certificates |
| Admin Dashboard ↔ API       | HTTPS (TLS 1.3) | CloudFront + ACM                           |
| CloudFront ↔ Origin         | HTTPS           | ACM certificates on ALB                    |
| ECS ↔ RDS                   | TLS 1.2+        | RDS IAM authentication or SSL              |
| ECS ↔ Redis                 | TLS 1.2+        | ElastiCache in-transit encryption          |
| FCM ↔ Mobile                | HTTPS           | Google-managed TLS                         |
| Intra-service (gRPC future) | mTLS            | Service mesh (AWS App Mesh)                |

### Certificate Pinning (Mobile)

To prevent MITM attacks on mobile clients, the Flutter app implements certificate pinning via Dio interceptors:

```dart
class PinningInterceptor implements Interceptor {
  final List<int> _publicKeyHashes;

  PinningInterceptor(this._publicKeyHashes);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add certificate public key hash to request headers
    options.headers['X-Client-Cert-Hash'] = _computePublicKeyHash();
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Verify server certificate fingerprint
    final cert = response.requestOptions.connectTimeout;
    // Validate against pinned public key hashes
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Reject connections with mismatched certificates
    handler.next(err);
  }
}
```

---

## Authentication Security

### Token Security

| Token             | Lifetime                       | Storage                                                        | Transmission                           | Revocation                     |
| ----------------- | ------------------------------ | -------------------------------------------------------------- | -------------------------------------- | ------------------------------ |
| Access JWT        | 24 hours                       | Flutter secure storage (in-memory + encrypted disk)            | `Authorization: Bearer <token>` header | Redis blacklist on logout      |
| Refresh Token     | 30 days                        | Flutter secure storage (encrypted), HTTP-only cookie for admin | POST body for refresh                  | Redis key deletion + blacklist |
| Firebase ID Token | 1 hour (auto-refreshed by SDK) | Flutter secure storage (in-memory)                             | Firebase SDK handles automatically     | Firebase manages rotation      |

### JWT Payload Structure

```json
{
  "sub": "user-uuid-here",
  "email": "student@example.com",
  "role": "student",
  "iat": 1700000000,
  "exp": 1700086400,
  "jti": "unique-token-id",
  "device_fingerprint": "sha256-device-hash"
}
```

**Security Claims:**

- `jti` (JWT ID): Unique token identifier for revocation tracking
- `device_fingerprint`: Binds token to a specific device
- `role`: Used for authorization decisions at the API gate

### OAuth Security Configuration

| Setting                            | Value                                       | Rationale                                     |
| ---------------------------------- | ------------------------------------------- | --------------------------------------------- |
| OAuth redirect URI                 | Exact match only (no wildcard)              | Prevents open redirect attacks                |
| OAuth state parameter              | Random nonce, 32 bytes                      | CSRF protection in OAuth flow                 |
| PKCE (Proof Key for Code Exchange) | Required for mobile OAuth                   | Prevents authorization code interception      |
| Token storage                      | Platform secure storage (Keystore/Keychain) | Prevents token extraction from device storage |
| Session timeout                    | 30 minutes of inactivity                    | Auto-logout after inactivity                  |

---

## Authorization Model (RBAC)

### Role Definitions

| Role           | Description                    | Access Level                                           |
| -------------- | ------------------------------ | ------------------------------------------------------ |
| **student**    | End user taking practice tests | Read: own questions/results; Write: own attempts       |
| **tutor**      | Authorized tutor               | Read: assigned students; Write: study recommendations  |
| **sme**        | Subject Matter Expert          | Read: question bank; Write: review/approve questions   |
| **admin**      | System administrator           | Full access to all endpoints and admin panel           |
| **superadmin** | Platform owner                 | Full access including user management, billing, config |

### Authorization Enforcement

```typescript
// NestJS role-based guard
@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredRoles = this.reflector.get<string[]>('roles', context.getHandler());
    const { user } = context.switchToHttp().getRequest();

    if (!requiredRoles) return true; // No role restriction

    return requiredRoles.includes(user.role);
  }
}

// Usage on controller
@Controller('api/v1/admin')
export class AdminController {
  @Post('questions/bulk')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @SetMetadata('roles', ['admin', 'sme'])
  async bulkUploadQuestions(@Body() dto: BulkUploadDto) { ... }

  @Get('users')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @SetMetadata('roles', ['admin', 'superadmin'])
  async listUsers() { ... }
}
```

### Resource-Level Authorization

For sensitive operations (deleting questions, accessing user data), the system enforces resource-level ownership checks:

```typescript
async function canUserAccessResource(
  userId: string,
  resourceOwnerId: string,
  role: string,
): Promise<boolean> {
  // Admins can access any resource
  if (role === 'admin' || role === 'superadmin') return true;

  // Users can access their own resources
  if (userId === resourceOwnerId) return true;

  // SMEs can only access question resources they created
  if (role === 'sme') {
    // Check resource ownership at query level
    return checkQuestionOwnership(userId, resourceId);
  }

  return false;
}
```

---

## Input Validation and Sanitization

### Validation Pipeline

```
Incoming Request → Rate Limiter → Auth Guard → CORS Check → Validation Pipe → Controller → Service

Validation Pipe:
├── class-validator (DTO-based validation)
│   ├── @IsEmail() - Email format
│   ├── @MinLength(8) / @MaxLength(128) - String length constraints
│   ├── @IsEnum(Difficulty) - Enum validation
│   ├── @IsUUID() - UUID format
│   └── @IsOptional() - Conditional validation
│
├── Transform Pipe (strip non-whitelisted properties)
│   └── Prevents mass assignment / property injection
│
└── Prisma (parameterized queries)
    └── Prevents SQL injection at database layer
```

### Specific Validation Rules

| Input          | Validation Rule                                | Rationale                         |
| -------------- | ---------------------------------------------- | --------------------------------- |
| Email          | RFC 5322 compliant, max 254 chars              | Standard email validation         |
| Password       | Min 8 chars, 1 uppercase, 1 lowercase, 1 digit | NFR-SEC-001                       |
| Question text  | Max 10,000 chars, no script tags               | Prevents XSS in question content  |
| Options        | Array of 2–6 items, each max 500 chars         | Matches JAMB/WAEC question format |
| File upload    | Max 10 MB, CSV only whitelist                  | Prevents malicious file uploads   |
| URL parameters | UUID format validation via ParseUUIDPipe       | Prevents NoSQL/injection attacks  |
| Search queries | Sanitized for special characters               | Prevents injection in search      |

---

## Compliance and Regulatory Requirements

### Nigeria Data Protection Regulation (NDPR)

| Requirement                  | Implementation                                                                                                                                                          |
| ---------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Data minimization**        | Only collect email, name, and performance data. No collection of national ID, phone number, or location data beyond what is necessary.                                  |
| **Consent**                  | Explicit consent during registration for data processing. Consent can be withdrawn at any time via account deletion.                                                    |
| **Right to access**          | `GET /api/v1/users/me/export` provides all user data in machine-readable format (JSON).                                                                                 |
| **Right to erasure**         | `DELETE /api/v1/users/me` permanently deletes all user data within 30 days. SQLCipher local data cannot be deleted by the server — this is noted in the privacy policy. |
| **Data breach notification** | Security incidents affecting Nigerian user data are reported to NITDA within 72 hours per NDPR Section 33.                                                              |
| **Data localization**        | Primary data stored in AWS Africa West (Lagos) region. No data transfer outside Nigeria without user consent.                                                           |

### GDPR Alignment (for international users in future)

| Right                     | Implementation                                        |
| ------------------------- | ----------------------------------------------------- |
| Right to be forgotten     | `DELETE /api/v1/users/:id` with cascading soft-delete |
| Data portability          | JSON export endpoint                                  |
| Right to rectification    | `PATCH /api/v1/auth/profile`                          |
| Right to erasure          | Same as GDPR                                          |
| Data processing agreement | Stored in admin settings                              |

---

## Security Headers

### HTTP Security Headers (NestJS)

```typescript
// helmet middleware configuration
app.use(
  helmet({
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        styleSrc: ["'self'", "'unsafe-inline'"],
        scriptSrc: ["'self'"],
        imgSrc: ["'self'", 'data:', 'https://*.googleapis.com'],
        connectSrc: ["'self'", 'wss://*.firebaseio.com'],
        frameSrc: ["'self'"],
        fontSrc: ["'self'", 'https://fonts.gstatic.com'],
      },
    },
    hsts: { maxAge: 31536000, includeSubDomains: true, preload: true },
    xFrameOptions: { action: 'deny' },
    referrerPolicy: { policy: 'no-referrer' },
  }),
);
```

| Header                      | Value                                          | Purpose                        |
| --------------------------- | ---------------------------------------------- | ------------------------------ |
| `Strict-Transport-Security` | `max-age=31536000; includeSubDomains; preload` | Enforce HTTPS                  |
| `X-Content-Type-Options`    | `nosniff`                                      | Prevent MIME-type sniffing     |
| `X-Frame-Options`           | `DENY`                                         | Prevent clickjacking           |
| `Content-Security-Policy`   | Strict allow-list                              | Prevent XSS and data injection |
| `Referrer-Policy`           | `no-referrer`                                  | Prevent referrer leakage       |
| `Permissions-Policy`        | Restricted camera/location                     | Limit browser feature access   |

---

## Secrets Management

| Secret Type              | Storage                                 | Rotation                    | Access                 |
| ------------------------ | --------------------------------------- | --------------------------- | ---------------------- |
| Database credentials     | AWS Secrets Manager                     | Automatic (RDS)             | ECS task IAM role only |
| JWT secret               | AWS Secrets Manager                     | Manual (key rotation event) | Backend services only  |
| Firebase API keys        | AWS Secrets Manager + frontend env vars | Manual                      | Mobile + admin only    |
| AWS IAM credentials      | ECS task role (no static credentials)   | N/A (IAM roles)             | ECS tasks              |
| API keys for third-party | AWS Secrets Manager                     | Manual                      | Backend services only  |
| Admin passwords          | Not stored; use SSO/SAML + MFA          | N/A                         | Admin users            |

### Secrets Rotation Strategy

```yaml
# AWS Secrets Manager rotation configuration
JwtSecretRotation:
  Type: AWS::SecretsManager::SecretRotation
  Properties:
    SecretId: !Ref JwtSecret
    RotationLambdaARN: !GetAtt SecretRotationLambda.Arn
    RotationRules:
      AutomaticallyAfterDays: 90
      Duration: 2h # Rotation window
```

---

## Security Monitoring and Incident Response

### Security Events to Monitor

| Event                                   | Detection Method                                | Severity | Response                                  |
| --------------------------------------- | ----------------------------------------------- | -------- | ----------------------------------------- |
| >5 failed login attempts from same IP   | Rate limiter + Redis                            | Medium   | Alert + temporary lockout                 |
| JWT token used from unusual location    | Device fingerprint + geo-IP check in middleware | High     | Force re-authentication + alert           |
| SQL injection attempt detected          | WAF rules + Prisma parameterized queries        | Critical | Block IP + alert security team            |
| XSS attempt in question content         | Input sanitization on question text             | High     | Reject + alert admin                      |
| Unauthorized admin API access           | RBAC guard + audit log                          | Critical | Block access + alert security team        |
| Data export/download of large user sets | CloudTrail + S3 access logs                     | Medium   | Alert admin (potential data exfiltration) |
| Unusual API traffic spike               | CloudWatch anomaly detection                    | High     | Auto-scale + investigate                  |

### Incident Response Process

1. **Detection** — Automated alerts from CloudWatch, GuardDuty, or WAF
2. **Triage** — Security team assesses severity and impact scope within 15 minutes
3. **Containment** — Isolate affected resources; block malicious IPs/accounts
4. **Eradication** — Root cause analysis; patch vulnerability; remove compromised credentials
5. **Recovery** — Restore services; rotate affected secrets; verify integrity
6. **Communication** — Notify affected users (GDPR: 72 hours); report to NITDA if NDPR applies
7. **Post-Incident** — Retrospective; update threat model; implement preventive controls

---

## Cross-Reference

| Document                   | Reference                              |
| -------------------------- | -------------------------------------- |
| ADR-006                    | Firebase Auth as primary auth provider |
| ADR-011                    | SQLCipher for encrypted local storage  |
| ADR-013                    | Auth Provider Abstraction Layer        |
| ADR-018                    | Auth Provider Migration Path           |
| 06-Auth Architecture       | Authentication flow details            |
| NFR-SEC (PRD)              | Security non-functional requirements   |
| 15-Deployment-Architecture | Infrastructure security (VPC, IAM)     |
