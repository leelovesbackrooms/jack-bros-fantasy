#!/bin/bash
# the check every update must pass before it is pushed: bash dev/check.sh   (about 5 minutes)
cd "$(dirname "$0")"; export NODE_PATH=$(npm root -g); G=../index.html
python3 - "$G" <<'PY' || exit 1
import re,sys
h=open(sys.argv[1],encoding='utf-8').read(); open('/tmp/jbf-check.js','w').write('\n;\n'.join(re.findall(r'<script(?![^>]*src)[^>]*>(.*?)</script>',h,re.S)))
PY
node --check /tmp/jbf-check.js || { echo "NOT CLEAN: code error"; exit 1; }
timeout 420 node playthrough.js $G > /tmp/jbf-play.log 2>&1; tail -3 /tmp/jbf-play.log; tail -1 /tmp/jbf-play.log | grep -q '^ERRS \[\]' || { echo "NOT CLEAN: playthrough"; exit 1; }
timeout 300 node leftovers.js $G > /tmp/jbf-left.log 2>&1; tail -6 /tmp/jbf-left.log; grep -q '"leftBehind": 0' /tmp/jbf-left.log && grep -q '^ERRS \[\]' /tmp/jbf-left.log || { echo "NOT CLEAN: something was left behind"; exit 1; }
echo "ALL CLEAN"
