# Team plan (3 people, rotating author / reviewer)

Team: **Talgat** (repo owner, coordinator), **Member B**, **Member C**. Replace the names/GitHub handles in the table when you join.

| Task from the practice | Status | Who |
|---|---|---|
| T1 Create the repository (README, .gitignore, baseline commit) | DONE by Talgat | Talgat |
| T2 Create and triage issues (#1, #2 + 3 helper issues, labels, status list) | DONE by Talgat; **owners are assigned by each person claiming their issue** | Talgat |
| T3 Branch and implement the message fix (Issue #1) | TODO | **Member B** (author), Member C (reviewer) |
| T4 Tests: 0 / 120 / 121, overlap, blocked, adjacent, bookings unchanged (Issue #2) | TODO | **Member C** (author), Member B (reviewer) |
| T5 Open pull requests (with before/after screenshots) | TODO | each author for their own PR |
| T6 Human code review, 2+ substantive comments each | TODO | reviewers as above; Talgat reviews the docs PR |
| T7 Simulated AI-agent review (security / performance / tests) of PR #1 and PR #2 | TODO | **Talgat** (Issue #4) |
| T8 Background-agent task design for Issue #2 | TODO | **Talgat** (Issue #3), reviewed by Member B |
| T9 Resolve comments, rerun checks, merge, close issues, final history | TODO | reviewer approves, author merges; Talgat finalises |
| Evidence matrix, test table, reflection, submission email | TODO | everyone fills own row; **Talgat** (Issue #5) assembles |

Every member must end with at least one authored PR AND one review so the submission can show contribution per person.

## Order of work
1. Everyone: `git clone`, run the baseline tests, read `CONTRIBUTING.md` and the issue you own. Comment "I take this" on your issue and assign yourself.
2. B and C work in parallel on separate branches (they touch different files: B -> `code-based/js/messages.js` (+ `validation.js` only if needed), C -> `tests/`).
3. Open PRs, request the other person as reviewer. Merge **PR #1 first**, then C updates their branch (`git pull --rebase origin main`) and adds the message assertion for 121 minutes.
4. Talgat runs the AI review on the final diffs, writes the agent-task design, merges after approvals, and fills `docs/evidence_matrix.md`.

## Git commands (copy-paste)
```bash
git clone https://github.com/deadcell111/smart-campus-team-workflow.git && cd smart-campus-team-workflow
git checkout -b fix/duration-feedback          # B;  C uses: git checkout -b test/duration-121-regression
node tests/code_shared_cases.js && node --test tests/code_unit_tests.js     # baseline - save the output
# ... edit ...
git add -A && git commit -m "fix: clearer message for duration over 120 minutes (#1)"
git push -u origin fix/duration-feedback       # then open the PR on GitHub, request your reviewer
```

## Template commits (what each branch should end up with - write the real content yourself)
- B: `fix: explain maximum duration in the invalid-duration message (#1)` ; optional `docs: update README example for the new message (#1)`
- C: `test: add boundary tests for 0, 120 and 121 minutes (#2)` ; `test: assert bookings unchanged after invalid duration (#2)` ; `test: assert new 121-minute message (#2)` (after PR #1 is merged)
- Talgat: `docs: add background-agent task for the 121-minute test (#3)` ; `docs: add AI review log (#4)` ; `docs: fill evidence matrix and reflection (#5)`
- Review comments, not commits, are the evidence for T6 - leave them in the PR conversation.

## Hard rules for this practice
Do not change booking logic (`availability.js`) or fictional data (`data.js`). Do not change the reason code `invalid_duration` (tests rely on it). No secrets, no real personal data.
