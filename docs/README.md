# Documentation

`docs/` is the source of truth for decisions that outlive individual pull requests. Documentation must be updated in the same change as the behavior, configuration, or decision it describes.

| Location                  | Purpose                                                                                                     |
| ------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `01-Product/`             | Product context, requirements, personas, roadmap, and vocabulary.                                           |
| `02-Architecture/`        | System boundaries, security, scalability, deployment, and architectural decision detail.                    |
| `03-Database/`            | Data ownership, schema conventions, migration, backup, and recovery guidance. No schema is implemented yet. |
| `04-API/`                 | API standards, versioning, error model, contract governance, and future endpoint documentation.             |
| `05-Design/`              | Design-system, accessibility, user-flow, and quality-assurance guidance.                                    |
| `engineering/`            | Repository operations, quality standards, release process, and service-runbook material.                    |
| `06-Development-Setup.md` | Developer-machine prerequisites and local service setup.                                                    |

The top-level [DECISIONS.md](../DECISIONS.md) is the ADR index. Keep product and technical decisions separated: product context belongs in `01-Product/`; durable engineering choices belong in an ADR.
