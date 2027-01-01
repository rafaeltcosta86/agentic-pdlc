# Plan — #220 plan.md and plan adherence

Approach: option A. `plan.md` is mandatory, with a `## Files` section; the same `Spec Snapshot` check requires it; the weekly Pulse reports how many merged PRs touched only planned files.

## Files
- `.github/workflows/spec-snapshot.yml`
- `templates/.github/workflows/spec-snapshot.yml`
- `templates/.github/workflows/agentic-metrics.yml`
- `AGENTS.md`
- `templates/full/AGENTS.md`
- `templates/lite/AGENTS.md`
- `adapters/claude-code/skill.md`

## Steps
1. Extend the check: require `plan.md` with a non-empty `## Files`.
2. Pulse signal 5: for up to 10 PRs merged this week, compare changed files (outside `docs/specs/`) with the backticked paths under `## Files`.
3. Document the second-commit step and the stop for `risk:high`.

The root repo has no `agentic-metrics.yml` of its own, so only the template changes.
