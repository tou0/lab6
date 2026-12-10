#!/usr/bin/env bash
# q3: check that the collaborator accepted the invite, then test that they can push
set -euo pipefail
OWNER="$(gh api user -q .login)"
REPO="$OWNER/lab6"
SSH_URL="${SSH_URL:-git@github.com:$REPO.git}"
# usage: ./q3.sh <collaborator-username>
# Optional: COLLAB_TOKEN=<personal access token (repo scope) of the collaborator>
#   -> the script accepts a pending invite and does the push test for the collaborator.
COLLAB="${1:-${COLLAB:-}}"
[ -n "$COLLAB" ] || { echo "usage: $0 <collaborator-username>"; exit 1; }

# 1. pending invitation? (it disappears from this list once accepted)
INVITE_ID=$(gh api "repos/$REPO/invitations" --jq ".[] | select(.invitee.login==\"$COLLAB\") | .id")
if [ -n "$INVITE_ID" ]; then
  echo "invite #$INVITE_ID for $COLLAB is still PENDING"
  if [ -n "${COLLAB_TOKEN:-}" ]; then
    GH_TOKEN="$COLLAB_TOKEN" gh api -X PATCH "/user/repository_invitations/$INVITE_ID" --silent
    echo "invite accepted as $COLLAB"
  else
    echo "$COLLAB must accept the invite (email / github.com/notifications), then re-run."
    exit 0
  fi
fi

# 2. accepted? -> this call succeeds (204) only for a collaborator
if gh api "repos/$REPO/collaborators/$COLLAB" --silent 2>/dev/null; then
  echo "ACCEPTED: $COLLAB is a collaborator of $REPO"
  gh api "repos/$REPO/collaborators/$COLLAB/permission" --jq '"permission: \(.permission)"'
  echo "collaborators: $(gh api "repos/$REPO/collaborators" --jq '[.[].login] | join(", ")')"
else
  echo "NOT a collaborator yet"; exit 1
fi

# 3. test that the collaborator can push (needs the collaborator's token)
if [ -z "${COLLAB_TOKEN:-}" ]; then
  echo "To test the push, $COLLAB runs: git clone $SSH_URL && cd lab6 && echo hi > t.txt && git add t.txt && git commit -m t && git push"
  echo "(or re-run with COLLAB_TOKEN=<token of $COLLAB>)"
  exit 0
fi
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
git clone -q "$SSH_URL" "$TMP/lab6"; cd "$TMP/lab6"
git -c commit.gpgsign=false commit -q --allow-empty -m "push test by $COLLAB"
AUTH=$(printf 'x-access-token:%s' "$COLLAB_TOKEN" | base64 -w0)
git -c credential.helper= -c http.extraheader="AUTHORIZATION: basic $AUTH" \
  push -q "https://github.com/$REPO.git" +HEAD:refs/heads/collab-test
echo "PUSH OK: $COLLAB pushed branch collab-test to $REPO"
gh api "repos/$REPO/branches/collab-test" --jq '"branch collab-test at \(.commit.sha[0:7]) by \(.commit.commit.author.name)"'
