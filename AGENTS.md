# agentic-pdlc — AI Agent Instructions

This template is the contract between the project and any external AI agent 
(Claude Code, Cursor, Copilot, Gemini CLI, Codex, etc.). Read this before committing any change.

## Project Overview

The Agentic PDLC Framework is a lightweight, universal boilerplate that standardizes how your AI assistants (Claude, Cursor, Copilot, etc.) interpret tasks, respect your project's rules, and collaborate seamlessly from an idea to production.

**Structure:**
Markdown documentation and GitHub Actions YAMLs.

## Before Any Change

```bash
git fetch origin && git checkout main && git pull
```

Always start from the current `main` HEAD. Never work over stale snapshots.

## Invariants / Non-negotiable business rules

1. **Keep it Lightweight & Universal**: Never introduce complex scripts (Node, Python, Bash) if a simple Markdown instruction or standard GitHub Action step suffices. The framework must remain easy for solo developers to adopt regardless of their tech stack.
2. **Template Purity**: Never remove `{{SCREAMING_SNAKE_CASE}}` placeholders from the files inside the `templates/` folder. They must remain intact for the Setup Mode replacement logic to work. Exception: a placeholder of retired configuration (for example `{{IMPLEMENTATION_AGENT}}` after Jules was removed) may be removed together with the setup logic that filled it.
3. **No Placeholders in Root**: Conversely, files in the root (like `README.md` or `SETUP.md`) are for human readers on GitHub. Never leave unreplaced template variables in root documents.

## Mandatory Workflow

0. **Identity**: Always prefix your GitHub comments with `🤖 **Agent:** ` to distinguish yourself.
1. **Stage Check**: Before applying any label or taking any action, run `gh issue view <N> --json labels,title` to determine the issue's current stage. State: *"Issue #N — [title] — is currently at `<stage>`. Requesting confirmation to advance to `<next>`."* Wait for an explicit stage-advancement signal in this conversation turn. A prioritization signal ("work on X", "tackle X next") does **not** count as confirmation — only an explicit signal counts (e.g. "start brainstorming", "yes advance", "go"). **Exceptions — skip this step and proceed directly**:
   - `spec:approved` → begin implementation (gate already passed)
   - `stage:development` → issue is in the build loop (code + tests); do not intervene unless explicitly asked to fix a specific problem. `stage:testing` is a legacy label: treat it like `stage:development` and never apply it.
   - `stage:approval` → spec already written; wait for PM to add `spec:approved` before doing anything
2. **Initial State**: Apply the `stage:brainstorming` label using the GitHub CLI (`gh issue edit <N> --add-label "stage:brainstorming"`). **Exception — pre-spec'd issue**: if the issue body already contains all required spec sections (`## Problem`, `## Solution`, `## Acceptance Criteria`, `## Edge Cases`, `## Out of Scope`, `## Files to Modify`) — all present and non-empty — apply `stage:approval` directly in a single call instead, skipping `stage:brainstorming` and `stage:detailing`.
3. Read the issue entirely — understand its type (US/BUG/TASK/SPIKE) and the Acceptance Criteria.
4. Read `docs/pdlc.md` — understand the PDLC and the Definition of Done in this project.
5. Read all files mentioned in the issue's technical context.
5a. **Spec snapshot**: the first commit of the branch copies the approved spec to `docs/specs/<N>-<slug>/spec.md` (`gh issue view <N> --json body --jq .body`). Solo projects keep the intent (problem, options, chosen option) as a section at the top of the same file.
5b. **Plan**: the second commit adds `docs/specs/<N>-<slug>/plan.md`, before any code, with a `## Files` section listing every file you will change (tests included). If the issue has `risk:high`, stop here and ask the PM to review the plan.
6. Implement the **minimum viable change** that satisfies the ACs — do not refactor beyond scope.
7. Run tests: `echo "No tests/build needed."`
8. Run typecheck: `echo "No typecheck needed."`
8a. **Polish**: before the PR, review the diff in a fresh context against `REVIEW.md` and apply only its "Necessary polish" items, in at most one `polish:` commit. In Claude Code, run the `polisher` subagent (`.claude/agents/polisher.md`); elsewhere, start a new session with no history of the build and give it the same instructions. Blocking problems go back to the build, not into the polish commit.
9. Create a Pull Request with `Closes #N` in the body — automation moves the board.

## Incidents

Issues labeled `type:incident` carry a severity. **Grave**: open a minimal `hotfix/<N>-<slug>` fix only when the PM asks, then open a new issue for the root cause that starts at Gate 1. **Not grave**: run the normal flow from Gate 1. No severity marked: treat as not grave and ask the PM.

## Spec Format

When writing or rewriting an issue body during detailing, include ALL sections below. Omitting any section blocks `stage:approval`.

```
## Problem
[1-3 sentences. What fails. Who affected. Measured impact.]

## Sprint Goal / Success Metrics
| Metric | Baseline | Target | When |
|--------|----------|--------|------|

## Solution
[Behavioral description of what is built. No implementation details.]

## Acceptance Criteria
**AC1 — [name]**
- Given [precondition]
- When [action]
- Then [outcome]

## Edge Cases
- EC1: [condition] → [expected behavior]

## Out of Scope
- [item] — reason

## Non-Functional Requirements
- Performance: [metric with number]
- Security: [constraint]
- Reliability: [constraint]
> For pure docs/markdown issues with zero runtime behavior, include the NFRs section and state "N/A".

## Files to Modify
- `path/to/file` — what changes
```

## Risk Labels (PM only)

The PM may mark an issue with a risk label. Agents never apply or remove `risk:*`, `spec:approved` or `human-approved` — the PreToolUse hook blocks it.

| Label | Gate 1 (option) | Gate 2 (spec) | PR |
|---|---|---|---|
| `risk:low` | Agent picks the option, records why in the brainstorming comment, and continues | `risk-gate.yml` applies `spec:approved` once every required section is filled | Normal flow |
| none | PM picks | PM applies `spec:approved` | Normal flow |
| `risk:high` | PM picks | PM applies `spec:approved` | PM reviews before merge |

If both risk labels are present, `risk:high` wins.

## What NOT to do

- Never commit directly to `main`.
- Never open a PR without passing the tests.
- Never implement beyond the immediate scope of the issue.
- Never create future-proofing abstractions for hypothetical features.


## Project Standards

- **Tests:** `echo "No tests/build needed."`
- **Lint/Types:** `echo "No tests/build needed."`
- **Typecheck:** `echo "No typecheck needed."`
- **Build:** `echo "No tests/build needed."`
- **Canonical secret name:** `PROJECT_TOKEN` (not `PROJECT_PAT`) — use this in all workflow files, both live and templates
