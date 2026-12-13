---
name: guardrails-python
description: Set up deterministic Python guardrails (format, naming, bug and security patterns, types, public-interface tests) behind `just check` in a uv project. Use when setup-project hands over a Python repository, or the user asks to add or tighten Python linting, typing or test checks.
---

# Python guardrails

Checks that fail CI hold for every change, whoever wrote it; rules in a prompt do not. Set up the project in order: calibrate, scaffold only what's missing, prove each check, define the local `just check`, then create the selected CI workflows. For uv usage itself (`uv run`, `uv sync`, project layout) follow `python-uv`; this skill only decides what is checked.

## Rules

- **Calibrate, don't impose.** Run the full rule set on the existing code first. Where a rule fires a lot, decide with the user: fix in a separate PR, scope with `per-file-ignores` and a reason, or drop the rule with a reason. Never sprinkle `# noqa`.
- **One tool per job.** ruff for format and lint, ty for types, pytest for tests. No extra linters when a ruff rule exists.
- **Pin through the lockfile.** Dev tools live in `[dependency-groups] dev` and run via `uv run`; CI uses `uv sync --locked`. Pin GitHub Actions by SHA.
- **Prove every check.** Plant one violation per check, confirm `just check` fails with the expected rule, revert. A check never seen failing is not a guardrail.
- **Report, don't fix.** Findings in untouched code go to the user and a follow-up PR, not into the setup PR.

## Categories

Config: [`pyproject.toml`](references/pyproject.toml) fragment.

### 1. Format: `ruff format`

`ruff format --check .` in its own `format-check` recipe and CI workflow. If the code has never been formatted, format it in its own commit and list that commit in `.git-blame-ignore-revs`.

Plant: `x = {  "a":1 }`.

### 2. Lint and naming: ruff

Floor: `E`, `W`, `F`, `I`, `UP`, `B`, `S`, `N`, `SIM`, `RUF`. Add `D` (pydocstyle, google convention) when the project documents its interfaces. In tests, ignore `S101` (assert) and docstring rules, nothing more.

Plant: `def BadName()` (`invalid-function-name`), a mutable default (`mutable-argument-default`), `subprocess.call(cmd, shell=True)` (`subprocess-popen-with-shell-equals-true`).

Recent ruff versions print rule names (`invalid-function-name`), not codes (`N802`). Match planted-violation output on either.

### 3. Type checks: ty

`ty check` (project-root discovery; pass paths only to narrow it). Set `python-version` in `[tool.ty.environment]`. Gradual typing is fine; a new `# type: ignore` needs a reason in the same line.

Plant: `count: int = "three"` (`invalid-assignment`).

### 4. Public-interface boundary: ruff `SLF001` + `PLC2701`

Tests exercise what users of the package can call. `SLF001` fails on `obj._name` and `PLC2701` on `from pkg.mod import _name` from another module. `PLC2701` is a preview rule, so enable it with `preview = true` plus `explicit-preview-rules = true`. `explicit-preview-rules` limits which preview *rules* run, but `preview = true` can still change how stable rules behave. Diff `ruff check --no-preview` against `ruff check` on setup and on every ruff upgrade (ruff is pinned by the lockfile), and record any differences in the change report.

`PLC2701` skips relative imports and imports within the importing file's own top-level package. The boundary therefore holds for tests in a separate top-level `tests/` directory that use absolute imports, which is the layout this skill sets up. If tests live inside the package, move them out or accept the gap and name it in the change report.

If existing tests reach private names, list each file under `per-file-ignores` with a reason comment, and shrink that list over time.

Plant: a private import and a private attribute access in a test.

### 5. Tests: pytest

`testpaths`, `--strict-markers`. Snapshot tests (syrupy) are fine for CLI output. Group tests in classes per unit under test.

Plant: `assert 1 == 2`.

### 6. One local command: `just check`

[`justfile`](references/justfile): `check: format-check lint typecheck test`. `just check` is the local command before pushing.

### 7. CI workflows

Ask which CI workflows to create; default to each check not already covered by the project's CI. Create one file per check from [`workflows/`](references/workflows/) in `.github/workflows/`. Each workflow installs dependencies with `uv sync --locked`, then runs exactly one `just` recipe. Never add a workflow that runs `just check`; keep existing workflows unchanged and report skipped checks (ADR-0003).

| File | Runs | Create when |
|---|---|---|
| `ci_format.yml` | `just format-check` | not already covered |
| `ci_lint.yml` | `just lint` | not already covered |
| `ci_typecheck.yml` | `just typecheck` | not already covered |
| `ci_unit.yml` | `just test` | the project's CI does not run unit tests yet |

Replace `<default-branch>` with the project's base branch. Pin every action to a commit SHA with its version as a comment.

Plant a violation for each selected recipe and verify that only its workflow fails; revert the violation.

### 8. Profile-driven extras

Only when the security profile calls for them, each as its own recipe and PR:

| Profile signal | Extra |
|---|---|
| parses untrusted input, pure functions with invariants | Hypothesis property tests |
| ships dependencies to users or servers | `uv export --format requirements-txt --no-emit-project -o audit.txt && uvx pip-audit -r audit.txt --disable-pip` in CI (audits the lockfile; bare `uvx pip-audit` audits its own environment) |
| test suite trusted to catch regressions | mutmut (scheduled, not per PR) |

## Done when

- `just check` passes on the untouched tree.
- Each selected CI workflow runs one recipe and was proven to fail independently.
- A table in the PR shows each planted violation and the rule that caught it.
- The change report names findings left in existing code and any `per-file-ignores` added.
