# 03 - Versioning

## Strategy

The public API is versioned in the URL: `/api/v1`. The version identifies a contract generation, not a deployment. Internal NestJS modules remain independently refactorable.

## Compatible Changes

Allowed within a version:

- Add optional request fields or response fields.
- Add endpoints and enum values when clients tolerate unknown values.
- Increase limits only when documented.
- Add optional error metadata.

Breaking changes require `/api/v2`:

- Remove or rename fields/endpoints.
- Change field type, nullability, or enum meaning.
- Change authentication semantics, pagination cursor encoding, or score calculation.
- Change status codes or error codes relied upon by clients.

## Lifecycle

| Phase      | Policy                                                                                     |
| ---------- | ------------------------------------------------------------------------------------------ |
| Current    | Fully supported, contract tests required                                                   |
| Deprecated | Security fixes and migration support; response includes `Deprecation` and `Sunset` headers |
| Retired    | Requests return `410 Gone` with migration guidance                                         |

Provide at least 180 days notice for a mobile-facing breaking version. Because mobile clients can remain offline, keep old versions compatible with sync payloads until their support window expires.

## Deprecation Headers

```http
Deprecation: true
Sunset: Wed, 24 Jan 2027 00:00:00 GMT
Link: </api/v2/questions>; rel="successor-version"
```

## Release Controls

OpenAPI snapshots, consumer contract tests, generated clients, and migration notes are reviewed together. A version cannot be retired until active client versions and admin deployments are measured below the agreed adoption threshold.
