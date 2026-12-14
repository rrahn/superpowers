# 05: `skillctl init` and repository templates

**What to build:** `templates/repo/` (AGENTS.md skeleton, `GLOSSARY.md`, `docs/adr/0000-template.md`, `docs/security-profile.md`, `.github/pull_request_template.md` with the change report, security-scan workflows from ticket 04). `skillctl init [--force]` copies them into the current repository.

**Blocked by:** 03, 04

**Status:** todo

- [ ] Fails clearly outside a git repository
- [ ] Never overwrites without `--force`; reports written and skipped files as a table (text + SVG snapshot)
- [ ] Templates come from the catalog repository at the configured ref, like skills
- [ ] AGENTS.md skeleton stays under ~60 lines and links to core instead of copying it
