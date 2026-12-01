# How we work (merge gates)
1. **No direct pushes to `main`.** Every change goes through a pull request (main is protected).
2. **Issue first.** Work only on an assigned issue. Branch name: `fix/<short-name>` or `test/<short-name>`.
3. **Small diff.** Change only what the issue needs. Booking logic (`availability.js`) and fictional data (`data.js`) stay unchanged.
4. **Commit messages** reference the issue: `fix: clearer message for duration over 120 minutes (#1)`.
5. **Tests before review:** run `node tests/code_shared_cases.js` and `node --test tests/code_unit_tests.js`; paste the real output into the PR.
6. **Review:** the author never approves their own PR. The reviewer leaves at least two substantive comments/questions, the author answers, then the reviewer approves, requests changes or rejects - with a reason.
7. **Merge only when:** issue linked, tests pass with evidence, reviewer questions answered, one human approval. If any gate fails: leave the PR open and write NO MERGE plus the blocker.
8. **Never commit** secrets, API keys, passwords or real personal data. Use fictional data only.
9. **Do not invent results.** If a step is not done, say so in the evidence matrix.
