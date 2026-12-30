# Review Policy

This file tells every reviewer, human or agent, what blocks a merge and what does not. Edit it when a review finds something it should have caught, or flags something it should have let through.

## Blocks the merge

- A bug: the code does something other than the spec says, or fails on an edge case the spec lists.
- Security: secrets in code or logs, injection, missing authorization, unsafe input handling.
- An acceptance criterion that the diff does not cover.
- A violation of an invariant in `AGENTS.md`.
- Tests missing for new behavior, or tests that were deleted or skipped to pass.

## Necessary polish (fixed once, in a single `polish:` commit)

- A name that hides what the code does.
- Duplicated logic that the diff introduced.
- Dead code, commented-out code, or debug output left behind.
- A missing test for a branch the diff added.

## Does not count

- Personal style or taste.
- Anything a linter or formatter already enforces.
- Refactors outside the files the plan lists.
- "Could be more generic" when the spec does not ask for it.
