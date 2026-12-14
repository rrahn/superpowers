# 06: Install a whole collection and its always-on block

**What to build:** `skillctl install --collection C [--scope ...] [--force]` installs every catalog skill in the collection. If the collection has a `RULES.md`, it is written as a marker-delimited managed block into the scope's always-on instructions file (ADR-0004).

**Blocked by:** 01

**Status:** todo

- [ ] Same atomicity and overwrite rules as single installs, per skill
- [ ] Reports installed / skipped per skill; non-zero exit if any failed
- [ ] Mutually exclusive with `NAME`
- [ ] Managed block is created, updated in place on reinstall, and text outside the markers is untouched
- [ ] The block is recorded in the scope's lockfile
- [ ] Fresh session in the global scope and in a repository scope answers from the block (recorded in the ticket)
