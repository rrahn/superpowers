# 04: Reusable guardrails workflow

**What to build:** `.github/workflows/agent-guardrails.yml` (`on: workflow_call`) running gitleaks, Semgrep (`guardrails/semgrep/` + `p/default`), and the caller's `check-command`. A caller workflow in this repository runs it against `guardrails/fixtures/`.

**Blocked by:** —

**Status:** todo

- [ ] Inputs: `check-command`, `semgrep-config`, `setup`; documented in the workflow header
- [ ] Action SHAs pinned; `permissions: contents: read`
- [ ] Semgrep rules are checked out from `rrahn/superpowers` at the workflow's own commit (`job.workflow_sha`), so callers scan with rules from the same pinned revision; verified from an external caller repository
- [ ] Fixture with a known secret-like string and a known Semgrep hit fails as expected
- [ ] First custom Semgrep rule covers something the language linters cannot (Python private imports are ruff `PLC2701`, ticket 11)
