# 10: `guardrails-cpp`

**What to build:** `skills/core/guardrails-cpp/` with the setup sequence from ADR-0005, proven on `pairwise_aligner` (header-only, CMake, GoogleTest, gcc + clang CI).

| Category | Tooling |
|---|---|
| Format | clang-format |
| Lint and naming | clang-tidy (`readability-identifier-naming`, `bugprone-*`, `modernize-*`) |
| Type checks | `-Wall -Wextra -Wpedantic -Werror`; clang as second compiler where the code builds with it |
| Public-interface boundary | every public header compiles on its own (header test); tests don't include `detail/` except listed exceptions |
| Tests | GoogleTest via ctest |
| Single check command | `just check` (plain justfile over cmake + ctest) |
| CI | one workflow file per recipe, chosen at setup ([`workflows/`](../../../skills/core/guardrails-cpp/references/workflows/)) |
| Profile-driven extras | ASan/UBSan, libFuzzer, CodeQL, Mull |

**Blocked by:** 09

**Status:** done — skill written from the `pairwise_aligner` trial (rrahn/pairwise_aligner#44); `setup-project` (09) will invoke it

- [x] Each category ends with a planted violation that fails `just check`, then is reverted
- [x] Existing code is not reformatted wholesale in the same PR; formatting lands as its own commit or PR
- [x] `pairwise_aligner`'s current `detail` tests listed as exceptions, with a reason each
- [x] Applied to `pairwise_aligner` in its own PR (≤ ~400 changed lines excluding pure formatting)

**Trial notes:**

- Drift is large (every file deviates from the seqan3 style), so format and tidy check changed lines only; a reformat PR follows.
- clang cannot compile the library, so there is no second compiler yet; the tidy wrapper ignores clang parse errors.
- The header self-containment test fails today; it is a separate recipe, not part of `check`.
- CMake presets were not needed; a plain justfile is simpler.

**Extended by:** ticket 16 (complexity, duplication, dead code, dependency scan; acceptance tests at the public API).
