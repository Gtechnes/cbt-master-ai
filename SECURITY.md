# Security Policy

## Reporting a vulnerability

Do not disclose suspected vulnerabilities in public issues, pull requests, or discussions. Report them privately to the repository maintainers with a clear description, impact, reproduction steps, and any suggested remediation. Acknowledge reports promptly, coordinate disclosure, and credit reporters when appropriate.

## Baseline controls

- Do not commit credentials, private keys, access tokens, or production data.
- Keep dependencies current and address Dependabot or dependency-review findings before release.
- Use least-privilege service accounts and managed secret storage for non-local environments.
- Treat local Docker credentials as development-only and rotate any credential exposed outside a developer machine.
