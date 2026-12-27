# 16: Verification floor in setup and guardrails

**What to build:** extend `setup-project` and the guardrails skills to the categories of story 21 and the questions of story 25: complexity, duplication, dead code, and dependency scan as L1 checks; acceptance tests at the project's seam as the main L2 check; load tests and Lighthouse as extras; and the verifier workflow from ticket 13.

**Blocked by:** 09, 13, 15

**Status:** todo

- [ ] L2 workflows start only after every L1 workflow passed on the same head SHA, and the verifier only after L2 passed on that head; today the C++ `ci_lint.yml` and `ci_unit.yml` both start on `pull_request` and run in parallel. Mechanism chosen in this ticket's contract (e.g. `workflow_run` with a head-SHA check), keeping one workflow file per check (ADR-0003)
- [ ] Proven by a PR with a planted L1 violation: no L2 or verifier run starts for that head
- [ ] `guardrails-cpp` gains the new L1 categories, each with a planted-violation proof
- [ ] `setup-project` asks for the acceptance-test seam with a recommended default per project type
- [ ] Existing unit-test recipes stay; new projects get acceptance tests first
