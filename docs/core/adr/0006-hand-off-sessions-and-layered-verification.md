# 0006: Hand-off sessions and layered verification before my approval

**Status:** accepted

The spec's problem statement holds: an agent that writes the code, its tests, and its review will
confirm its own reading of the task. What fixes that is independence, and my time is best spent
where checks can't help. So a change moves through separate sessions that share only written
artefacts, and the diff passes three layers of verification before I am asked to approve it.

**Sessions.** Each works in its own worktree and reads the hand-off artefact, not another
session's history.

1. **Plan.** Contract first (ADR-0001). The approved contract, including the acceptance
   scenarios and the seams they run at, is written into the GitHub issue. That issue is the
   hand-off artefact; later updates go there too.
2. **Test.** Writes acceptance tests for the scenarios at the agreed seams and shows that they fail
   on the base branch.
3. **Code.** Implements the issue. It never edits the test session's files. It sees the names and
   failure messages of failing acceptance tests, not their source. It may add tests for complex
   internals only as listed exceptions (story 23).
4. **Verify.** The Test session's tests live on `<issue>-tests`, the Code session's work on
   `<issue>-code`, both branched from base. Before every round, the Verify session merges the
   latest of both into the PR branch and pushes, so L2 runs the acceptance tests against the
   current code on one head. The PR runs L1, then L2, then L3. Failures and findings go back to the
   Code session, whose fixes land on `<issue>-code` and reach the PR branch at the next round.
   After 3 rounds without a clean result, I am asked what to do.
5. **Commit.** I approve and merge. Agents never merge.

**Layers.** Cheapest and most deterministic first; L3 runs only when L1 and L2 are green.

| Layer | Reads or runs | Examples |
|---|---|---|
| L1 static | reads the code | type checks, lint and naming, complexity, duplication, dead code, dependency scan, secrets, Semgrep |
| L2 dynamic | runs the code | acceptance/E2E and integration tests; load tests and Lighthouse when the profile calls for them |
| L3 agentic | uses the code | a verifier reviews the diff against the issue and walks the acceptance scenarios, e.g. in a browser |

**Verifier.** A gh-aw workflow on the Copilot engine in each repository. Its prompt comes from the
base branch, so a PR cannot rewrite its own review. It has read-only permissions, runs threat
detection, and submits one review through safe outputs: findings plus `Confidence score: N/5`.
A PR is ready for me at 5/5 with no unresolved actionable findings on the current head. Copilot
Code Review may run too, but it is advisory: it reads its instructions from the PR's head branch.

**What stays with me.** The verification layers narrow what I review; they don't replace me. I
approve the contract before the Test and Code sessions start, and I approve and merge the PR.
Sessions are roles, not `agents/` definitions.

**Rejected: one implementer per change** that writes its own tests test-first, then hands the
diff to reviewers (rstack's workflow with Greptile, superpowers' `subagent-driven-development`
with separate spec and quality reviewers). The review there is independent, but the tests are not:
the implementer writes them, so they encode its reading of the task, and the reviewers judge code
against those tests. It is simpler and needs no hand-off artefact. We keep its independent review
as L3 and add what it lacks: tests written from the issue by a session that never sees the code.

**Costs we accept.** Acceptance tests are written before the code exists, so the seams must be
agreed in the contract. Each repository needs the verifier workflow and Copilot requests for it.
Unit tests are no longer the default, so complex internals need an explicit exception to get them.
