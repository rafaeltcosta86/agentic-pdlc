# Plan — #221 REVIEW.md, verifier and polisher

Approach: option A. One review policy file, a blocking verifier in CI on another model, and a local polisher in a fresh context.

## Files
- `REVIEW.md`
- `templates/REVIEW.md`
- `.github/workflows/review-verifier.yml`
- `templates/.github/workflows/review-verifier.yml`
- `adapters/claude-code/agents/polisher.md`
- `bin/cli.js`
- `tests/cli.test.js`
- `AGENTS.md`
- `templates/full/AGENTS.md`
- `templates/lite/AGENTS.md`
- `templates/full/CLAUDE.md`
- `docs/pdlc.md`
- `templates/full/docs/pdlc.md`

## Steps
1. `REVIEW.md` with three lists: blocks, necessary polish, does not count.
2. `review-verifier.yml` modeled on the QA Agent: Gemini (`GEMINI_API_KEY`, model from `vars.GEMINI_MODEL`, default `gemini-flash-latest`), 3 attempts, labels `review:passed` / `review:needs-work` / `infra:review-broken`; `hotfix` reports without blocking. The verdict is also written as the commit status `review-verifier/verdict` on the head SHA; runs for events that need no new review (other labels, bot edits) repeat that status and wait while it is missing or pending, so they never repeat an older commit's PASS.
3. Polisher subagent: reads only REVIEW.md, spec, plan and diff; one `polish:` commit at most.
4. CLI installs REVIEW.md and the polisher without overwriting, and creates the three labels.
5. Adding the verifier to the required checks is left to #222 (PR #235), which sets the final list; the spec's Out of Scope records this.
