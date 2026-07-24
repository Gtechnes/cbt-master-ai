# CBT Master AI

CBT Master AI is a production-minded monorepo foundation for a future mobile-first examination-preparation platform. This repository deliberately contains **no application implementation**. It establishes the boundaries, conventions, local dependencies, quality checks, and operating documentation that delivery teams will build on.

## Repository map

```text
cbt-master-ai/
├── apps/                 Future deployable applications; no product code yet
│   ├── mobile/           Reserved for the learner mobile client
│   ├── backend/          Reserved for the API and asynchronous workers
│   └── admin/            Reserved for the operations console
├── packages/             Reusable, versioned internal contracts and standards
├── docs/                 Product, architecture, engineering, and operational records
├── infrastructure/       Infrastructure-as-code and environment deployment assets
├── scripts/              Repository automation and developer-tooling entry points
├── .github/              Pull-request governance and CI/security automation
└── .vscode/              Shared editor settings, tasks, and extension recommendations
```

Each folder has its own README describing its ownership, permitted contents, and future responsibilities. Start at [docs/README.md](docs/README.md) for the documentation index.

## Quick start

Prerequisites: Node.js 22 LTS, npm 11+, Docker Desktop (or Docker Engine with Compose), and Git.

```bash
cp .env.example .env
npm ci
npm run dev:services
npm run check
```

On PowerShell, use `Copy-Item .env.example .env` in place of `cp`. Local service dashboards: Adminer at `http://localhost:8080`; Mailpit at `http://localhost:8025`.

## Engineering commands

| Command                     | Purpose                                             |
| --------------------------- | --------------------------------------------------- |
| `npm run check`             | Run formatting and lint validation used by CI.      |
| `npm run format`            | Format supported repository files with Prettier.    |
| `npm run lint:fix`          | Apply safe ESLint fixes.                            |
| `npm run dev:services`      | Start PostgreSQL, Redis, Adminer, and Mailpit.      |
| `npm run dev:services:down` | Stop local services without removing named volumes. |
| `npm run dev:services:logs` | Follow local-service logs.                          |

See [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request and [PROJECT_STATUS.md](PROJECT_STATUS.md) for current scope.
