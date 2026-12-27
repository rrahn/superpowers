# 09: `setup-project`

**What to build:** `skills/core/setup-project/` (user-invoked). Explore the repository, present findings, then one question at a time with a recommended default: language(s), security profile, templates via `skillctl init`, always-on block, security-scan workflows (`ci_secrets.yml`, `ci_semgrep.yml`, ticket 04). Then invoke `guardrails-<language>` for each language (ADR-0005).

**Blocked by:** 03, 04, 05, 06

**Status:** todo

- [ ] Detects language(s) from marker files and asks to confirm; supports more than one per repo
- [ ] Unknown language: stops and says which guardrails skill is missing
- [ ] Never overwrites existing config without asking; reports written / skipped files
- [ ] Ends with a change report of what was set up and what was deferred
- [ ] Asks for the acceptance-test seam and the verifier setup (story 25); the checks behind them come with ticket 16
