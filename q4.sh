#!/usr/bin/env bash
# q4: remove the collaborator, then test that they can NOT push any more
set -euo pipefail
OWNER="$(gh api user -q .login)"
REPO="$OWNER/lab6"
SSH_URL="${SSH_URL:-git@github.com:$REPO.git}"
# usage: ./q4.sh <collaborator-username>
# Optional: COLLAB_TOKEN=<collaborator's token> for the push test
COLLAB="${1:-${COLLAB:-}}"
[ -n "$COLLAB" ] || { echo "usage: $0 <collaborator-username>"; exit 1; }

# remove the collaborator (also cancel a pending invite, if any)
gh api -X DELETE "repos/$REPO/collaborators/$COLLAB" --silent || true
INVITE_ID=$(gh api "repos/$REPO/invitations" --jq ".[] | select(.invitee.login==\"$COLLAB\") | .id")
[ -z "$INVITE_ID" ] || gh api -X DELETE "repos/$REPO/invitations/$INVITE_ID" --silent

if gh api "repos/$REPO/collaborators/$COLLAB" --silent 2>/dev/null; then
  echo "ERROR: $COLLAB is still a collaborator"; exit 1
fi
echo "REMOVED: $COLLAB is no longer a collaborator"
echo "collaborators now: $(gh api "repos/$REPO/collaborators" --jq '[.[].login] | join(", ")')"

# clean up the branch used by the push test in q3 (owner's token)
gh api -X DELETE "repos/$REPO/git/refs/heads/collab-test" --silent 2>/dev/null || true

# test that the collaborator can NOT push any more
if [ -z "${COLLAB_TOKEN:-}" ]; then
  echo "To test: $COLLAB tries 'git push' on a clone of $REPO -> must be refused (403)"
  echo "(or re-run with COLLAB_TOKEN=<token of $COLLAB>)"
  exit 0
fi
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
git clone -q "$SSH_URL" "$TMP/lab6"; cd "$TMP/lab6"
git -c commit.gpgsign=false commit -q --allow-empty -m "second push test by $COLLAB"
AUTH=$(printf 'x-access-token:%s' "$COLLAB_TOKEN" | base64 -w0)
if git -c credential.helper= -c http.extraheader="AUTHORIZATION: basic $AUTH" \
     push -q "https://github.com/$REPO.git" HEAD:refs/heads/collab-denied 2>/dev/null; then
  echo "ERROR: $COLLAB could still push!"; exit 1
fi
echo "PUSH REFUSED for $COLLAB (as expected)"
