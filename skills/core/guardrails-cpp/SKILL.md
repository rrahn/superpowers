---
name: guardrails-cpp
description: Set up deterministic C++ guardrails (build and test scaffold, header test, public-interface tests, format, naming, bug patterns) behind `just check` in a CMake repository. Use when setup-project hands over a C++ repository, or the user asks to add or tighten C++ test, lint or format checks.
---

# C++ guardrails

A guardrail is a command that fails on a violation, on any machine, whoever wrote the code. Every guardrail is a recipe in the [`justfile`](references/justfile); `just check` runs all of them; the agent runs it before pushing. In CI, each recipe is its own workflow: a separate sensor whose failure tells the agent exactly what broke.

## Ask first

One question at a time, with the recommended default:

1. **Header-only library?** Yes → set up the header test (part 2). No → skip it.
2. **Base branch** for changed-line checks (default: the remote's default branch).
3. **Which existing parts to keep**: if CMake, a test framework or a test layout exist, adapt to them; never replace them.
4. **Which CI workflows to set up**: offer one workflow per recipe (part 5). Default: all that apply, minus any the project's CI already runs (often unit tests).

## Rules

- **Calibrate, don't impose.** Formatting and naming follow what the code already does. Every disabled check names the project idiom it conflicts with.
- **Changed lines only, when drift is large.** Measure first (`git-clang-format --diff` against the root commit). If existing code would fail, format and tidy check only lines changed against the base. A wholesale reformat is its own PR, listed in `.git-blame-ignore-revs`.
- **Pin tools.** `uvx --from clang-format==<v>` and `uvx --from clang-tidy==<v>`.
- **Prove every check.** Plant one violation, confirm the recipe fails with the expected message, revert.
- **Exceptions only shrink.** Each has a reason; a stale one fails the check.
- **A failing check stays in `check`.** If existing code fails it, that is a separate problem: report it, fix it in its own PR.

## 1. Scaffold

Create only what is missing:

- `test/unit/CMakeLists.txt` building one executable per `*_test.cpp`, registered with ctest.
- GoogleTest via `FetchContent` (pinned tag).
- Warnings as errors in the test build: `-Wall -Wextra -pedantic -Werror`.
- `CMAKE_EXPORT_COMPILE_COMMANDS=ON` (clang-tidy needs it).
- `/build/` in `.gitignore`.

Plant: an unused variable → `just test` fails.

## 2. Tests

| Recipe | Checks | Plant |
|---|---|---|
| `test` | unit tests pass (`ctest --output-on-failure`) | a failing assertion |
| `internal-access` | unit tests use only the public interface | a new `detail::` use in a test; a stale allowlist entry; an entry without a reason |
| `header-test` (header-only) | every public header compiles on its own and has a header guard | a header that uses `std::vector` without `<vector>` |

**Public interface only.** [`check_internal_access.sh`](references/check_internal_access.sh) searches the unit tests for the project's markers of internal code (default: `detail::` and `::_name`; set `GUARDRAILS_INTERNAL_PATTERN` to match the project). A test that uses them must be listed in the allowlist with a reason. Seed the list with today's offenders.

**Header test.** One generated TU per public header that includes it twice: catches missing includes and missing guards. Reuse the project's header test if it has one; otherwise generate the TUs in CMake with `file(GLOB_RECURSE … *.hpp)`.

## 3. Static checks

| Recipe | Tool | Plant |
|---|---|---|
| `format-check` | `git-clang-format --diff <merge-base>` | a misformatted line |
| `tidy` | clang-tidy via [`tidy_changed_lines.sh`](references/tidy_changed_lines.sh) | a bad name in a test and in a header; a use-after-move |

**Format.** Start from the closest existing style (the project's, a dependency's, or LLVM). Tune brace and lambda options until untouched files change least. Commit only the options that differ from `BasedOnStyle`, and check that the trimmed file formats every file byte-identically to the full dump.

**Tidy.** Enable `bugprone-*`, `modernize-*` and `readability-identifier-naming`, with `WarningsAsErrors` set to those families. Set `HeaderFilterRegex` to the project's headers; without it, header findings are suppressed. Naming: one case style per kind, plus `IgnoredRegexp` for conventions seen in several places (a leading `_` for internals, `_t` on type template parameters, gtest's `SetUp`/`TearDown`/`GetParam`/`TestBody`).

The wrapper exists because `clang-tidy-diff.py` falls short:
- In a header-only library, headers have no compile command. The wrapper analyses them through the test TUs and through one generated TU per changed header.
- clang may not parse code that gcc accepts. The wrapper ignores clang compile errors but fails on findings and on tool failures.
- Builds with `-Werror` turn warnings into errors that bypass `-line-filter`. The wrapper passes `-Wno-error`.

## 4. One command

```text
just check
├── lint          format-check, internal-access, tidy
├── test          configure, build, ctest
└── header-test   header-only libraries
just format       rewrites formatting of the changed lines
```

`GUARDRAILS_BASE` overrides the base (default `origin/<default-branch>`). The CI workflows set it: on a PR, to the target branch; on a push, to the previous commit.

## 5. CI workflows

Create one workflow file per recipe chosen in "Ask first", never one workflow running `just check`: a red check then names what broke without reading logs. Each file calls `just <recipe>`, so CI and local runs cannot drift.

For each chosen file:

1. Create `.github/workflows/<file>` from its template in [`workflows/`](references/workflows/). If the project names its workflows differently, follow its naming and say so in the change report.
2. Replace `<default-branch>` with the base branch and `<toolchain-image>` with the compiler image the project's CI already uses (or a setup step that installs the compiler and CMake).
3. Pin every action to a commit SHA, with the version as a comment.
4. Prove it: push a branch with the recipe's planted violation; only this workflow turns red. Revert.

| File | Name | Runs | Create when |
|---|---|---|---|
| `ci_format.yml` | Format | `just format-check` | always |
| `ci_lint.yml` | Lint | `just tidy` | always |
| `ci_public_interface.yml` | Public interface | `just internal-access` | always |
| `ci_unit.yml` | Unit | `just test` | the project's CI does not run unit tests yet |
| `ci_header.yml` | Header | `just header-test` | header-only library |

Never edit or delete the project's existing workflows; if one already runs a recipe, skip that file and say so.

## 6. Profile-driven extras

Only when the security profile calls for them, each as its own recipe and PR:

| Profile signal | Extra |
|---|---|
| parses untrusted input | libFuzzer target + ASan/UBSan build |
| memory-unsafe internals | ASan/UBSan test build |
| test suite trusted to catch regressions | Mull mutation testing |

## Done when

- Every recipe was seen failing on its planted violation.
- Every chosen CI workflow file exists and was seen red on its planted violation, alone.
- `test/guardrails/README.md` lists the recipes, the exceptions and the known failures in existing code.
- The change report names what fails today and why.
