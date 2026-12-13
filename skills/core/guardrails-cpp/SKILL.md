---
name: guardrails-cpp
description: Set up deterministic C++ guardrails (format, naming, bug patterns, warnings, public-interface tests) behind `just check` in a CMake repository. Use when setup-project hands over a C++ repository, or the user asks to add or tighten C++ linting, formatting or test checks.
---

# C++ guardrails

Checks that fail CI hold for every change, whoever wrote it; rules in a prompt do not. Set up the categories below in order, each as a recipe of `just check`, and leave the repository passing.

## Rules

- **Calibrate, don't impose.** Read the existing code first. Formatting and naming follow what the project already does; a disabled check names the project idiom it conflicts with.
- **Changed lines only.** Measure drift first (`git-clang-format --diff` against the root commit, `clang-tidy` on a few TUs). If existing code would fail, check only lines changed against the PR base. A wholesale reformat is its own PR, listed in `.git-blame-ignore-revs`.
- **Pin tools.** `uvx --from clang-format==<v>` and `uvx --from clang-tidy==<v>` give the same binaries locally and in CI. Pin GitHub Actions by SHA.
- **Prove every check.** Plant one violation per check, confirm it fails with the expected message, revert. A check never seen failing is not a guardrail.
- **Exceptions only shrink.** Every exception has a reason, and a stale exception fails the check.
- **Report, don't fix.** Findings in untouched code go into the guardrails README and to the user, not into this PR. Keep the PR ≤ ~400 lines.

## Categories

### 1. Format — clang-format

Start from the closest existing style (the project's, a dependency's, or LLVM) and adjust brace and lambda options until untouched files change least. Commit only the options that differ from `BasedOnStyle`. Check that the trimmed file formats every file byte-identically to the full dump.

Recipes: `format-check` (`git-clang-format --diff <merge-base> -- <dirs>`) and `format` (same, without `--diff`).
Plant: a misformatted line in a changed file.

### 2. Lint and naming — clang-tidy

Enable `bugprone-*`, `modernize-*` and `readability-identifier-naming`. Set `WarningsAsErrors` to those families, not `'*'`. Set `HeaderFilterRegex` to the project's own headers (e.g. `'.*/(include/<project>|test/unit)/.*'`); without it, findings in headers are suppressed and `-line-filter` cannot bring them back.

Naming: one case style per kind, plus `IgnoredRegexp` for the project's real conventions (a leading `_` for implementation details, `_t` on type template parameters, domain tokens, gtest's `SetUp`/`TearDown`/`GetParam`/`TestBody`). Loosen a rule only for a convention seen in several places, never for a single outlier.

Use [`tidy_changed_lines.sh`](references/tidy_changed_lines.sh) rather than `clang-tidy-diff.py` when:
- the library is header-only (headers have no compile command; the script analyses them through the test TUs and through one generated TU per changed header, so headers no test includes are still checked);
- clang cannot parse the code that gcc accepts (the script ignores clang compile errors and fails only on check findings);
- the build uses `-Werror` (it passes `-Wno-error`, because compiler errors bypass `-line-filter`).

It still fails when clang-tidy itself fails (missing tool, bad config), so ignoring parse errors never turns into a silent pass.

Plant: a bad name in a test, a bad name in a header, a use-after-move.

### 3. Type checks — compiler warnings

`-Wall -Wextra -pedantic -Werror` in the test build. Add a second compiler (clang next to gcc) only if the code builds with it. If it does not, record the error count in the README as a known gap and don't fix it here.

Plant: an unused variable.

### 4. Public-interface boundary

Tests exercise what users can call. [`check_internal_access.sh`](references/check_internal_access.sh) fails when a test reaches `detail::` or `::_name` without an entry in the allowlist, and when an entry has gone stale. Seed the allowlist with today's offenders, each with a reason; configuration constants that tests legitimately read are candidates to become public.

Header self-containment (every public header compiles alone) belongs here too. If the existing header test fails, keep it as a separate recipe outside `check` and list the failures.

Plant: a new `detail::` use in a test; an allowlist entry for a file that no longer needs it.

### 5. Tests

The existing framework (GoogleTest, Catch2) through `ctest --output-on-failure`. Add no tests here; this category only wires the runner into `just check`.

Plant: a failing assertion.

### 6. Single check command — `just check`

A plain [`justfile`](references/justfile), not CMake presets: `check: lint test`, `lint: format-check internal-access tidy`. The merge base comes from `GUARDRAILS_BASE` (default `origin/<default-branch>`). Add `/build/` to `.gitignore`.

CI: a separate lint job ([`guardrails.yml`](references/guardrails.yml)) in the project's existing build image, `fetch-depth: 0`, `persist-credentials: false`, `contents: read`. The base is `origin/<base_ref>` on PRs and `github.event.before` on pushes; against `HEAD` a push would check nothing. Leave the existing build matrix alone.

### 7. Profile-driven extras

Only when the security profile calls for them, each as its own recipe and PR:

| Profile signal | Extra |
|---|---|
| parses untrusted input | libFuzzer target + ASan/UBSan build |
| memory-unsafe internals, pointer arithmetic | ASan/UBSan test build |
| public or security-sensitive repository | CodeQL |
| test suite trusted to catch regressions | Mull mutation testing (scheduled, not per PR) |

## Done when

- `just check` passes on the untouched tree, and the CI lint job is green.
- A table in the PR shows each planted violation, the recipe that caught it, and the message.
- `<tests>/guardrails/README.md` lists the checks, the changed-lines policy, the exceptions and the known gaps.
- The change report names the findings left in existing code.
