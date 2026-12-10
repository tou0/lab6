#!/usr/bin/env bash
# q1: create a new PUBLIC repo called lab6 with the gh cli
set -euo pipefail
OWNER="$(gh api user -q .login)"
REPO="$OWNER/lab6"
SSH_URL="${SSH_URL:-git@github.com:$REPO.git}"

gh repo create lab6 --public --add-readme --description "DevOps lab6: gh cli"

# check it is PUBLIC
echo "lab6 visibility: $(gh repo view "$REPO" --json visibility -q .visibility)"
gh repo view "$REPO" --json url,visibility,defaultBranchRef
