# Glossary

Domain language for `core`. Use these terms in skills, templates, tickets, and PRs.

**Core**: the `skills/core/` collection plus templates, guardrails, and evals that state my
engineering standard. _Avoid_: framework, OS, methodology.

**Rule**: an instruction the agent sees in every session, with four parts: principle, applies when,
doesn't apply when, if unsure. Probabilistic — the agent may still ignore it.
_Avoid_: policy, guideline.

**Guardrail**: a mechanical check (lint rule, architecture test, Semgrep rule, secret scan) that
fails the build. Deterministic. _Avoid_: gate, hook.

**Contract**: the public signatures, test names, and (if a decision is made) ADR an agent proposes
before implementing. _Avoid_: design doc, plan.

**Approval gate**: the point after the contract where the agent stops until I approve it.

**Change report**: the ~15-line summary that ends every change: intent, interface changes, new
dependencies, deviations from the contract, security-relevant changes, where to look first.
_Avoid_: summary, changelog.

**Security profile**: the one-page `docs/security-profile.md` in a repository: assets, actors,
trust boundaries, target ASVS level, accepted risks.

**Correction**: something I changed or asked to change in review. Its outcome is a guardrail, a
rule, or a deliberate "nothing".

**Eval task**: a fixed task with a starting state and a rubric, used to compare models and rules.

**Hand-off artefact**: the GitHub issue holding the approved contract, its acceptance scenarios,
and their seams. Sessions start from it, not from another session's history. _Avoid_: plan file,
context dump.

**Session**: one role in the hand-off (Plan, Test, Code, Verify) run with its own context and
worktree. _Avoid_: agent, when you mean an `agents/` definition.

**Seam**: the public boundary a test runs at (a browser page, an HTTP API, a CLI, a library's
public API). Agreed in the contract.

**Acceptance test**: a test of one acceptance scenario at its seam, written by the Test session
and shown to fail on the base branch before the Code session starts. _Avoid_: unit test, spec test.

**Verification layer**: L1 static (reads the code), L2 dynamic (runs the code), L3 agentic (an
agent uses the code). Run in that order.

**Verifier**: the L3 reviewer whose instructions come from the base branch, so a PR cannot change
them. Posts findings and a confidence score. _Avoid_: gate, judge.

**Confidence score**: the verifier's 0–5 rating of the current head; 5 means ready for my approval.
It counts only with no unresolved actionable findings.
