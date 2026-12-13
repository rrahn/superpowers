# 01: Working agreement replaces the superpowers bootstrap

**What to build:** `skills/core/working-agreement/SKILL.md` (≤ 100 lines): contract first, approval gate, PR ≤ ~400 changed lines with refactors in separate commits, change report at the end. `hooks/session-start` and plugin manifests load it instead of `using-superpowers`.

**Blocked by:** —

**Status:** todo

- [ ] Contract format defined: public signatures, test names, ADR if a decision is made
- [ ] Agent stops at the approval gate; trivial changes (typo, one-line fix) are exempt and say so
- [ ] Change report format defined (intent, interface changes, new dependencies, deviations, security-relevant, look here first)
- [ ] Session-start hook reads `skills/core/working-agreement/SKILL.md`; no longer reads a missing path
- [ ] `skills/sources.toml` declares `core` as internally maintained
