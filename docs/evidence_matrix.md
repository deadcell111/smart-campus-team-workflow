# Evidence matrix (real IDs only; steps that were not done are marked as such)

| Item | Value |
|---|---|
| Repository | https://github.com/deadcell111/smart-campus-team-workflow (public) |
| Baseline commit | `d8f776e` (`ed4ec4c` = same code + baseline ID recorded) - tests: shared 8/8, unit 9/9 |
| Final commit | the merge commit of PR #13 (see `git log -1 main`); the last code/test change is `1a4e61d` (merge of PR #12) - tests: shared 8/8, unit 12/12 |
| Live demo (GitHub Pages) | https://deadcell111.github.io/smart-campus-team-workflow/code-based/index.html |
| Date of the work | 2026-12-01 |

## Chain: issue -> branch -> commit -> pull request -> reviewer -> test result -> merge
| Issue | Owner | Branch | Commit(s) | PR | Reviewer(s) | Test result (before -> after) | Merge |
|---|---|---|---|---|---|---|---|
| #1 clearer message for duration > 120 | bekksr | `fix/duration-feedback` | `91b1bee` | #7 (bekksr) | deadcell111 approved; **no teammate review** | shared 8/8, unit 9/9 -> 8/8, 9/9 | merged `bae2f53` |
| #2 regression test for 121 min | Aksunkar7 | `test/duration-121-regression` | `34fe461` | #6 (Aksunkar7) | deadcell111 approved (1 PR comment by Aksunkar7); **no teammate review** | unit 9/9 -> 11/11 | merged `5c9c895` |
| #3 background-agent task design | deadcell111 | `docs/agent-task` | `3631535`, `c61ec55` | #8 (deadcell111) | bekksr approved; Aksunkar7 left 2 substantive comments, answered | docs only | merged `3eae401` |
| #4 AI review log | deadcell111 | `docs/ai-review-log` | `baf5183`, `5cd218c`, `7d706a4` | #9 (deadcell111) | Aksunkar7: 2 substantive comments + approval; I answered and fixed `tools/ai_review_checks.sh` | check script re-run, output saved | merged `e40f953` |
| (reflection) Member B reflection | bekksr | `docs/member-b-reflection` | `c07e6e9` | #10 (bekksr) | deadcell111 approved | docs only | merged `2c1f17e` |
| #11 assert over-limit message (from AI review F1/F2) | Aksunkar7 | `test/121-message-assertion` | `a96ec3d` | #12 (Aksunkar7) | deadcell111 approved; bekksr commented (see below) | unit 11/11 -> 12/12; removing the new message code now fails 1 test | merged `1a4e61d` |
| #5 evidence + reflection + submission | deadcell111 | `docs/evidence-matrix` | `0a258cc` + follow-up commit | #13 (deadcell111) | bekksr approved; Aksunkar7 approved with 2 comments (answered in the follow-up commit) | docs only | merged after approvals (merge commit = final commit) |

## Contribution per member (links)
| Member (GitHub) | Role | Authored PRs / commits | Reviewed PRs |
|---|---|---|---|
| Talgat Kozhakhmetov (`deadcell111`) | repo owner, baseline commit, issues, AI review, agent-task design, evidence | #8, #9, this evidence PR; commits `d8f776e`, `ed4ec4c`, `3631535`, `c61ec55`, `baf5183`, `5cd218c`, `7d706a4` | approved #6, #7, #10, #12 |
| bekksr (Member B) | author of Issue #1 fix, reflection | #7 (`91b1bee`), #10 (`c07e6e9`) | #8 (approved), #12 (commented), #13 (approved) |
| Aksunkar7 (Member C) | author of Issue #2 and #11 tests | #6 (`34fe461`), #12 (`a96ec3d`) | #8 (2 substantive comments), #9 (2 substantive comments + approval), #13 (approved, 2 comments) |
PR links: https://github.com/deadcell111/smart-campus-team-workflow/pull/6 (…/7, /8, /9, /10, /12).

## Not done / caveats (stated honestly)
- **PR #6 and #7 were not reviewed by a teammate before merge.** The only approval was from the repo owner; the planned cross-review (B reviews #6, C reviews #7) did not happen. Teammate reviews exist for #8, #9 and #12.
- **PR #12 was merged with an unanswered review comment.** bekksr wrote that the RegExp in the test "does not correctly check word boundaries". This was checked on the merged code (`new RegExp("\\b"+d+"\\b")` matches 121, 999 and 9999 in the real messages and does not match "1210"; evidence in the reply on PR #12), so the finding is classified **unsupported**. The reply was posted after the merge.
- The practice asked for a human review of the author's PR with two comments and an author response; this is fully evidenced only for PR #8 and PR #9 (comments, author replies, branch updates). The AI review (PR #9) was written after #6/#7 were merged and did not gate those merges.
- Issues #1 and #2 had stale `status: todo` labels after merge; they were corrected on 2026-12-01 (before the screenshots in `evidence/screenshots/`).

## Screenshots (`evidence/screenshots/`)
`before_121_minutes_message.png`, `after_121_minutes_message.png` (same input 11:00 / 121), `issues_list_all.png` (issue list with labels/owners = board substitute), `pr_list_all.png`, `pr7_conversation.png`, `pr8_conversation.png`, `pr9_conversation.png`, `pr12_conversation.png`, `commit_history_main.png`; text: `evidence/final_git_log.txt`, `evidence/test_evidence_baseline_vs_final.txt`.
