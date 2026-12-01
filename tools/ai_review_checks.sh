#!/usr/bin/env bash
# Reproduces the verification checks behind docs/ai_review_log.md. Read-only: works on a temp copy.
# Run from the repo root: bash tools/ai_review_checks.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; T="$(mktemp -d)"; cp -R "$ROOT/code-based" "$ROOT/tests" "$ROOT/shared" "$T/"
unit() { (cd "$T" && node --test tests/code_unit_tests.js 2>&1 | grep -E "^ℹ (pass|fail)" | tr '\n' ' '); echo; }
echo "== baseline copy of main: unit tests"; unit
echo "== F1 mutation: remove the new 121-minute branch from messages.js; do the tests notice?"
python3 - "$T/code-based/js/messages.js" <<'PY'
import re,sys
p=sys.argv[1]; s=open(p).read(); s2=re.sub(r'if \(Number\.isFinite\(ctx\.duration\).*?\n        \}\n','',s,flags=re.S); open(p,'w').write(s2); print("lines containing 'exceeds' after mutation:", s2.count("exceeds"))
PY
unit
cp "$ROOT/code-based/js/messages.js" "$T/code-based/js/messages.js"
echo "== F2 mutation: replace the non-numeric message with the single letter x; do the tests notice?"
python3 - "$T/code-based/js/messages.js" <<'PY'
import sys
p=sys.argv[1]; s=open(p).read(); old='return "Input error: duration must be a whole number of minutes, more than 0 and at most " + maxDuration + ".";'; assert old in s; open(p,'w').write(s.replace(old,'return "x";')); print("mutated")
PY
unit
cp "$ROOT/code-based/js/messages.js" "$T/code-based/js/messages.js"
echo "== F3 message('invalid_duration') called without a context object"
(cd "$T" && node -e 'try{console.log(require("./code-based/js/messages.js").message("invalid_duration"))}catch(e){console.log("THROWS:",e.constructor.name+":",e.message)}')
echo "== F4 callers of message() outside messages.js (who could pass no context?)"
grep -rn "messages.message(" "$ROOT/code-based/js" | grep -v "js/messages.js" || echo "none"
echo "== F5 markup / odd input through the real entry point (checker.check)"
(cd "$T" && node -e 'const c=require("./code-based/js/checker.js");for(const d of ["<img src=x onerror=alert(1)>","0121","9999","1e3"])console.log(JSON.stringify(d),"->",c.check("11:00",d).message)')
echo "== F6 UI output uses textContent only: innerHTML in code (comment lines excluded)"
grep -n "innerHTML" "$ROOT/code-based/js/ui.js" | grep -v "^[0-9]*:\s*//" | sed 's/^/code hit: /' || true
grep -v "^\s*//" "$ROOT/code-based/js/ui.js" | grep -c "innerHTML" | sed 's/^/innerHTML occurrences outside comments: /'; grep -n "res.message" "$ROOT/code-based/js/ui.js"
echo "== F7 risky patterns in lines added since the baseline commit d8f776e (code-based + tests)"
(cd "$ROOT" && git diff d8f776e HEAD -- code-based tests | grep -E "^\+" | grep -nE "innerHTML|eval\(|fetch\(|localStorage|password|token|secret|process\.env" || echo "none")
echo "== F8 cost: wall time of the whole unit-test run on the unmodified copy"
python3 - "$T" <<'PY'
import subprocess,sys,time
t=time.time(); subprocess.run(["node","--test","tests/code_unit_tests.js"],cwd=sys.argv[1],capture_output=True); print("unit test run: %d ms" % ((time.time()-t)*1000))
PY
rm -rf "$T"
