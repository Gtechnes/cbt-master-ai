# Development Setup

## Prerequisites

- Git 2.40 or later
- Node.js 22 LTS and npm 11 or later
- Docker Desktop on Windows/macOS, or Docker Engine with the Compose plugin on Linux
- VS Code with the recommended extensions in `.vscode/extensions.json`

Application SDKs are deliberately not required yet; mobile, backend, and admin frameworks have not been selected.

## First run

PowerShell:

```powershell
Copy-Item .env.example .env
npm ci
npm run dev:services
npm run check
```

macOS/Linux:

```bash
cp .env.example .env
npm ci
npm run dev:services
npm run check
```

Adminer is available at `http://localhost:8080`; use host `postgres` from within Compose or `localhost` from your machine. Mailpit is available at `http://localhost:8025`, with SMTP on port `1025`.

## Local services

| Service       | Port        | Local purpose                     | Data persistence    |
| ------------- | ----------- | --------------------------------- | ------------------- |
| PostgreSQL 16 | 5432        | Future relational data store      | Named Docker volume |
| Redis 7       | 6379        | Future cache and queue dependency | Named Docker volume |
| Adminer       | 8080        | PostgreSQL inspection UI          | None                |
| Mailpit       | 1025 / 8025 | Safe local SMTP capture and UI    | Ephemeral           |

Stop services with `npm run dev:services:down`. This does not remove data volumes. Treat `docker compose down --volumes` as destructive local-data removal and use it only when intentionally resetting your environment.

## Daily quality check

Run `npm run check` before opening a pull request. Run `npm run format` or `npm run lint:fix` to apply standard automated fixes. Hooks run staged-file checks and Conventional Commit validation; CI repeats the non-mutating checks.
