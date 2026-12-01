#!/usr/bin/env bash
# Reproduces the verification checks behind docs/ai_review_log.md. Read-only: works on a temp copy.
# Run from anywhere:  bash tools/ai_review_checks.sh
# Fails loudly (non-zero exit + a FAIL line) if any step produces no result.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
cp -R "$ROOT/code-based" "$ROOT/tests" "$ROOT/shared" "$T/"
fail() { echo "FAIL: $1"; exit 1; }

# Prints "pass N fail M". Forces the TAP reporter so the output is the same on every Node version/terminal.
unit() {
  local out p f
  out="$(cd "$T" && node --test --test-reporter=tap tests/code_unit_tests.js 2>&1 || true)"
  p="$(printf '%s\n' "$out" | sed -n 's/^# pass \([0-9]*\)$/\1/p')"; f="$(printf '%s\n' "$out" | sed -n 's/^# fail \([0-9]*\)$/\1/p')"
  [ -n "$p" ] && [ -n "$f" ] || fail "$1: no pass/fail counts captured from node --test"
  echo "unit tests: pass $p fail $f"
}
mutate() {   # mutate <python-expression-body that edits variable s> ; aborts loudly if the target text is not found
  python3 - "$T/code-based/js/messages.js" "$1" <<'PY'
import re, sys
path, which = sys.argv[1], sys.argv[2]; s = open(path).read()
if which == "remove_new_branch":
    s2 = re.sub(r'if \(Number\.isFinite\(ctx\.duration\).*?\n        \}\n', '', s, flags=re.S)
else:
    s2 = re.sub(r'return "Input error: duration must be a whole number[^"]*" \+ maxDuration \+ "\.";', 'return "x";', s)
if s2 == s: print("FAIL: mutation '%s' did not change messages.js (message text moved?)" % which); sys.exit(1)
open(path, "w").write(s2); print("mutation applied:", which)
PY
}
restore() { cp "$ROOT/code-based/js/messages.js" "$T/code-based/js/messages.js"; }
rel() { sed "s|$ROOT/||g"; }   # keep the output machine-independent

echo "== baseline copy of main"; unit baseline
echo "== F1 mutation: remove the new 121-minute branch from messages.js; do the tests notice?"
mutate remove_new_branch; unit F1; restore
echo "== F2 mutation: replace the generic duration message with the single letter x; do the tests notice?"
mutate generic_message_to_x; unit F2; restore
echo "== F3 message('invalid_duration') called without a context object"
(cd "$T" && node -e 'try{console.log(require("./code-based/js/messages.js").message("invalid_duration"))}catch(e){console.log("THROWS:",e.constructor.name+":",e.message)}')
echo "== F4 callers of message() outside messages.js (who could pass no context?)"
{ grep -rn "messages.message(" "$ROOT/code-based/js" | grep -v "js/messages.js" || echo "none"; } | rel
echo "== F5 markup / odd input through the real entry point (checker.check)"
(cd "$T" && node -e 'const c=require("./code-based/js/checker.js");for(const d of ["<img src=x onerror=alert(1)>","0121","9999","1e3"])console.log(JSON.stringify(d),"->",c.check("11:00",d).message.length>0?c.check("11:00",d).message:"EMPTY")')
echo "== F6 UI output uses textContent only: innerHTML in code (comment lines excluded)"
n="$(grep -v '^[[:space:]]*//' "$ROOT/code-based/js/ui.js" | grep -c 'innerHTML' || true)"; echo "innerHTML occurrences outside comments: $n"
{ grep -n "res.message" "$ROOT/code-based/js/ui.js" || fail "F6: res.message not found in ui.js"; } | rel
echo "== F7 risky patterns in lines added since the baseline commit d8f776e (code-based + tests)"
(cd "$ROOT" && { git diff d8f776e HEAD -- code-based tests | grep -E "^\+" | grep -nE "innerHTML|eval\(|fetch\(|localStorage|password|token|secret|process\.env" || echo "none"; })
echo "== F8 cost: wall time of the whole unit-test run on the unmodified copy"
python3 - "$T" <<'PY'
import subprocess, sys, time
t = time.time(); subprocess.run(["node", "--test", "tests/code_unit_tests.js"], cwd=sys.argv[1], capture_output=True)
print("unit test run: %d ms" % ((time.time() - t) * 1000))
PY
echo "== done: all sections produced output"
