# 07 - Seeding

## Seed Classes

| Class          | Environment                       | Policy                                                                      |
| -------------- | --------------------------------- | --------------------------------------------------------------------------- |
| Reference seed | Dev, staging, production          | Versioned exams, subjects, topics, and stable tags; idempotent upserts      |
| Synthetic seed | Local and CI only                 | Deterministic users, questions, attempts, and events; never production data |
| Content import | Controlled staging/production job | Validated CSV/JSON import with review workflow and checksum                 |

## Principles

- Seeds are deterministic and safe to run more than once.
- Use stable natural keys such as exam code, subject code, topic `(subject, code)`, and tag name for upserts.
- Never seed real credentials, access tokens, personal data, or production question content into development.
- Preserve referential ordering: exams/subjects -> topics -> questions/options/tags -> packs -> attempts.
- Keep content imports separate from application startup so a failed import cannot block API boot.

## Prisma Seed Contract

Configure the backend package to run `tsx prisma/seed.ts`. The seed script should:

1. Read environment and refuse to run synthetic data against production.
2. Upsert reference taxonomy.
3. Use a transaction per bounded reference batch.
4. Report inserted, updated, skipped, and failed counts.
5. Exit non-zero on validation failure.

## Content Import Validation

Every question import must validate source, subject/topic membership, exactly four ordered options, a correct option in range, supported status transitions, duplicate source references, and text length limits. Imported questions begin as `DRAFT`; publishing requires SME review.

## Test Data

CI fixtures should cover: an active student, an admin and SME, published and draft content, a submitted mock exam, an offline attempt with pending sync mutations, an expired refresh token, a subscription webhook replay, and an audit event. IDs should be generated from a deterministic seed or explicit fixture UUIDs.
