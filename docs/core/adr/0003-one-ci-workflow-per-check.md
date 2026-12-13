# 0003: One CI workflow file per check, written at setup; templates via `skillctl init`

**Status:** accepted

CI checks are sensors for the agent: a red check should name what broke without anyone reading
logs. So every check is its own workflow file in the repository (`ci_format.yml`, `ci_lint.yml`,
`ci_secrets.yml`, …), never one workflow that runs `just check`. `just check` is what the agent
runs locally before pushing.

The setup skills write these files: `setup-project` the language-neutral ones (secret scanning,
Semgrep), `guardrails-<language>` one per recipe, after asking which to create. Each language
workflow only calls `just <recipe>`, so the logic lives in the repository's `justfile` and CI
cannot drift from local runs.

We rejected a shared reusable workflow (`uses: rrahn/superpowers/...@<sha>`). It would update
everywhere by bumping one reference, but it bundles all checks into one sensor and hides the
repository's CI behind an indirection. The cost we accept: workflow files are copied, so an
improvement to a template reaches a repository only when setup is re-run there.

Repository templates are edited per repo (security profile, glossary, AGENTS.md). `skillctl init`
copies them once and never overwrites without `--force`.
