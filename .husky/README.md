# Git Hooks

Husky manages local Git hooks that reinforce repository quality before changes leave a developer workstation.

- `pre-commit` runs staged-file formatting and lint checks through lint-staged.
- `commit-msg` validates the message against Conventional Commits.

Hooks complement, but never replace, the GitHub Actions checks. Do not bypass them except when diagnosing hook infrastructure; CI remains the required merge gate.
