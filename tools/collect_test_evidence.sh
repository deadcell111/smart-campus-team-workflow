#!/usr/bin/env bash
# Runs the same cases on the BASELINE commit and the FINAL commit (clean checkouts in temp dirs) and prints a table.
# Usage: bash tools/collect_test_evidence.sh [baseline_commit] [final_commit]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; BASE="${1:-d8f776e}"; FINAL="${2:-1a4e61d}"; T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
for v in base final; do c=$BASE; [ $v = final ] && c=$FINAL; mkdir "$T/$v"; (cd "$ROOT" && git archive "$c" code-based tests shared | tar -x -C "$T/$v"); done
echo "baseline = $BASE   final = $FINAL"
for v in base final; do
  echo; echo "=== $v: node tests/code_shared_cases.js"; (cd "$T/$v" && node tests/code_shared_cases.js | tail -1)
  echo "=== $v: node --test tests/code_unit_tests.js"; (cd "$T/$v" && node --test --test-reporter=tap tests/code_unit_tests.js 2>&1 | grep -E "^# (tests|pass|fail)")
done
cat > "$T/cases.js" <<'JS'
const dir = process.argv[2]; const c = require(dir + "/code-based/js/checker.js"), data = require(dir + "/code-based/js/data.js");
const before = JSON.stringify(data.bookings);
const cases = [["duration 0","11:00","0",false],["duration 120 (max)","11:00","120",false],["duration 121","11:00","121",false],["overlap","10:30","60",false],["blocked room","11:30","60",true],["adjacent interval","11:00","60",false]];
for (const [n,s,d,b] of cases) { const r = c.check(s,d,b); console.log([n, s+" / "+d+(b?" / blocked":""), r.reasonCode, r.available, r.message].join(" | ")); }
console.log("bookings unchanged after all checks | " + (JSON.stringify(data.bookings) === before));
JS
for v in base final; do echo; echo "=== observed cases on $v (case | input | code | available | message)"; node "$T/cases.js" "$T/$v"; done
