#!/usr/bin/env bash
# q2: add a collaborator to lab6 (the collaborator receives an invite)
set -euo pipefail
OWNER="$(gh api user -q .login)"
REPO="$OWNER/lab6"
SSH_URL="${SSH_URL:-git@github.com:$REPO.git}"
# usage: ./q2.sh <collaborator-github-username>   (or COLLAB=<username> ./q2.sh)
COLLAB="${1:-${COLLAB:-}}"
[ -n "$COLLAB" ] || { echo "usage: $0 <collaborator-username>"; exit 1; }

# permission=push means "write" access
gh api -X PUT "repos/$REPO/collaborators/$COLLAB" -f permission=push \
  --jq '"invite sent to \(.invitee.login) (permission: \(.permissions))"'

echo "--- pending invitations on $REPO:"
gh api "repos/$REPO/invitations" \
  --jq '.[] | "invite #\(.id) -> \(.invitee.login) (\(.permissions))"'
