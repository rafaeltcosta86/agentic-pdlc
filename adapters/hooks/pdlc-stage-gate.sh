#!/bin/bash
# PDLC Stage Gate — blocks gh pr create until the linked issue has spec:approved,
# and blocks the agent from applying labels that only the PM may apply.
# Bypass: branch prefix hotfix/ skips all checks.

INPUT=$(cat)
# Claude Code sends the tool call as {"tool_input": {"command": ..., "file_path": ...}}.
# Top-level fields are kept as a fallback for older callers.
COMMAND=$(echo "$INPUT" | node -e "const d=JSON.parse(require('fs').readFileSync(0)); const t=d.tool_input||{}; console.log(t.command || d.command || '')" 2>/dev/null || echo "")
FILE_PATH=$(echo "$INPUT" | node -e "const d=JSON.parse(require('fs').readFileSync(0)); const t=d.tool_input||{}; console.log(t.file_path || d.file_path || '')" 2>/dev/null || echo "")

# Exit code 2 is the only code that blocks a tool call in Claude Code; the reason goes to stderr.
block() { echo "$1" >&2; exit 2; }

# Labels that only the human PM may apply or remove.
PROTECTED_LABELS='spec:approved|human-approved|risk:low|risk:high'
if echo "$COMMAND" | grep -qE "$PROTECTED_LABELS"; then
  if echo "$COMMAND" | grep -qE 'gh (issue|pr) (edit|create)[^|;&]*(--add-label|--remove-label|--label|-l )' \
     || { echo "$COMMAND" | grep -qE 'gh api[^|;&]*labels' && echo "$COMMAND" | grep -qE 'gh api[^|;&]*(-f |-F |--field|--raw-field|--input|-X|--method)'; }; then
    block "❌ PDLC Stage Gate: spec:approved, human-approved, risk:low and risk:high are applied by the PM only.
   Ask the PM to apply the label. Do not apply or remove it yourself."
  fi
fi

if ! echo "$COMMAND" | grep -q "gh pr create"; then
  exit 0
fi

BRANCH=$(git branch --show-current 2>/dev/null || echo "")

if echo "$BRANCH" | grep -qE "^hotfix/"; then
  echo "✅ PDLC: Hotfix branch — stage gate bypassed."
  exit 0
fi

ISSUE_NUM=$(echo "$BRANCH" | grep -oE '[0-9]+' | head -1)

if [ -z "$ISSUE_NUM" ]; then
  echo "❌ PDLC Stage Gate: Cannot determine issue from branch '$BRANCH'." >&2
  echo "   Use: feat/<issue-number>-<description> or hotfix/<issue-number>-<description>" >&2
  exit 2
fi

LABELS=$(gh issue view "$ISSUE_NUM" --json labels --jq '[.labels[].name] | join(" ")' 2>/dev/null || echo "")

if echo "$LABELS" | grep -qw "spec:approved" || echo "$LABELS" | grep -qw "stage:development" || echo "$LABELS" | grep -qw "human-approved"; then
  echo "✅ PDLC: Issue #$ISSUE_NUM approved — gate passed."
  exit 0
fi

STAGE=$(echo "$LABELS" | tr ' ' '\n' | grep "^stage:" | head -1 || echo "none")
echo "❌ PDLC Stage Gate: Issue #$ISSUE_NUM is not approved." >&2
echo "   Current stage: $STAGE" >&2
echo "   Required: spec:approved OR stage:development OR human-approved label on the issue." >&2
echo "   Emergency bypass: rename branch to hotfix/<issue-number>-<description>." >&2
exit 2
