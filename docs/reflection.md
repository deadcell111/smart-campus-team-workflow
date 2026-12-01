# Reflection: what collaboration prevented or improved

## Talgat Kozhakhmetov (`deadcell111`) - DRAFT written by the AI assistant, to be edited and approved by Talgat
Review caught more than my own checks did. Aksunkar7's review of PR #9 showed my AI-review script printed no pass/fail numbers on another Node version and still exited 0, so the evidence for two findings could silently disappear; I fixed it and tested that it now fails loudly. The same review corrected my wording about an existing `/120/` assertion. Issues and a protected `main` stopped direct pushes and kept every change traceable to an issue. Cross-review also had gaps: PR #6 and #7 were approved only by me, and PR #12 merged before bekksr's comment was answered (I verified that claim afterwards and found it unsupported). The AI review needed independent checks: three of eight findings were confirmed by running them, four were false alarms and one stayed unverified.

## bekksr (Member B) - from PR #10 (his own words)
During the code review of PR #6, I checked the regression tests for invalid duration inputs and booking data integrity. I verified that the tests cover values such as 0, 121, 999, and non-numeric inputs, and that all bookings remain unchanged. I also identified that the readability test could be stronger by checking meaningful user-facing feedback instead of only checking for empty messages and technical placeholders. After PR #7 was merged, the integrated tests successfully verified that the 121-minute error message mentions the 120-minute limit.

## Aksunkar7 (Member C)
TODO - not written yet. Aksunkar7 should add 3-4 sentences in their own words (open a small PR editing this file).
