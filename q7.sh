#!/usr/bin/env bash
# q7: create a pull request to merge Q12345 into main
set -euo pipefail
OWNER="$(gh api user -q .login)"
REPO="$OWNER/lab6"
SSH_URL="${SSH_URL:-git@github.com:$REPO.git}"

gh pr create -R "$REPO" --base main --head Q12345 \
  --title "Add gh cli scripts for q1-q5" \
  --body "Adds the scripts answering q1 q2 q3 q4 q5 (create repo, add/remove collaborator, create issue)."

gh pr list -R "$REPO" --head Q12345
