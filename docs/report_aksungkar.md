# Practice #13 — Team Workflow and Collaboration

- **Student:** Myktybek Aksungkar — **ID:** 24B031908
- **Class:** Tuesday, 13:00–16:00
- **Role in the team:** author of Issue #2 and Issue #11; reviewer of PR #8, PR #9 and PR #13
- **AI tool:** Claude, model Opus 5 (`claude-opus-5`)
- **Repository:** https://github.com/deadcell111/smart-campus-team-workflow
- **Note on numbering:** the deck labels this work *Practice #13* ("Lesson #13 - Practice", "Practice work #13"), while the submission slide prescribes the subject line *"AI-Driven Software Engineering Practice #14"*. This report uses the deck's number for the work and the slide's number for the email subject.

---

## 1. Repository and commit references

| Item | Value |
|---|---|
| Baseline commit (before any change) | `d8f776e` |
| `main` when my first branch was cut | `ed4ec4c` |
| `main` after the code and test PRs merged | `5c9c895` |
| `main` at the time of writing | `8a4d80f` |
| My commits | `34fe461` (PR #6, merged), `a96ec3d` (PR #12) |

Branch protection on `main` is enabled: no direct pushes, every change through a pull request, at least one approving review required. This is visible on every PR page as *"Approval required — 1 still required"*, and it is what stopped any of us from merging our own work.

## 2. Issues I owned

### Issue #2 — Add a regression test for the 121-minute request

**Current behavior.** The invalid-duration path was asserted only through `reasonCode`. Two gaps were open:

1. `data.bookings` immutability was never checked on the validation path — the existing AC5 test used `10:30 / 60`, a well-formed request that goes through the overlap branch, not through `validate()`.
2. The message text was never asserted for non-numeric input. `validate()` returns `duration: null` whenever `parseDuration` fails (`/^\d{1,4}$/` does not match `"abc"`, `"1.5"`, `"-5"`, `""`), and `checker.check` passes that same object into `message()`.

**Acceptance criteria.** Bookings byte-identical and still frozen after durations 121, 0, 999, `"abc"`, `"1.5"`, `"-5"`; message non-empty and free of `null`/`undefined`/`NaN` for non-numeric input; `reasonCode` stays `invalid_duration`; no change to `availability.js`, `data.js` or the reason code.

**Owner:** Aksunkar7. **Reviewer:** bekksr.

### Issue #11 — Assert the over-limit message names the entered value

Opened after the AI review log (Issue #4) reported two confirmed findings that no test covered: **F1**, the new over-limit branch in `messages.js` was unprotected, and **F2**, the "message stays readable" test was too weak. Issue #2 had been closed by PR #6 *before* PR #7 landed, so the assertion on the rejected value was never added. This issue closes that gap.

**Owner:** Aksunkar7. **Reviewer:** bekksr.

## 3. Branches, pull requests and review evidence

| | PR #6 | PR #12 |
|---|---|---|
| Issue | #2 | #11 |
| Branch | `test/duration-121-regression` | `test/121-message-assertion` |
| Commit | `34fe461` | `a96ec3d` |
| Diff | 1 file, +20 / −0 | 1 file, +11 / −1 |
| Reviewers requested | bekksr, deadcell111 | bekksr, deadcell111 |
| Approved by | deadcell111 | deadcell111 |
| Status | merged `5c9c895` | merged `1a4e61d` |

The approving review on PR #6 did not take my test output on trust: the reviewer re-ran both suites on the branch and again in combination with PR #7, confirmed that only `tests/` changed, and recorded the follow-up that Issue #2 still wanted an assertion on the 121-minute message. That follow-up is what later became finding F1 and Issue #11.

PR #12 also carries a disagreement worth recording. A reviewer wrote that the word-boundary assertion was broken — that `\b` was wrongly escaped in the `RegExp` constructor and failed to match `121` — and recommended replacing it with `includes(d)`. The PR was merged before that comment was answered, which is a real gap in our process and is recorded as such in the team's evidence matrix. I checked the claim on the merged commit and could not reproduce it: in a JavaScript string literal `"\\b"` is a backslash followed by `b`, so the constructor receives `/\b121\b/`, which matches 121, 999 and 9999 in the real messages, including the exact sentence quoted in the review. The suggested replacement is also weaker — `/\b121\b/` rejects "1210 minutes" while `includes("121")` accepts it, and telling 121 from 1210 is the whole purpose of that assertion. I posted that answer with the evidence on the pull request; the finding is classified unsupported.

Both PRs follow `.github/PULL_REQUEST_TEMPLATE.md`: linked issue, problem statement, changed files, real test output before and after, screenshots, risks, checklist.

One decision worth recording: PR #6 deliberately **did not** contain the assertion that the message names the rejected value, because that assertion fails on `main` until the message fix in PR #7 is merged, and `CONTRIBUTING.md` step 5 requires a green suite at review time. I said so in a comment on the PR instead of hiding it, and the assertion landed later in PR #12. Splitting it this way kept each PR reviewable and kept the sequencing visible in the history.

### Reviews I performed

**PR #8 — background-agent task design.** Two comments:

1. Section 1(c) asked the agent to assert only that the 121-minute message "mentions the 120-minute maximum". That assertion already existed on the baseline, and finding F1 showed it does not catch removal of the new branch — the tests stayed green after the branch was deleted. An agent following the spec would deliver coverage that misses exactly the defect Issue #2 was about.
2. Section 2 said the agent starts from "a fresh clone of `main` at a recorded commit ID", but no commit was recorded and nothing required a rebase. In this repository `main` moved twice in one session and the message changed in between, so a stale start would produce a test that passes or fails for the wrong reason.

Both were accepted and fixed in commit `c61ec55` ("stronger 121 assertion, non-numeric case, record base commit and rebase step"); PR #8 then merged.

**PR #9 — AI review log.** Two comments, both found by running the author's own verification script rather than reading the diff:

1. `tools/ai_review_checks.sh` filtered test output with `grep -E "^ℹ (pass|fail)"`. The `ℹ` prefix comes from node's spec reporter, used only on a TTY. Piped, or on a different Node version, `node --test` emits TAP (`# pass 11`), so the grep matched nothing: the baseline, F1 and F2 sections printed no counts at all and the script still exited 0. The evidence the two confirmed findings rest on silently vanished for anyone re-running it.
2. The script ran with `set -u` only — no `set -e`, no `pipefail`, no `trap` on the temp directory — which is why the first problem went unnoticed. The F2 mutation also pinned the exact wording of a message with `assert old in s`, so any rewording would abort that section silently.

Fixed by forcing `--test-reporter=tap`, adding `set -euo pipefail` with an explicit `fail()` helper, a `trap` on the temp directory, a mutation helper that aborts loudly when its target is missing, and a `sed` that strips absolute paths. I re-ran the corrected script before approving: three `pass 11 fail 0` lines captured, exit code 0, no machine-specific paths. Approved, 1/1.

## 4. Test table

Command: `node tests/code_shared_cases.js` and `node --test tests/code_unit_tests.js`.
"Before" = baseline `d8f776e`. "After" = `main` at `1a4e61d`, the merge of PR #12.

| # | Case | Input (start, duration, blocked) | Expected | Observed BEFORE | Observed AFTER | Pass |
|---|---|---|---|---|---|---|
| 1 | duration 0 | 11:00, 0 | `invalid_duration`, message explains the minimum | `invalid_duration` — "duration must be a whole number of minutes, more than 0 and at most 120." | same | ✅ |
| 2 | duration 120 (max) | 11:00, 120 | available | `ok` — "Available: Room B-204 is free from 11:00 to 13:00." | same | ✅ |
| 3 | duration 121 | 11:00, 121 | `invalid_duration`, message names 121 and the 120 limit | `invalid_duration` — "...at most 120." **121 not named** | "**121** minutes exceeds the maximum allowed duration of **120** minutes. Please enter 120 minutes or less." | ✅ |
| 4 | overlap | 10:30, 60 | `overlap` | `overlap` — "overlaps \"Algorithms seminar\" (10:00-11:00)." | same | ✅ |
| 5 | blocked room | 11:30, 60, blocked | `blocked` | `blocked` — "the room is blocked." | same | ✅ |
| 6 | adjacent interval | 11:00, 60 | available | `ok` — "free from 11:00 to 12:00." | same | ✅ |
| 7 | non-numeric input | 11:00, `"abc"` / `"1.5"` / `"-5"` | readable message, no placeholder | generic message | generic message, asserted to contain no `null`/`undefined`/`NaN` | ✅ |
| 8 | bookings unchanged | all of the above | `data.bookings` identical | identical, `Object.isFrozen` true | same | ✅ |

Suite totals: baseline **8/8 shared, 9/9 unit** → after PR #6 **8/8, 11/11** → after PR #12 **8/8, 12/12**.

### Mutation evidence

A passing test proves nothing unless it can fail. Both findings from the AI review log were re-checked by mutating a temporary copy of the source:

| Mutation | Before PR #12 | After PR #12 |
|---|---|---|
| F1 — remove the `Number.isFinite(ctx.duration)` branch from `messages.js` | pass 11, fail 0 — undetected | **pass 11, fail 1** |
| F2 — replace the generic duration message with `"x"` | pass 11, fail 0 — undetected | **pass 11, fail 1** |

## 5. AI review and background-agent safeguards

The team's AI review log is `docs/ai_review_log.md` (Issue #4, PR #9) and the agent task design is `docs/background_agent_task.md` (Issue #3, PR #8). My contribution to both was the review that corrected them, described in section 3.

The safeguards the agent task settles on, and that I checked as a reviewer: a pinned starting commit with a mandatory rebase and re-run before the PR is opened; an edit allow-list of one test file, with `availability.js` and `data.js` explicitly out of reach; a command allow-list; no network beyond the git remote; no secrets and no environment access; a token that can push only `agent/*` branches and cannot merge, approve or change branch protection; required output of branch, diff, test logs and a filled PR template; and a human gate where a second person re-runs the tests themselves rather than trusting the agent's logs.

## 6. How AI was used in my work

Stated plainly, because the course asks for it and because the limits matter as much as the uses.

**Used for:** reading the practice specification and the repository; drafting the issue and pull-request text; analysing the two diffs I had to review; and running verification — the test suites, the mutation checks and the team's own `ai_review_checks.sh` — inside a sandboxed Linux environment.

**Not delegated:** every commit, push and merge was made from my own machine under my own GitHub account, so authorship in the git history is real. Review verdicts and the answers I gave to my teammates are mine.

**The discipline that mattered.** The practice says never to accept an AI claim without independent verification, and the single most useful finding of my whole review came from applying that rule to an AI-generated artifact. PR #9's log asserted that its own script reproduced the findings. Reading the diff, that looked fine. Running it on a different Node version showed the central evidence was never produced at all and the script still reported success. An AI wrote the script, an AI wrote the log that trusted it, and only executing it exposed the gap — which is the practical argument for the merge gate the whole practice is about.

**Honest limits.** The AI review perspectives were simulated by one assistant rather than three separate agents, as the practice permits. No paid background agent was used; `docs/background_agent_task.md` is a design, and nothing in it was executed.

## 7. Reflection

Reviewing PR #9 taught me more than writing my own patch did: the script that produced all of our evidence printed empty sections and still exited 0, because its `grep` pattern only matched node's TTY reporter — neither the diff nor the author's own log showed this, and it surfaced only when I ran the script myself. On PR #8 my review changed the specification rather than the code: the agent task asked for exactly the assertion that had already let the defect through, so approving it would have handed the same blind spot to a future agent. The same thing happened to me from the other side — the reviewer of my PR #6 re-ran both suites instead of trusting my pasted output, and that is how the assertion still missing from Issue #2 was recorded and became Issue #11. The honest limit is that a one-approval gate only prevents self-merges: PR #7 merged on the other reviewer's approval before I, a requested reviewer, had looked at it.
