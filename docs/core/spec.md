# Spec: `core` — my engineering standard for coding agents

Status: draft · Tickets: [tickets/](tickets/) · Vocabulary: [GLOSSARY.md](GLOSSARY.md) · Decisions: [adr/](adr/)

## Problem Statement

Agents produce code that passes their own tests but has poor names, needless abstractions, and
security controls applied by reflex rather than by risk. Self-review loops (agents testing and
reviewing each other) don't fix that: the tests and the review share the implementer's
assumptions. Human oversight does, but a 1000-line diff plus pages of reasoning is unreviewable,
and my time is wasted on problems a check could have found. The catalog in this repository is a library of other people's
workflows (91 skills, 45 agents); none of it states *my* standard, and none of it is enforced.

## Solution

A small `core` collection plus the non-skill pieces a repository needs:

- **Rules** the agent always sees — few, each with when it applies and when it doesn't — shipped
  as one always-on rule block, because skills alone are loaded on demand.
- **`setup-project`**, which asks for the language and hands over to that language's guardrails
  skill (`guardrails-cpp`, `guardrails-python`, …).
- **Guardrails** that enforce what can be checked mechanically: one `just` recipe per check, run
  together by `just check` locally and as one CI workflow file per check.
- **A working agreement** that replaces superpowers' bootstrap: contract first → I approve →
  implement → change report. I review two short artefacts, not the reasoning.
- **Hand-off sessions and layered verification**: the approved contract goes into the issue;
  independent Test and Code sessions work from it; the PR passes static checks, then dynamic tests,
  then an agentic verifier before I am asked to approve and merge. See ADR-0006.
- **A learning loop**: every review correction becomes a guardrail, a rule, or nothing — on purpose.
- **Evals** to check that the rules still help when the model changes.

Everything is plain markdown/TOML/YAML in this repository, so it survives model and harness changes.

## User Stories

### Working agreement

1. As a developer, I want the agent to propose the public contract (signatures, test names, ADR if any) before implementing, so that I catch naming and architecture problems when they're cheap.
2. As a developer, I want implementation to start only after I approve the contract, so that the agent doesn't drift.
3. As a developer, I want every change to end with a change report of at most ~15 lines (intent, interface changes, new dependencies, deviations from the contract, security-relevant changes, where to look first), so that I know what happened without reading the reasoning.
4. As a developer, I want the agent to split work into PRs of at most ~400 changed lines and keep refactors in separate commits, so that diffs stay reviewable.
5. As a developer, I want superpowers' "always invoke a skill" bootstrap gone, so that agents don't run heavy process on small tasks.
6. As a developer, when I ask the agent to investigate a failure or bug, I want it to find the root cause, propose fixes, iterate on them with me, and then ask whether to apply the fix now or open an issue, so that I decide what changes and when.

### Rules

7. As a developer, I want rules on naming, simple design, and when a design pattern is justified, so that code reads like a careful human wrote it.
8. As a developer, I want tests written at the seams agreed in the contract, acceptance and end-to-end tests first, with tests of internals only as listed exceptions, so that refactoring doesn't break tests and tests prove what users see.
9. As a developer, I want each rule to state when it applies, when it doesn't, and what to do when unsure, so that the agent doesn't apply it everywhere.
10. As a developer, I want the always-loaded rules to stay under ~100 lines and be present in every fresh session after installing core, globally or in a repository, so that they don't crowd out the task and "always-on" is verified rather than assumed.

### Security

11. As a developer, I want a one-page security profile per repository (assets, trust boundaries, ASVS level), so that the agent knows which controls matter here.
12. As a developer, I want OWASP guidance consulted against that profile, not applied as a checklist, so that controls appear where trust changes hands and nowhere else.
13. As a developer, I want the agent to flag security-relevant changes outside the profile to me instead of deciding alone, so that I stay in control of risk.

### Guardrails and templates

14. As a developer, I want every check (secret scanning, Semgrep with my own rules, format, lint, tests, …) to be its own CI workflow, so that a red check tells the agent and me what broke without reading logs.
15. As a developer, I want `skillctl init` to drop the repository templates (AGENTS.md, security profile, glossary, ADR folder, PR template with change report) into a repo without overwriting existing files, so that a new repo starts with the standard.
16. As a developer, I want `skillctl install --collection core` to install the whole collection, so that one command sets up a machine or repo.

### Learning loop and evals

17. As a developer, I want a skill that turns a review correction into a proposal (guardrail, rule, or nothing) as a PR to this repository, so that my corrections accumulate instead of repeating.
18. As a developer, I want 3–5 fixed eval tasks with a short rubric, so that I can compare models and rule changes on my own criteria.

### Project setup

19. As a developer, I want one `setup-project` skill that explores the repository, asks which language(s) it uses, and confirms each step with a recommended default, so that setting up a repo is one conversation.
20. As a developer, I want `setup-project` to hand the language-specific work to a guardrails skill per language, so that adding a language means adding one skill, not editing the setup.
21. As a developer, I want every guardrails skill to cover the same categories (format, lint and naming, type checks, complexity, duplication, dead code, dependency scan, public-interface boundary, acceptance tests, single check command, CI workflows, profile-driven extras), so that every repo gets the same floor whatever the language.
22. As a developer, I want each guardrail proven by planting a violation and watching the check fail, so that I know it actually bites.
23. As a developer, I want deliberate exceptions (e.g. tests of SIMD `detail` internals) listed explicitly in the repository, so that new exceptions need a justification.
24. As a developer, I want extras like sanitizers, fuzzing, mutation testing, load tests, or Lighthouse audits enabled only when the security profile or the project type calls for them, so that guardrails don't inflate.
25. As a developer, I want `setup-project` to ask where acceptance tests run (browser, HTTP API, CLI, or a library's public API) and how the verifier is set up, so that every repository has an end-to-end seam and an agentic reviewer.

### Hand-off and verification

26. As a developer, I want the approved contract, including acceptance scenarios and their seams, written into the GitHub issue, so that later sessions start from that artefact instead of a chat history.
27. As a developer, I want a separate Test session to write acceptance tests from the issue and show they fail on the base branch, so that the tests don't share the implementer's assumptions.
28. As a developer, I want the Code session unable to change the Test session's files, enforced by a guardrail, so that code is fitted to the spec and not tests to the code.
29. As a developer, I want static checks, then dynamic tests, then the agentic verifier to run in that order, so that expensive review only sees code the cheap checks accept.
30. As a developer, I want a verifier whose instructions a PR cannot change to review the diff against the issue and post a confidence score from 0 to 5, so that I'm asked to approve only at 5/5 with no unresolved actionable findings on the current head.
31. As a developer, I want the fix loop to stop after 3 verification rounds and ask me, and never merge, so that I stay in control of scope and integration.

## Implementation Decisions

- **Layout.**
  - `skills/core/<skill>/` — the collection; installed with `skillctl` like any other.
  - `templates/repo/` — files `skillctl init` copies into a repository.
  - `templates/repo/.github/workflows/` — language-neutral CI workflows (`ci_secrets.yml`, `ci_semgrep.yml`).
  - `skills/core/guardrails-<language>/references/workflows/` — one CI workflow template per recipe.
  - `guardrails/semgrep/` — my Semgrep rules, checked out by `ci_semgrep.yml`.
  - `evals/<task>/` — task prompt, starting repo state, rubric.
- **Core skills** (names provisional, settled in their tickets):
  - `working-agreement` — depth behind the rule block: contract first, approval gate, PR size,
    change report, with examples.
  - `engineering-standards` — naming, simple design, Rule of Three, deep modules, testing public contracts.
  - `owasp-security-consult` — imported from my existing global skill, extended to read the security profile.
  - `correction-to-check` — the learning loop.
  - `setup-project` — user-invoked; explores, asks for the language(s), runs `skillctl init`, fills
    in the security profile with me, then invokes the matching guardrails skill(s). See ADR-0005.
  - `guardrails-cpp`, `guardrails-python` — user-invoked via `setup-project`; one section per
    guardrail category, each ending with the planted-violation proof.
  - `acceptance-tests` — the Test session: reads the issue only, writes tests at the agreed
    seams, shows them failing on the base branch.
  - `copilot-greploop` — the fix loop on a PR: waits for a fresh verifier review of the current
    head, triages findings (fix, defer, decline), replies and resolves, stops at 5/5 or 3 rounds.
- **Verifier.** A gh-aw workflow template (`templates/repo/.github/workflows/`) on the Copilot
  engine: prompt from the base branch, read-only, threat detection, one review through safe
  outputs with findings and `Confidence score: N/5`. Copilot Code Review is advisory. See ADR-0006.
- **rstack source.** `skills/rstack/` vendors the licensed skills `unslop` and `before-and-after`
  from `michaelshimeles/rstack`. Its own skills have no license and stay upstream. Its Greptile
  `greploop` is not vendored; `copilot-greploop` keeps its freshness checks and 5/5 target.
- **Rule format.** Every rule has four parts: principle, applies when, doesn't apply when, if unsure.
  See ADR-0002.
- **Always-on rule block.** `skills/core/RULES.md` (≤ ~100 lines) holds the working agreement digest
  and the engineering rules; skills hold depth. `skillctl install --collection core` writes it as a
  managed, marker-delimited block into the scope's always-on instructions file (global and
  repository locations confirmed in ADR-0004). Plugin harnesses inject the same file through
  `hooks/session-start`. See ADR-0001, ADR-0004.
- **Enforcement order.** Prefer a guardrail; fall back to a rule; skills hold depth. See ADR-0002.
- **CI: one workflow file per check**, written into the repository at setup; never one workflow
  running `just check`. Language workflows call `just <recipe>`. Pinned action SHAs,
  `contents: read`. See ADR-0003.
- **`skillctl` extensions:** `init [--force]` (copy `templates/repo/`, never overwrite without
  `--force`, report what was written/skipped) and `install --collection C`. Same seams and
  testing rules as the existing app.

## Testing Decisions

- `skillctl` changes follow `app/` testing decisions (CLI seam via `create_app(deps)`, snapshots).
- The security-scan workflows are exercised by a test workflow in this repository against a fixture repo
  under `guardrails/fixtures/` with one known secret-like string and one known Semgrep hit.
- Always-on acceptance: after install in each scope, a fresh session asked "what is your working
  agreement?" answers from the rule block. Recorded manually in the ticket, per harness.
- Guardrails skills are accepted by running them on a real repository per language
  (`pairwise_aligner` for C++, `app/` for Python), with each planted violation failing `just check`.
- `copilot-greploop`'s helper script is tested with recorded GitHub API responses: stale reviews,
  a changed head, the score parser, and thread pagination.
- The verifier is accepted by running it on one real repository and showing a planted defect
  lowers the score.
- Skills and rules are not unit-tested; they are judged by the evals.

## Out of Scope

- A knowledge graph or vector store. The corpus is dozens of documents; grep and links suffice.
- Agents (`agents/`). The Plan, Test, Code, and Verify roles are sessions that share the issue, not
  agent definitions (ADR-0006).
- Harnesses other than Copilot for installation (`skillctl` ADR-0001 still holds).
- Rewriting or deleting the vendored collections.

## Further Notes

- Ticket 01 replaces the broken `using-superpowers` bootstrap with `skills/core/RULES.md` across
  session hooks and supported plugin entry points; the skill remains manually invocable.
