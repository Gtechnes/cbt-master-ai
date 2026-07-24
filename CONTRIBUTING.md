# Contributing

## Working agreement

Use a short-lived branch, keep each pull request focused, and do not introduce product functionality until the relevant milestone is approved. Read [PROJECT_STATUS.md](PROJECT_STATUS.md) and the README in the target folder before adding files.

## Local setup

1. Install Node.js 22 LTS, npm 11+, Git, and Docker Compose.
2. Copy `.env.example` to `.env` and choose a non-production local password.
3. Run `npm ci` to install pinned developer tooling.
4. Run `npm run dev:services` to start local dependencies.
5. Run `npm run check` before committing.

## Quality gates

- Prettier owns formatting; do not hand-format generated changes.
- ESLint must pass without errors.
- Husky runs staged-file checks before commits and commit-message validation at commit time.
- CI repeats `npm run check` on pull requests and pushes to `main`.
- Keep secrets out of Git. Use `.env.example` only for non-sensitive variable names and local defaults.

## Commit messages

Commits follow Conventional Commits:

```text
type(scope): concise imperative summary
```

Use `feat`, `fix`, `docs`, `chore`, `refactor`, `test`, `build`, `ci`, or `perf`. Keep subjects at or under 100 characters. Example: `docs(engineering): document package ownership`.

## Pull requests

Explain the intent, tests run, configuration or migration effects, and any follow-up work. Request review only when CI is green. Never include credentials, personal data, generated dependency directories, or unrelated reformatting.

## Security reports

Do not open a public issue for a suspected vulnerability. Follow [SECURITY.md](SECURITY.md).
