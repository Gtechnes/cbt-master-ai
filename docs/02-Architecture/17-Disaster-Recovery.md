# 17 - Disaster Recovery

**Status:** Accepted baseline

## Objectives

Disaster recovery protects exam attempts, published content, and account data from
regional outage, operator error, credential compromise, and software failure. Recovery
is separate from high availability: replicas keep the service running; backups make
older states recoverable.

| Service/data                           |           RPO |           RTO | Recovery priority |
| -------------------------------------- | ------------: | ------------: | ----------------- |
| PostgreSQL accounts, attempts, results | <= 15 minutes |    <= 2 hours | P0                |
| Published question bank and media      |   <= 24 hours |    <= 4 hours | P0                |
| Redis cache and queues                 |   Best effort | <= 30 minutes | P1                |
| Admin dashboard                        |   <= 24 hours |    <= 4 hours | P1                |
| Analytics aggregates                   |   <= 24 hours |   <= 24 hours | P2                |

## Failure Model

```mermaid
flowchart LR
    A[Primary region] --> B{Failure detected}
    B -->|API task failure| C[Container restart and health checks]
    B -->|Database failure| D[Multi-AZ failover]
    B -->|Region outage| E[Promote warm DR environment]
    B -->|Bad deployment| F[Rollback image and migration-compatible release]
    C --> G[Verify SLOs]
    D --> G
    E --> G
    F --> G
```

## Backup Policy

- PostgreSQL: point-in-time recovery enabled, continuous WAL archiving, daily full
  snapshots, and weekly snapshots retained for 12 weeks.
- Backups are encrypted with a dedicated key, stored in a separate account or project,
  and protected from deletion by the application runtime identity.
- Object storage: versioning, soft delete, immutable backup copies for published packs,
  and cross-region replication for release artifacts.
- Redis: no business data is stored only in Redis. Persisted snapshots are operational
  convenience, not a recovery dependency.
- Secrets: encrypted secret-manager values are replicated through IaC; credentials are
  rotated after any recovery involving suspected compromise.

## Recovery Runbook

1. Declare an incident, assign an incident commander, and freeze nonessential releases.
2. Confirm scope using health checks, database status, audit logs, and provider status.
3. Preserve evidence and mark the last known-good database restore point.
4. Restore or promote infrastructure from versioned IaC; do not manually rebuild drift.
5. Restore PostgreSQL to the selected point in time and run Prisma migration/status checks.
6. Deploy the last known-good API and admin images, then validate readiness, auth, content,
   attempt submission, and sync replay with synthetic accounts.
7. Shift traffic gradually, monitor error rate and duplicate/idempotency metrics, and
   communicate service status to stakeholders.
8. Reconcile queued mobile mutations and replay failed jobs. Complete a post-incident
   review within five business days.

## Testing and Ownership

| Exercise                        | Frequency    | Owner                  | Pass condition                           |
| ------------------------------- | ------------ | ---------------------- | ---------------------------------------- |
| Automated backup restore        | Weekly       | Platform               | Restore succeeds and checksum matches    |
| Production-like recovery drill  | Quarterly    | Platform + Backend     | RPO/RTO above are met                    |
| Region failover tabletop        | Twice yearly | Engineering leadership | Named actions and contacts are current   |
| Data export/delete verification | Monthly      | Security + Support     | No retained personal data outside policy |

Database migrations must be expand/contract compatible. A release cannot remove a column
or index until all old application versions are retired; this is what makes rollback and
mobile clients with delayed sync safe.
