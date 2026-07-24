# Applications

`apps/` holds independently deployable products. It is intentionally source-free until the corresponding delivery milestone is approved. Applications may depend on packages, but applications must not import each other directly.

| Folder     | Reserved responsibility                               | Allowed now                                 |
| ---------- | ----------------------------------------------------- | ------------------------------------------- |
| `mobile/`  | Learner-facing mobile client                          | Documentation and approved scaffolding only |
| `backend/` | Public API, background jobs, and integration adapters | Documentation and approved scaffolding only |
| `admin/`   | Internal operations and content-management console    | Documentation and approved scaffolding only |

When an application is approved, give it a local README, a manifest, ownership information, test and build commands, and a deployment boundary before adding feature code.
