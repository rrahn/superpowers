# 11: `guardrails-python`

**What to build:** `skills/core/guardrails-python/` with the setup sequence from ADR-0005, proven on `app/`. Links to `ai2code/python-uv` for uv usage instead of duplicating it. Provide one CI workflow template per recipe.

| Category | Tooling |
|---|---|
| Format | ruff format |
| Lint and naming | ruff (`N`, `B`, `S`, …) |
| Type checks | ty |
| Public-interface boundary | tests don't import `_private` names (Semgrep rule from ticket 04) |
| Tests | pytest |
| Single check command | `just check` via uv |
| CI | one workflow per recipe, chosen at setup |
| Profile-driven extras | Hypothesis, mutmut, pip-audit |

**Blocked by:** 09

**Status:** todo

- [ ] Each category ends with a planted violation that fails `just check`, then is reverted
- [ ] `app/` passes unchanged or with a minimal, separate PR
- [ ] Covers the L1 categories of story 21 (complexity, duplication, dead code, dependency scan) or leaves them to ticket 16 with a note
