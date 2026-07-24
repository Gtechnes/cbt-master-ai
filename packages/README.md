# Shared Packages

`packages/` is the only location for reusable code and configuration consumed by more than one application. Packages are private by default, independently owned, and must expose a deliberately small public API.

| Folder           | Intended responsibility                                    | Current state                                |
| ---------------- | ---------------------------------------------------------- | -------------------------------------------- |
| `api-contract/`  | Versioned transport contracts and API specifications       | Reserved; no domain contract yet             |
| `shared-types/`  | Framework-neutral types shared across applications         | Reserved; no domain types yet                |
| `eslint-config/` | Reusable lint presets once application stacks are selected | Reserved; root config is authoritative today |
| `tsconfig/`      | Strict TypeScript compiler baselines                       | Foundation configuration only                |

Do not place application-specific code, database models, secrets, or unreviewed circular dependencies here. A new package requires an owner, README, license compatibility review, tests where behavior exists, and an ADR when it establishes a cross-cutting convention.
