# 04: Security-scan workflows

**What to build:** two workflow templates under `templates/repo/.github/workflows/` (ADR-0003): `ci_secrets.yml` (gitleaks) and `ci_semgrep.yml` (Semgrep with `guardrails/semgrep/` + `p/default`). A test workflow in this repository runs both against `guardrails/fixtures/`.

**Blocked by:** —

**Status:** todo

- [ ] Action SHAs pinned; `permissions: contents: read`
- [ ] `ci_semgrep.yml` checks out `rrahn/superpowers` at a pinned SHA, written by `setup-project`, so a repository scans with a known revision of the rules; verified from an external repository
- [ ] Fixture with a known secret-like string and a known Semgrep hit fails as expected, each in its own workflow
- [ ] First custom Semgrep rule covers something the language linters cannot (Python private imports are ruff `PLC2701`, ticket 11)
