#!/bin/bash
# PDLC Stage Gate — blocks gh pr create and file edits without spec:approved on linked issue,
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

IS_PR_CREATE=false
IS_FILE_EDIT=false

if echo "$COMMAND" | grep -q "gh pr create"; then
  IS_PR_CREATE=true
elif [ -n "$FILE_PATH" ]; then
  IS_FILE_EDIT=true
fi

if [ "$IS_PR_CREATE" != "true" ] && [ "$IS_FILE_EDIT" != "true" ]; then
  exit 0
fi

BRANCH=$(git branch --show-current 2>/dev/null || echo "")

if echo "$BRANCH" | grep -qE "^hotfix/"; then
  exit 0
fi

ISSUE_NUM=$(echo "$BRANCH" | grep -oE '[0-9]+' | head -1)

if [ -z "$ISSUE_NUM" ]; then
  if [ "$IS_FILE_EDIT" = "true" ]; then
    exit 0
  fi
  echo "❌ PDLC Stage Gate: Cannot determine issue from branch '$BRANCH'." >&2
  echo "   Use: feat/<issue-number>-<description> or hotfix/<issue-number>-<description>" >&2
  exit 2
fi

LABELS=$(gh issue view "$ISSUE_NUM" --json labels --jq '[.labels[].name] | join(" ")' 2>/dev/null)
if [ $? -ne 0 ] || [ -z "$LABELS" ]; then
  echo "❌ PDLC Stage Gate: Could not fetch labels for issue #$ISSUE_NUM." >&2
  echo "   Missing condition: spec:approved" >&2
  echo "   Next step: verify gh auth and issue number, then have PM add spec:approved." >&2
  exit 2
fi

if echo "$LABELS" | grep -qw "spec:approved"; then
  exit 0
fi

STAGE=$(echo "$LABELS" | tr ' ' '\n' | grep "^stage:" | head -1 || echo "none")

if [ "$IS_PR_CREATE" = "true" ]; then
  echo "❌ PDLC Stage Gate: PR creation blocked — issue #$ISSUE_NUM missing spec:approved." >&2
  echo "   Current stage: $STAGE" >&2
  echo "   Missing condition: spec:approved (set by PM after reviewing spec in issue body)" >&2
  echo "   Next step: complete spec → stage:approval → wait for PM to add spec:approved." >&2
  echo "   Emergency bypass: rename branch to hotfix/<issue-number>-<description>." >&2
else
  echo "❌ PDLC Stage Gate: File edit blocked — issue #$ISSUE_NUM missing spec:approved." >&2
  echo "   Current stage: $STAGE" >&2
  echo "   Missing condition: spec:approved (set by PM after reviewing spec in issue body)" >&2
  echo "   Next step: complete spec → stage:approval → wait for PM to add spec:approved." >&2
  echo "   Emergency bypass: rename branch to hotfix/<issue-number>-<description>." >&2
fi
exit 2
