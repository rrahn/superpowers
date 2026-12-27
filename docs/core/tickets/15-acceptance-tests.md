# 15: `acceptance-tests` and the test-path guardrail

**What to build:** `skills/core/acceptance-tests/` for the Test session (ADR-0006): read only the issue, write one test per acceptance scenario at its agreed seam, show each fails on the base branch, and record the failures in the issue. Plus a CI guardrail that fails when commits by the Code session change the test paths the Test session owns.

**Blocked by:** none

**Status:** todo

- [ ] Skill refuses to start when the issue lacks acceptance scenarios or seams, and asks for them
- [ ] Guardrail proven with a planted test-file edit on a code branch
- [ ] Listed exceptions for internal tests live in the repository, each with a reason (story 23)
