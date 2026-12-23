#!/bin/bash
# bash dev/ship.sh "what changed" <path to a clone of jack-bros-game-series>
set -e; MSG="$1"; SITE="$(cd "$2" && pwd)"; ROOT="$(cd "$(dirname "$0")/.." && pwd)"; [ -n "$MSG" ]; cd "$ROOT"
bash dev/check.sh
git add index.html dev README.md; git commit -qm "$MSG"; git pull -q --rebase; git push -q origin HEAD:main
cd "$SITE"; git pull -q --ff-only; cp "$ROOT/index.html" jack-bros-fantasy/index.html; git add jack-bros-fantasy/index.html; git commit -qm "$MSG"; git push -q origin HEAD:main; S=$(git rev-parse HEAD); echo "pushed both; site commit $S"
for i in $(seq 1 20); do sleep 12; q=$(gh api repos/burdluver90/jack-bros-game-series/commits/$S/check-runs --jq '.check_runs[]|.name+" "+.status+" "+(.conclusion//"")' 2>/dev/null || true); echo "$q" | grep -q "deploy completed success" && { echo "LIVE"; exit 0; }; done; echo "pushed, but the site build was not confirmed:"; echo "$q"
