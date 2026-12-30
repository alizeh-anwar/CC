#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
REPO=${1:-test-repo}
IP=$(terraform -chdir=terraform output -raw public_ip)
PASS=$(ssh -i ~/.ssh/project3 ubuntu@"$IP" "sudo grep '^GITEA_ADMIN_PASSWORD=' /opt/gitea/.env | cut -d= -f2")
AUTH=$(printf 'gitadmin:%s' "$PASS" | base64 -w0)
G=(git -c http.sslVerify=false -c "http.extraHeader=Authorization: Basic $AUTH")
URL="https://$IP/gitadmin/$REPO.git"

code=$(printf 'header = "Authorization: Basic %s"\n' "$AUTH" | curl -ks -K - -o /dev/null -w '%{http_code}' \
  -H 'Content-Type: application/json' -d "{\"name\":\"$REPO\",\"private\":true}" "https://$IP/api/v1/user/repos")
case $code in
  201) echo "1. Repository created: $REPO" ;;
  409) echo "1. Repository already exists: $REPO" ;;
  *)   echo "Repository creation failed (HTTP $code)"; exit 1 ;;
esac

WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
"${G[@]}" clone -q "$URL" "$WORK/first"
cd "$WORK/first"
git rev-parse -q --verify HEAD >/dev/null || git symbolic-ref HEAD refs/heads/main
for i in 1 2; do
  echo "Test line $i - $(date)" >> notes.txt
  git add notes.txt
  git commit -qm "Test commit $i"
done
"${G[@]}" push -q origin HEAD
echo "2. Two commits pushed over HTTPS"

"${G[@]}" clone -q "$URL" "$WORK/second"
echo "3. Fresh clone history:"
git -C "$WORK/second" log --oneline

if curl -s -m 5 "http://$IP:3000" >/dev/null; then echo "4. Port 3000: OPEN (FAIL)"; exit 1
else echo "4. Port 3000: BLOCKED (PASS)"; fi
