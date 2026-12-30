# Plan — #222 Merge Gate and auto-merge

Approach: option A. No bot approval; a Merge Gate check that asks for the PM's `human-approved` label only for `risk:high` issues or CODEOWNERS paths, and turns on auto-merge otherwise.

## Files
- `.github/workflows/auto-approve.yml` (removed)
- `templates/.github/workflows/auto-approve.yml` (removed)
- `.github/workflows/merge-gate.yml`
- `templates/.github/workflows/merge-gate.yml`
- `templates/.github/workflows/agentic-metrics.yml`
- `bin/cli.js`
- `docs/flow.md`
- `docs/pdlc.md`
- `templates/full/docs/pdlc.md`
- `templates/full/CLAUDE.md`

## Steps
1. Remove `auto-approve.yml` (root and template).
2. `merge-gate.yml`: read linked issues and CODEOWNERS (gitignore-style patterns), fail until `human-approved` when needed, else enable squash auto-merge, preferring PROJECT_TOKEN so the merge triggers push workflows.
3. CLI: final list of required checks and `allow_auto_merge=true` on the repository.
4. Pulse: weekly sample of up to 3 merged PRs without PM sign-off.
5. Docs: Gate 3 only when needed.
