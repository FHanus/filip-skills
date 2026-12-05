#!/usr/bin/env bash
# sync.sh: two-way sync of this skills repo (laptop, filip-hp-huld, srv). Run every 10 min by a timer.
# Local edits are committed and pushed; others' edits are pulled. Conflict = stop and leave a marker file, never force.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
[ -f .sync-conflict ] && { echo "sync: unresolved conflict, see .sync-conflict"; exit 1; }
git add -A -- . ':!*.bak-*' 2>/dev/null
git diff --cached --quiet || git commit -qm "sync: $(hostname) $(date -Is)"
if ! git pull -q --rebase --autostash origin main; then
  git rebase --abort 2>/dev/null
  echo "rebase conflict $(date -Is) on $(hostname)" > .sync-conflict; exit 1
fi
git push -q origin HEAD:main
