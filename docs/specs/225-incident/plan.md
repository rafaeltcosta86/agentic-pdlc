# Plan — #225 Incident template and production gate

Approach: option A. Incident template with severity, the two-path flow in the docs, and an optional `producao` environment offered by the CLI.

## Files
- `templates/.github/ISSUE_TEMPLATE/incident.md`
- `.github/ISSUE_TEMPLATE/incident.md`
- `bin/cli.js`
- `docs/flow.md`
- `docs/pdlc.md`
- `templates/full/docs/pdlc.md`
- `AGENTS.md`
- `templates/full/AGENTS.md`
- `templates/lite/AGENTS.md`

## Steps
1. Incident template (Severity, What happened, Impact, Diagnosis, Problem, Solution) with `type:incident`.
2. CLI creates `type:incident` and, in `--agentic` setup, asks before creating `producao` with the owner as required reviewer; failure prints the manual path and does not stop setup.
3. Docs: the two paths by severity.

The `tests/cli.test.js` change in the spec was dropped: labels are not covered by the existing tests, and the environment step needs a live repo.
