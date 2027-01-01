# PDLC Flow: From Idea to Production

This document describes the full lifecycle of a card on the agentic-pdlc board — who acts at each stage, what triggers each transition, which labels are added or removed, and where human gates are required.

```mermaid
stateDiagram-v2
    direction LR
    Idea --> Brainstorming : stage:brainstorming
    Brainstorming --> Detailing : Gate 1 (PM)
    Detailing --> Approval : stage:approval
    Approval --> Development : Gate 2 (spec:approved)
    Development --> CodeReview : PR opened (tests green)
    CodeReview --> Production : Gate 3 (PR Merged)
```

---

## Roles

| Role | Responsibility |
|------|---------------|
| **PM** (human) | Selects issues for the sprint, approves brainstorm (Gate 1), approves spec (Gate 2) |
| **TL / Reviewer** (human) | Co-approves spec for technical decisions (Gate 2), reviews and approves the PR (Gate 3) |
| **Claude** | Brainstorming (context reading + approaches), spec writing — acts on PM instruction via chat or via upstream label |
| **Claude (main agent)** | Also implements the spec after Gate 2: code, tests and the PR |
| **Workflow** | All label swaps and card movements — the source of truth for board state |

> **Principle:** Every board transition must be triggered by a GitHub event (label, PR, review) processed by a workflow. Agents must never be responsible for moving cards.

---

## Step-by-Step Flow

### 💡 Idea
Issue exists in the backlog with no `stage:` label.

---

### 🧠 Brainstorming

**Trigger:** PM tells Claude to work on the issue (in chat) or applies `stage:brainstorming` directly.

**Actions:**
- Claude applies `stage:brainstorming` immediately
- Claude reads relevant code and context
- Claude posts a single comment with: (1) brief problem summary, (2) 2–3 proposed approaches with trade-offs

**Workflow:** `project-automation.yml` detects `stage:brainstorming` → moves card to Brainstorming.

**⏸ Human gate (Gate 1 — PM):** PM reads the brainstorming comment and selects an approach. This can be done:
- By telling Claude in chat (e.g., "Option A", "Go with B") — the usual way
- By commenting on the issue — then tell Claude in chat to continue, since no workflow reads the comment

**Note on implicit approval:** Selecting one option (e.g., "Option A") counts as approval. There is no workflow that watches issue comments: until Claude is told about the choice, the card stays in Brainstorming.

---

### 📐 Detail Solution ← Gate 1

**Trigger:** PM's choice in Gate 1 → Claude swaps `stage:brainstorming` → `stage:detailing` before writing the spec.

**Who works:** Claude rewrites the issue body with:
1. User story (`As… I want… So that…`)
2. Acceptance Criteria (AC1, AC2, …)
3. Files to modify

**After spec is written:** Claude swaps `stage:detailing` → `stage:approval`.

**Workflow:** `project-automation.yml` moves card to Approval.

---

### ✅ Approval

**⏸ Human gate (Gate 2 — PM + TL):** Both PM (business decisions) and TL (technical decisions) review the spec. When both are satisfied, PM adds label `spec:approved`.

**Workflow:** `agent-trigger.yml` detects `spec:approved` →
1. Removes `stage:approval`
2. Adds `stage:development`
3. Moves the card to Development

**Workflow:** `project-automation.yml` moves card to Development.

---

### ⚙️ Development (build + tests)

**Who works:** The same agent that wrote the spec implements it, strictly within the Acceptance Criteria.

**Tests are part of the build loop:** the agent runs the test suite and typecheck as it works. There is no separate Testing stage or `stage:testing` label.

**When tests pass:** Agent opens a PR with `Closes #N` in the body and the test evidence in the description.

**Workflow:** `project-automation.yml` detects PR opened → moves linked issue to Code Review, adds `pr:in-review` label to the PR.

---

### 👁 Code Review ← Gate 3

**Agent reviewers first:** Review Verifier (blocks only for `REVIEW.md` "Blocks the merge" items), QA Agent (acceptance criteria) and CodeRabbit run on every PR.

**⏸ Human gate (Gate 3 — PM), only when needed:** `merge-gate.yml` asks for the PM when a linked issue is `risk:high` or the PR touches a `CODEOWNERS` path. The PM signs off by adding `human-approved` to the PR (a label, because in solo projects the PR author and the PM are the same account). Otherwise Merge Gate turns on auto-merge, and the PR merges when the required checks pass. The weekly Pulse lists up to 3 merged PRs for the PM to read after the fact.

**Workflow:** `project-automation.yml` detects `pull_request_review: approved` → moves card to Production upon merge. Adds `pr:approved` label to the PR.

---

### 🚀 Production

**Who acts:** PM or TL merges the PR.

**Workflow:** `project-automation.yml` detects PR merged → moves card to Production.

> **Note:** There is no separate "Merge" column. Review and merge happen in tight sequence in practice, and a transient column adds no visibility value.

---

### 🚨 Incidents

An incident goes back into the cycle; it is not fixed inside a separate stage. The PM sets the severity in the `incident` issue template:

- **Grave** (production down, wrong data, security): a minimal fix on `hotfix/<N>-<slug>`, which skips the spec gates, plus a new issue for the root cause that enters Gate 1.
- **Not grave**: the incident issue itself follows the full cycle from Gate 1.

If no severity is marked, the agent treats it as not grave and asks the PM.

---

## Label Reference

| Label | Added by | Removed by |
|-------|----------|------------|
| `stage:brainstorming` | Claude | Claude (after Gate 1) |
| `stage:detailing` | Claude (after Gate 1) | Claude |
| `stage:approval` | Claude | `agent-trigger.yml` |
| `stage:development` | `agent-trigger.yml` | `project-automation.yml` (on PR open or issue close) |
| `spec:approved` | PM (human) | — |
| `pr:in-review` | `project-automation.yml` | `project-automation.yml` |
| `pr:approved` | `project-automation.yml` | — |

---

## Human Gates Summary

| Gate | Who | Trigger | What they decide |
|------|-----|---------|-----------------|
| **Gate 1** | PM | Comment on brainstorming issue | Which approach to pursue |
| **Gate 2** | PM + TL | Add `spec:approved` label | Whether the spec is correct and complete |
| **Gate 3** | PM, only for `risk:high` or `CODEOWNERS` paths | `human-approved` label on the PR | Whether the change can merge |

---

## Known Risk: Autonomous Agents and Informal Comments

Implementation agents often monitor issue comments and can act on informal instructions (e.g., "@agent fix this") — bypassing Gates 1 and 2. This behavior is controlled by the agent's platform and cannot be prevented via GitHub Actions.

**Mitigation:** The effective code quality gate is Gate 3 (PR review + mandatory CI). Never comment directly on issues to instruct the agent outside the `spec:approved` flow.

See [issue #11](https://github.com/rafaeltcosta86/agentic-pdlc/issues/11) for full context.

> **Legacy label:** `stage:testing` is no longer applied. Workflows still accept it so issues in older installs keep moving.
