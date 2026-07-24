# Scripts

`scripts/` is reserved for small, deterministic repository automation that cannot be expressed clearly as an npm script. Scripts must be cross-platform where practical, documented in the root README, non-interactive in CI, and safe to rerun.

Do not place application behavior, one-off local hacks, credentials, or deployment secrets here. No custom automation script is required at the foundation stage.
