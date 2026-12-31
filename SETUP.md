# Setup Guide — Agentic PDLC Framework

Step-by-step guide to applying the framework to a new project.
Estimated time: 2-3 hours (including GitHub Projects setup).

---

## Prerequisites

- Target repository on GitHub (Public or GitHub Pro for branch protection)
- `gh` CLI installed and authenticated
- GitHub Projects enabled on your account/organization
- Implementation agent connected to the repository (e.g., Jules: github.com/google-labs/jules)

> **Jules users:** After installing the Jules GitHub App at [github.com/settings/installations](https://github.com/settings/installations), set `JULES_ENABLED=true` at **repo → Settings → Variables → Actions** to enable Jules dispatch. If this variable is absent, agent comments are silently skipped — no false "dispatched" messages.

---

## Step 1 — Create the GitHub Project Board

```bash
# Create the project
gh api graphql -f query='
mutation($owner: ID!, $title: String!) {
  createProjectV2(input: {ownerId: $owner, title: $title}) {
    projectV2 { id }
  }
}' -f owner="YOUR_USER_NODE_ID" -f title="PDLC — Project Name"
```

To get your user node ID:
```bash
gh api graphql -f query='{ viewer { id } }' --jq '.data.viewer.id'
```

After creation, **add the 10 columns** via the GitHub Projects UI or API.
Note down the `PROJECT_ID` and the `STATUS_FIELD_ID` for future steps.

---

## Step 2 — Create the Repository Labels

```bash
REPO="owner/repo"
gh label create "spec:approved"          --repo $REPO --color "0e8a16" --description "Spec approved — agent can implement"
gh label create "pr:in-review"           --repo $REPO --color "e4e669" --description "PR awaiting code review"
gh label create "pr:approved"            --repo $REPO --color "0e8a16" --description "PR approved, ready for merge"
gh label create "architecture-violation" --repo $REPO --color "d93f0b" --description "Invariant violation detected by CI"
```

---

## Step 3 — Scaffold the Framework Files

Instead of manually copying templates around, you can interactively inject the framework into your project using our open-source NPM tool.

Run the following command in the root of your project:

```bash
npx create-agentic-pdlc
```

The CLI will:
1. Ask you which AI Agent you use (Claude Code, Cursor, etc.).
2. Copy the system instructions pointing to our interactive Setup Mode.
3. Automatically install the base templates into your project.

Once the CLI finishes, it will instruct you to open your AI agent and run the **Setup Mode**. Your AI agent will then ask you the required project variables interactively and generate `AGENTS.md`, `docs/pdlc.md`, and the GitHub Actions for you!

---

## Step 4 — Configure GitHub Secrets

In the target repository: Settings → Secrets → Actions

| Secret | Description |
|---|---|
| `PROJECT_TOKEN` | GitHub PAT with `repo` + `project` scopes |
| `GEMINI_API_KEY` | Google AI Studio API key, used by the Review Verifier and the QA Agent (a model from another vendor than the agent that writes the code). Optional repository variable `GEMINI_MODEL` overrides the default `gemini-flash-latest`. |

---

## Step 5 — Activate Branch Protection on `main`

Requires a public repository or GitHub Pro:

```bash
gh api repos/OWNER/REPO/branches/main/protection \
  --method PUT \
  --input - <<'EOF'
{
  "required_status_checks": {
    "strict": true,
    "checks": [{"context": "Sentinel / CI"}]
  },
  "enforce_admins": false,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "dismiss_stale_reviews": true
  },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
EOF
```

---

## Step 6 — Commit Artifacts

```bash
git add AGENTS.md docs/pdlc.md .github/workflows/
git commit -m "chore: setup agentic-pdlc framework"
git push
```

---

## Step 7 — Ignite the Backlog

Forget heavy templates and CLI commands. Just drop your raw idea and let the AI do the heavy lifting:

1. Open your **GitHub Project** board.
2. Under the **Idea** column, click **`+ Add item`**.
3. Type your feature title and hit **Enter**.
4. Select **Blank issue**.
5. In the right sidebar, add a brief description of what you want.
6. Ask your AI Assistant to read the issue and write the full specification!

Your AI will handle the refinement and automatically move it to the `Specification` stage.

---

## (Optional) Architecture Violation Integration

If your project uses an automated architecture auditing tool (e.g., a CI job that creates issues with an `architecture-violation` label), you can easily integrate it with your project board.

Simply open `.github/workflows/project-automation.yml` and uncomment the `move-violation-to-board` job in the `jobs` section. This will automatically move any issues labeled with `architecture-violation` to the `Idea` column on your board.

---

## (Optional) AI QA Agent Integration (Variant B)

If you use an AI QA Agent (e.g., QAWolf, a secondary AI script) to test your PRs before Code Review, you can switch to **Variant B**.

Simply open `.github/workflows/project-automation.yml`:
1. In the `move-card-on-pr-open` job, change the PR destination from `STATUS_CODE_REVIEW_PR` to `STATUS_TESTING`.
2. Uncomment the `move-card-on-qa-pass` job at the bottom of the file to move tested issues to `Code Review / PR` upon receiving a `qa:pass` label.

If you don't use this, you can safely delete `templates/.github/workflows/qa-agent.yml`.

---

## (Optional) Agentic Metrics — Weekly Report

Every Sunday a `📊 Agentic Pulse` issue is created automatically in your repository with agentic-specific insights no off-the-shelf tool provides:

- **Orphan issues** — open 14+ days with no linked PR (forgotten or blocked work)
- **PR merge time trend** — week-over-week comparison (flow acceleration or slowdown)
- **Rework rate** — PRs merged without extra commit sessions (agent or human first-shot rate)
- **Unlinked PRs** — merged without `Closes #N` (traceability gaps)
- **Stage Residence Time** — included automatically if your team uses `stage:*` labels _(Milestone 2)_

The issue appears in your GitHub notifications automatically — zero extra setup, zero extra secrets.

**To activate:**

1. Copy the workflow to your repository:
   ```bash
   cp .agentic-pdlc/templates/.github/workflows/agentic-metrics.yml .github/workflows/agentic-metrics.yml
   ```
   > If the file is missing, re-run `npx create-agentic-pdlc` to update your installed templates.

2. Commit and push. The first pulse runs next Sunday, or trigger it manually:
   ```bash
   gh workflow run agentic-metrics.yml
   ```

> **No additional secrets needed.** The workflow uses the standard `GITHUB_TOKEN` and creates a `metrics:weekly` label automatically on first run.

---

## Final Verification Checklist

- [ ] Board has 10 columns fully configured
- [ ] Labels created in the repository
- [ ] `AGENTS.md` is present at the root, completely devoid of placeholders
- [ ] `docs/pdlc.md` has the correct IDs
- [ ] `project-automation.yml` is active (test with a dummy PR)
- [ ] `agent-trigger.yml` is active (test by adding `spec:approved` to an issue)
- [ ] `ci.yml` correctly runs tests and linters
- [ ] Branch protection active on `main`
- [ ] Implementation agent correctly connected to the repo
