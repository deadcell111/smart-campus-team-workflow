# Smart Campus Room Availability Checker - team workflow (Practice #13)

Small fictional web page that tells a student whether room B-204 is free for a requested start time and duration. It is the project we use to practise the full team cycle: **issue -> branch -> commit -> pull request -> review -> tests -> merge**. All data is fictional (two bookings, "now" = 09:00). No logins, no secrets, no real student data.

**Team workflow rules:** read `CONTRIBUTING.md`. Who does what: `docs/TEAM_PLAN.md`.

## Run it
Open `code-based/index.html` in a browser. No build step, no dependencies.

## Test it
Needs Node 18+ (tested with Node 24). No `npm install`.
```bash
node tests/code_shared_cases.js         # shared cases T1-T8, prints PASS/FAIL per case
node --test tests/code_unit_tests.js    # unit tests
python3 -I tests/code_ui_check.py       # optional: UI check in headless Chrome (needs Playwright + Chrome; edit CHROME path in the file)
```
Baseline result (commit recorded in `docs/evidence_matrix.md`): shared cases 8/8, unit tests 9/9.

## Layout
| Path | Purpose |
|---|---|
| `code-based/js/validation.js` | input validation (start time, duration, past time, same day) |
| `code-based/js/availability.js` | overlap/blocked decision (do NOT change in this practice) |
| `code-based/js/messages.js` | text shown to the user for each reason code |
| `code-based/js/data.js` | fictional bookings (do NOT change in this practice) |
| `shared/test_cases.json` | shared test cases T1-T8 |
| `docs/` | requirements, team plan, templates for the evidence |

## Acceptance criteria (shared)
AC1 start is in the future. AC2 duration > 0 and <= 120 minutes. AC3 overlapping bookings are unavailable. AC4 blocked room is unavailable. AC5 result is clear and bookings stay unchanged. AC6 invalid inputs show understandable feedback.

## Results of the team exercise (Practice #13)
- Evidence chain (issue -> branch -> commit -> PR -> reviewer -> tests -> merge): `docs/evidence_matrix.md`; test table: `docs/test_table.md`; AI review: `docs/ai_review_log.md`; agent safeguards: `docs/background_agent_task.md`; reflections: `docs/reflection.md`; screenshots: `evidence/screenshots/`.
- Live demo: https://deadcell111.github.io/smart-campus-team-workflow/code-based/index.html
- Final tests: shared 8/8, unit 12/12.
