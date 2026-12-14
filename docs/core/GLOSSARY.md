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
