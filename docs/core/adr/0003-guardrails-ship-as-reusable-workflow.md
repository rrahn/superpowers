# 0003: Guardrails ship as a reusable workflow, templates via `skillctl init`

**Status:** accepted

`skillctl` installs skills only. Guardrails must run in CI, and copying workflow files into every
repository means they drift. A reusable workflow (`uses: rrahn/superpowers/.github/workflows/agent-guardrails.yml@<sha>`)
updates everywhere by bumping one reference, and each repository keeps its own language checks behind
a `check-command` input.

Repository templates are different: they're meant to be edited per repo (security profile, glossary,
AGENTS.md). `skillctl init` copies them once and never overwrites without `--force`.
