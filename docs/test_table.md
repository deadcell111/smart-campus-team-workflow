# Test table - expected vs observed (baseline `d8f776e` vs final `1a4e61d`)

Commands: `node tests/code_shared_cases.js` and `node --test tests/code_unit_tests.js`. Raw output: `evidence/test_evidence_baseline_vs_final.txt` (reproduce: `bash tools/collect_test_evidence.sh d8f776e 1a4e61d`). Start 11:00 is used for duration cases because 11:00 + 120 min ends exactly at 13:00 (free); 11:30 + 120 would overlap the 13:00 booking. Fictional data only.

| # | Case (input start / duration) | Expected | Observed BEFORE (baseline) | Observed AFTER (final) | Result |
|---|---|---|---|---|---|
| 1 | duration 0 (11:00 / 0) | `invalid_duration`, understandable message | `invalid_duration`: "duration must be a whole number of minutes, more than 0 and at most 120." | same | PASS |
| 2 | duration 120, max boundary (11:00 / 120) | available | `ok`: free 11:00 to 13:00 | same | PASS |
| 3 | duration 121 (11:00 / 121) | `invalid_duration`; message names 121 and the 120 maximum | `invalid_duration` with the generic message (does NOT mention 121) | `invalid_duration`: "121 minutes exceeds the maximum allowed duration of 120 minutes. Please enter 120 minutes or less." | PASS after fix (generic message before = the issue) |
| 4 | overlap (10:30 / 60) | `overlap` | `overlap` with "Algorithms seminar" | same | PASS |
| 5 | blocked room (11:30 / 60, blocked) | `blocked` | `blocked` | same | PASS |
| 6 | adjacent interval (11:00 / 60) | available (touching end is not overlap) | `ok` | same | PASS |
| 7 | existing bookings unchanged after all checks | identical | identical | identical | PASS |

| Suite | Baseline `d8f776e` | After PR #7 | After PR #6 | Final `1a4e61d` |
|---|---|---|---|---|
| shared cases T1-T8 | 8/8 | 8/8 | 8/8 | 8/8 |
| unit tests | 9/9 | 9/9 (message change only) | 11/11 | 12/12 |

Failures: none in any suite at any of these commits. Mutation evidence: with the new message code removed, the baseline-era suite still passed 11/11 (a test gap, AI review finding F1), while the final suite fails 1 test (`evidence/ai_review_checks_output.txt` and the check in PR #12).
