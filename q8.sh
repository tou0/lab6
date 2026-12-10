#!/usr/bin/env bash
# q8: merge the Q12345 pull request into main (branch is kept)
set -euo pipefail
OWNER="$(gh api user -q .login)"
REPO="$OWNER/lab6"
SSH_URL="${SSH_URL:-git@github.com:$REPO.git}"

# --merge = merge commit ("Merge pull request #N"); no --delete-branch: Q12345 must stay
gh pr merge Q12345 -R "$REPO" --merge

gh pr list -R "$REPO" --state merged --head Q12345 --json number,title,state \
  --jq '.[] | "PR #\(.number) \(.title): \(.state)"'
