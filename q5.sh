#!/usr/bin/env bash
# q5: create the issue (title, body, assignee, label) with the gh cli
set -euo pipefail
OWNER="$(gh api user -q .login)"
REPO="$OWNER/lab6"
SSH_URL="${SSH_URL:-git@github.com:$REPO.git}"

# 'enhancement' is a default label; create it only if it is missing
gh label create enhancement --color a2eeef --description "New feature or request" -R "$REPO" 2>/dev/null || true

gh issue create -R "$REPO" \
  --title "create helloworld echo file" \
  --body "echo hello Pearse from lab6" \
  --assignee "@me" \
  --label enhancement

gh issue list -R "$REPO" --json number,title,body,assignees,labels \
  --jq '.[] | "#\(.number) \(.title) | body: \(.body) | assignee: \(.assignees[0].login) | label: \(.labels[0].name)"'
