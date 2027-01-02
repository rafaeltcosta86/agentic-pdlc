# Plan — #241 Stage Gate re-runs when spec:approved is added

1. New job `recheck-stage-gate` in `agent-trigger.yml`, only for the `spec:approved` label, with `actions: write` and `pull-requests: read`.
2. It lists open PRs whose body has `Closes/Fixes/Resolves #N` for this issue (word boundary, so #23 does not match #239).
3. Fork PRs are only logged (no re-run with secrets).
4. For each PR, it finds the latest `PDLC Stage Gate` run (`pdlc-stage-gate.yml`) on the PR head SHA and re-runs it when it is completed and not successful. A run still in progress, or none, is logged and left alone.
5. Same change in the template.

## Files
- `.github/workflows/agent-trigger.yml`
- `templates/.github/workflows/agent-trigger.yml`
- `docs/specs/241-stage-gate-recheck/spec.md`
- `docs/specs/241-stage-gate-recheck/plan.md`
