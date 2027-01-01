# Plan — #237 Review Verifier sees the changed files

1. Build `FILES` with `git diff --name-status "$BASE...$HEAD"` and put it in the prompt under `CHANGED FILES`.
2. Raise the diff cap to `MAX_DIFF=60000`.
3. When the diff is cut, add `CUT_NOTE` telling the model not to report anything as missing when `CHANGED FILES` shows it.
4. Same change in the template workflow.

## Files
- `.github/workflows/review-verifier.yml`
- `templates/.github/workflows/review-verifier.yml`
- `docs/specs/237-verifier-truncation/spec.md`
- `docs/specs/237-verifier-truncation/plan.md`
