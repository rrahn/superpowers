# 02: Engineering standards

**What to build:** the engineering rules in `skills/core/RULES.md` in the four-part format (ADR-0002): naming, simple design, Rule of Three, deep modules, testing public contracts only. `skills/core/engineering-standards/` holds the depth: examples and `references/` links to sources (Beck's rules, Ousterhout, Metz, SWE at Google ch. 12) instead of copies.

**Blocked by:** 01

**Status:** todo

- [ ] Rules live in the always-on `RULES.md`; the skill holds examples and references only
- [ ] `RULES.md` stays within the shared ~100-line budget after adding them
- [ ] Every rule has principle / applies when / doesn't apply when / if unsure
- [ ] Pattern rule: propose a pattern in the contract together with the rejected simpler option
- [ ] Testing rule: tests use only public interfaces; exceptions are listed in the repository
- [ ] Overlap with `misc/design-patterns` and `mattpocock/codebase-design` resolved (link, don't duplicate)
