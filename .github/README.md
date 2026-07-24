# GitHub Automation

This folder contains repository governance and automation.

- `workflows/ci.yml` validates formatting and linting for every pull request and protected-branch push.
- `workflows/dependency-review.yml` reviews dependency changes in pull requests.
- `dependabot.yml` schedules dependency update pull requests.
- `pull_request_template.md` standardizes review context.

Deployment workflows are intentionally absent until an application and target environment have been approved.
