# 11: `guardrails-python`

**What to build:** `skills/core/guardrails-python/` with the setup sequence from ADR-0005, proven on `app/`. Links to `ai2code/python-uv` for uv usage instead of duplicating it. Provide one CI workflow template per recipe.

| Category | Tooling |
|---|---|
| Format | ruff format |
| Lint and naming | ruff (`N`, `B`, `S`, …) |
| Type checks | ty |
| Public-interface boundary | ruff `SLF001` + `PLC2701` (private access and private imports across modules) |
| Tests | pytest |
| Single check command | `just check` via uv |
| CI | one workflow per recipe, chosen at setup |
| Profile-driven extras | Hypothesis, mutmut, pip-audit |

**Blocked by:** 09

**Status:** done: skill written from the `app/` trial; boundary rules added in #28; per-recipe CI templates added

- [x] Each category ends with a planted violation that fails `just check`, then is reverted
- [x] `app/` passes unchanged or with a minimal, separate PR

**Trial notes:**

- `app/` already covered format, lint, types and tests; the only gap was the boundary, closed with two ruff rules (#28) instead of Semgrep.
- `PLC2701` is preview-only. `explicit-preview-rules` limits which preview rules run, but preview can still alter stable rules; on `app/` with ruff 0.17.1 the output is identical with and without preview.
