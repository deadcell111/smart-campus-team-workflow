# Hypothetical background-agent task for Issue #2 (design only; nothing is executed)
Goal: add a regression test for a 121-minute request.
- Allowed files (read): code-based/js/*, tests/*, shared/test_cases.json, docs/01*. Allowed files (edit): tests/code_unit_tests.js only.
- Allowed commands: `git status/diff/log`, `node tests/code_shared_cases.js`, `node --test tests/code_unit_tests.js`. Runtime limit: TODO minutes. Sandbox: isolated container, no network except the git remote, fictional data only.
- Forbidden: secrets/env files, production access, deployment, merging to main, editing availability.js / data.js, installing packages.
- Required output: a branch `agent/test-121`, the diff, test logs (before and after), and a pull request with the PR template filled.
- Human approval: TODO (who reviews, what they check, merge by a human only).
- Rollback: TODO (close PR / `git revert` / delete branch; main is never touched by the agent).
