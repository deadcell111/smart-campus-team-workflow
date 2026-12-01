# AI review log - PR #7 (message fix) and PR #6 (regression tests)

| Item | Value |
|---|---|
| AI tool / version / model | Claude Code, model Sonnet 5.5 (`claude-sonnet-5-5`) |
| Date | 2026-12-01 |
| Mode | read-only review; no PR branch was modified. Verification ran on a temporary copy of `main` (`tools/ai_review_checks.sh`, output in `evidence/ai_review_checks_output.txt`) |
| What was reviewed | the diffs of PR #7 (`code-based/js/messages.js`, +5/-1) and PR #6 (`tests/code_unit_tests.js`, +20/-0), at `main` = `5c9c895` |
| Prompt (summary) | "Review these two diffs against Issues #1 and #2 and the shared acceptance criteria from three perspectives - security, performance, tests. Give file/line evidence and a severity. Do not change any files. Do not state a claim as true unless it can be checked." |
| Honest limits | one AI assistant played all three reviewer roles (simulated roles, as the practice allows); the review was written after both PRs were already merged, so it reports follow-ups, it did not gate the merge; the humans' own reviews are in the PR conversations |

Classes: **confirmed** = reproduced by a command or test; **unverified** = plausible, not checked; **unsupported** = the claim was checked and is false.

| # | Perspective | Finding (what the AI claimed) | File:line | Severity | Class | How it was verified |
|---|---|---|---|---|---|---|
| F1 | tests | The new 121-minute message is not protected by any test. | `code-based/js/messages.js:13-15`; no `exceeds`/`maximum` assertion anywhere in `tests/` | medium | **confirmed** | Mutation: removed the new branch from a temp copy -> unit tests still `pass 11 / fail 0` (`ai_review_checks_output.txt`, section F1). Correction after review on this PR: a weak assertion DOES exist (`tests/code_unit_tests.js:20`, `assert.match(..., /120/)`), but the old generic message also contains "120", so it cannot tell the new message from the old one. Issue #2 asked for an assertion that proves the new behaviour; PR #6 says "Closes #2" without it. |
| F2 | tests | The "message stays readable" test is a weak assertion: it only checks "non-empty string, no null/undefined/NaN". | `tests/code_unit_tests.js:46-47` | low | **confirmed** | Mutation: replaced the non-numeric message with the single letter `x` -> tests still `pass 11 / fail 0` (section F2). |
| F3 | tests / failure handling | `message("invalid_duration")` now throws when no context object is passed; before PR #7 this code path never read `ctx`. | `code-based/js/messages.js:14` (`ctx.duration`) | low (latent) | **confirmed** | Run: `TypeError: Cannot read properties of undefined (reading 'duration')` (section F3). Grep of callers shows only `checker.js:7` and `checker.js:9`, both pass a context, so no user-visible effect today (section F4). |
| F4 | security | Putting the entered duration into the message could allow markup/script injection. | `code-based/js/messages.js:15`, `code-based/js/ui.js:22` | - | **unsupported** | The value is a number from `parseDuration` (`/^\d{1,4}$/`, 4 digits max); `<img src=x onerror=alert(1)>` is rejected with the generic message (section F5); `ui.js` sets `textContent` and has no `innerHTML` outside a comment (section F6). |
| F5 | security | The PRs introduce secrets or risky APIs (eval, fetch, storage, env). | `git diff d8f776e HEAD -- code-based tests` | - | **unsupported** | Pattern search over added lines found none (section F7); the PRs touch only `messages.js` and `code_unit_tests.js`. |
| F6 | performance | The new branch/echo adds meaningful work or an unbounded string. | `code-based/js/messages.js:14-15` | - | **unsupported** | Constant-time check, no loops over user input; the number is capped at 4 digits (`9999` -> 112-character message, section F5); the whole unit-test file runs in about 79 ms (section F8). |
| F7 | tests | A request like `0121` shows "121 minutes", which could confuse the user. | `code-based/js/validation.js` (`parseDuration`), `messages.js:15` | - | **unsupported** | Run: `0121` -> "121 minutes exceeds the maximum..." The number echoed is the true value of the input, so the message is accurate (section F5). Not treated as a defect. |
| F8 | tests / usability | The longer message may wrap badly or overflow on a narrow (375 px) screen; PR #7 shows only 1470 px screenshots. | `code-based/css/style.css`, `code-based/js/ui.js:22` | low | **unverified** | Not checked in this review (no browser run). Next step: run `python3 -I tests/code_ui_check.py` or open the page at 375 px with duration 121. |

## Result
- 8 findings: 3 confirmed (F1, F2, F3), 1 unverified (F8), 4 unsupported (F4-F7). No AI claim was accepted without a check.
- The PRs themselves are safe to keep merged: no booking logic or fictional data changed, nothing unsafe was added.
- Recommended follow-up (not done here): small PR from the test author adding the 121 message assertion (fixes F1) and a stricter message assertion (fixes F2); optional guard `ctx = ctx || {}` in `messages.js` (F3).

## Changes after human review of this PR
Reviewer `Aksunkar7` could not reproduce F1/F2 on Node v22 because the script grepped the spec-reporter line `ℹ pass`, which node prints only on some versions/terminals, and the script still exited 0. Fixed: the script now forces `--test-reporter=tap`, uses `set -euo pipefail`, prints `FAIL:` and stops if a section captures no counts or if a mutation target text has moved (tested by renaming the message text in a copy), cleans its temp directory with `trap`, and strips machine paths from the saved output. The F1 evidence wording above was corrected at the same reviewer's suggestion.

## Reproduce
```bash
git pull && bash tools/ai_review_checks.sh
```
