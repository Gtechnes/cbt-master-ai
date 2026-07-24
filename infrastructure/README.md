# Infrastructure

`infrastructure/` is reserved for reviewed infrastructure-as-code, environment definitions, and deployment automation. The root `docker-compose.yml` provides local developer dependencies only; it is not a production deployment specification.

Future infrastructure changes must:

- keep environment-specific values out of source control;
- use a managed secret store and least-privilege identities;
- define ownership, rollback, observability, backup, and recovery expectations;
- document cost, availability, and data-residency implications in an ADR;
- avoid manual, undocumented production changes.
