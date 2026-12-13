# 10: `guardrails-cpp`

**What to build:** `skills/core/guardrails-cpp/` with one section per category (ADR-0005), proven on `pairwise_aligner` (header-only, CMake, GoogleTest, gcc + clang CI).

| Category | Tooling |
|---|---|
| Format | clang-format |
| Lint and naming | clang-tidy (`readability-identifier-naming`, `bugprone-*`, `modernize-*`) |
| Type checks | `-Wall -Wextra -Wpedantic -Werror`, gcc and clang |
| Public-interface boundary | every public header compiles on its own (header test); tests don't include `detail/` except listed exceptions |
| Tests | GoogleTest via ctest |
| Single check command | `just check` over CMake presets + ctest |
| Profile-driven extras | ASan/UBSan, libFuzzer, CodeQL, Mull |

**Blocked by:** 09

**Status:** todo

- [ ] Each category ends with a planted violation that fails `just check`, then is reverted
- [ ] Existing code is not reformatted wholesale in the same PR; formatting lands as its own commit or PR
- [ ] `pairwise_aligner`'s current `detail` tests listed as exceptions, with a reason each
- [ ] Applied to `pairwise_aligner` in its own PR (≤ ~400 changed lines excluding pure formatting)
