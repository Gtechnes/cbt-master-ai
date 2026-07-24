# Applications

`apps/` contains independently deployable application shells. Sprint 1 establishes their toolchains and runtime entry points only. Applications may consume shared packages, but they must not import one another directly.

| Folder | Stack | Responsibility | Sprint 1 boundary |
| --- | --- | --- | --- |
| `mobile/` | Flutter | Learner-facing mobile client | Bootstrap screen and test harness only |
| `backend/` | NestJS | API and asynchronous-work boundary | Empty Nest application module only |
| `admin/` | Next.js | Internal operations-console boundary | Bootstrap page only |

Before adding a feature, define its API contract, data ownership, tests, observability expectations, and relevant ADRs.
