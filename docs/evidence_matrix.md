# Evidence matrix  (do not invent results; write "not done" for steps not completed)

Repository: https://github.com/deadcell111/smart-campus-team-workflow
Baseline commit: `d8f776e` (on main, before any change) | Final commit on main: `TODO`

| Issue | Owner | Branch | Commit IDs | Pull request | Reviewer | Test result (before -> after) | Merge status |
|---|---|---|---|---|---|---|---|
| #1 clearer message for duration > 120 | TODO (B) | fix/duration-feedback | TODO | PR # TODO | TODO (C) | baseline 8/8 + 9/9 -> TODO | TODO |
| #2 regression test for 121 minutes | TODO (C) | test/duration-121-regression | TODO | PR # TODO | TODO (B) | TODO | TODO |
| #3 background-agent task design | Talgat | docs/agent-task | TODO | PR # TODO | TODO | n/a (docs) | TODO |
| #4 AI review log | Talgat | docs/ai-review-log | TODO | PR # TODO | TODO | n/a (docs) | TODO |
| #5 evidence + reflection | Talgat | docs/evidence | TODO | PR # TODO | TODO | n/a (docs) | TODO |

Screenshots to capture: issue list/board, PR #1 conversation (review comments), before/after validation message, PR #2 conversation, final `git log --oneline --graph`.

## Contribution per member (for the submission email)
| Member | Role | Authored PRs / commits | Reviewed PRs |
|---|---|---|---|
| Talgat | repo owner, AI review, agent design, merge | TODO | TODO |
| Member B | author #1, reviewer #2 | TODO | TODO |
| Member C | author #2, reviewer #1 | TODO | TODO |

## Reflection

During the code review of PR #6, I checked the regression tests for invalid duration inputs and booking data integrity. I verified that the tests cover values such as 0, 121, 999, and non-numeric inputs, and that all bookings remain unchanged. I also identified that the readability test could be stronger by checking meaningful user-facing feedback instead of only checking for empty messages and technical placeholders. After PR #7 was merged, the integrated tests successfully verified that the 121-minute error message mentions the 120-minute limit.