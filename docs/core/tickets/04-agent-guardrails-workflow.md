# 04: Reusable guardrails workflow

**What to build:** `.github/workflows/agent-guardrails.yml` (`on: workflow_call`) running gitleaks, Semgrep (`guardrails/semgrep/` + `p/default`), and the caller's `check-command`. A caller workflow in this repository runs it against `guardrails/fixtures/`.

**Blocked by:** —

**Status:** todo

- [ ] Inputs: `check-command`, `semgrep-config`, `setup`; documented in the workflow header
- [ ] Action SHAs pinned; `permissions: contents: read`
- [ ] Fixture with a known secret-like string and a known Semgrep hit fails as expected
- [ ] First custom Semgrep rule: tests must not import private (`_`-prefixed) names (Python)
