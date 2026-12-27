# 13: Copilot PR verifier

**What to build:** a gh-aw workflow template in `templates/repo/.github/workflows/` that reviews a PR against its linked issue and posts one review with findings and `Confidence score: N/5` (ADR-0006). It runs after the L1 and L2 workflows pass.

**Blocked by:** none

**Status:** todo

- [ ] Prompt and rubric come from the base branch; the PR cannot change them
- [ ] Read-only permissions; output only through safe outputs (one review, at most 10 inline comments); threat detection on
- [ ] Each review names its workflow run ID, so `copilot-greploop` can verify where it came from (ticket 14)
- [ ] Score rubric written down: 5 ready, 4 minor polish, 3 implementation issues, 2 significant bugs, 0–1 critical
- [ ] Proven on one real repository: a clean PR and a PR with a planted defect, with both scores recorded here
