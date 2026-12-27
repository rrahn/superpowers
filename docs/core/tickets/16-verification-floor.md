# 16: Verification floor in setup and guardrails

**What to build:** extend `setup-project` and the guardrails skills to the categories of story 21 and the questions of story 25: complexity, duplication, dead code, and dependency scan as L1 checks; acceptance tests at the project's seam as the main L2 check; load tests and Lighthouse as extras; and the verifier workflow from ticket 13.

**Blocked by:** 09, 13, 15

**Status:** todo

- [ ] `guardrails-cpp` gains the new L1 categories, each with a planted-violation proof
- [ ] `setup-project` asks for the acceptance-test seam with a recommended default per project type
- [ ] Existing unit-test recipes stay; new projects get acceptance tests first
