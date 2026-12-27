# 12: rstack source

**What to build:** `skillctl sources add rstack --github michaelshimeles/rstack --ref main --path ''`, then `skillctl upstream sync rstack unslop before-and-after`. Without the skill paths, sync would vendor every pending upstream skill. Licenses stay in each skill folder: `unslop` is MIT; `before-and-after` is PolyForm Shield 1.0.0, which allows redistribution with its notice but not in a competing product.

rstack has no top-level license, so its own skills (`new-feature`, `code-structure`, `evidence-driven-testing`) carry no permission to redistribute. They are not vendored. `evidence-driven-testing` is vendored only if the author adds a license; until then, `skills/rstack/README.md` points to the upstream install.

**Blocked by:** none

**Status:** todo

- [ ] `skills/sources.toml` records the upstream; `skillctl sources list` shows it
- [ ] Vendored skills match upstream byte for byte
- [ ] `greploop` and `greploop-apps` are not vendored (replaced by ticket 14); `new-feature`, `code-structure`, and `evidence-driven-testing` are not vendored (no license; the first two are also covered by `using-git-worktrees` and `codebase-design`). The collection README gives these reasons
