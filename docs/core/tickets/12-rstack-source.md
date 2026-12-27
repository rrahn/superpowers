# 12: rstack source

**What to build:** `skillctl sources add rstack --github michaelshimeles/rstack --ref main --path ''`, then `skillctl upstream sync rstack unslop before-and-after evidence-driven-testing`. Without the skill paths, sync would vendor every pending upstream skill. Licenses stay in each skill folder.

**Blocked by:** none

**Status:** todo

- [ ] `skills/sources.toml` records the upstream; `skillctl sources list` shows it
- [ ] Vendored skills match upstream byte for byte
- [ ] `greploop`, `greploop-apps`, `new-feature`, and `code-structure` are not vendored, with the reason in the collection README (replaced by ticket 14, covered by `using-git-worktrees`, covered by `codebase-design`)
