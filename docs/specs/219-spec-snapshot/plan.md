# Plan — #219 Spec snapshot in the PR

Approach: option B from the brainstorming comment. The agent copies the approved spec into the PR as its first commit; a `Spec Snapshot` check requires the file and comments when it drifts from the issue body. Nothing is committed directly to `main`.

## Files
- `.github/workflows/spec-snapshot.yml`
- `templates/.github/workflows/spec-snapshot.yml`
- `bin/cli.js`
- `AGENTS.md`
- `templates/full/AGENTS.md`
- `templates/lite/AGENTS.md`
- `adapters/claude-code/skill.md`
- `docs/pdlc.md`
- `templates/full/docs/pdlc.md`

## Steps
1. Check workflow: read linked issues from `Closes #N`, skip `hotfix` and `type:spike`, require `docs/specs/<N>-*/spec.md`, comment once (updated in place) when it differs from the issue body.
2. Add `Spec Snapshot` to the required checks the CLI sets for `--agentic`.
3. Document the first-commit step for agents and in the Definition of Done.

`docs/flow.md` is left out on purpose: three open PRs already change it.
