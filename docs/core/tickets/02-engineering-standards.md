# 02: Engineering standards

**What to build:** `skills/core/engineering-standards/` with a short `SKILL.md` of rules in the four-part format (ADR-0002) covering naming, simple design, Rule of Three, deep modules, and testing public contracts only; `references/` links to sources (Beck's rules, Ousterhout, Metz, SWE at Google ch. 12) instead of copying them.

**Blocked by:** 01

**Status:** todo

- [ ] Every rule has principle / applies when / doesn't apply when / if unsure
- [ ] Pattern rule: propose a pattern in the contract together with the rejected simpler option
- [ ] Testing rule: tests import only public names; private helpers are covered through their callers
- [ ] Overlap with `misc/design-patterns` and `mattpocock/codebase-design` resolved (link, don't duplicate)
