# 01: Working agreement replaces the superpowers bootstrap

**What to build:** `skills/core/working-agreement/SKILL.md` (contract first, approval gate, PR ≤ ~400 changed lines with refactors in separate commits, change report at the end) and its digest in `skills/core/RULES.md`. `hooks/session-start` and plugin manifests inject `RULES.md` instead of `using-superpowers`. Confirm Copilot's always-on instruction locations for both scopes and record them in ADR-0004.

**Blocked by:** —

**Status:** todo

- [ ] Contract format defined: public signatures, test names, ADR if a decision is made
- [ ] Agent stops at the approval gate; trivial changes (typo, one-line fix) are exempt and say so
- [ ] Change report format defined (intent, interface changes, new dependencies, deviations, security-relevant, look here first)
- [ ] `RULES.md` ≤ ~100 lines, shared with ticket 02
- [ ] Session-start hook reads `skills/core/RULES.md`; no longer reads a missing path
- [ ] ADR-0004 lists the confirmed global and repository always-on locations for Copilot
- [ ] `skills/sources.toml` declares `core` as internally maintained
