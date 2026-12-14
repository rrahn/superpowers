# 01: Working agreement replaces the superpowers bootstrap

**What to build:** `skills/core/working-agreement/SKILL.md` (contract first, approval gate, PR ≤ ~400 changed lines with refactors in separate commits, change report at the end) and its digest in `skills/core/RULES.md`. Harness entry points deliver `RULES.md` instead of automatically invoking `using-superpowers`. Confirm Copilot's always-on instruction locations for both scopes and record them in ADR-0004.

**Blocked by:** —

**Status:** done; Copilot fresh-session install acceptance is tracked in ticket 06

- [x] Contract format defined: observable behavior, public interfaces, test behaviors, ADR if a decision is made
- [x] Agent stops at the approval gate; trivial changes (typo, one-line fix) are exempt and say so
- [x] Investigation rule, in ADR-0002 form:
  - **Principle:** investigate, propose, iterate with me, then ask "apply the fix now, or open an issue?"
  - **Applies when:** I ask to investigate a failure, bug, failing check or unexpected behaviour.
  - **Doesn't apply when:** I asked for the fix itself, or the failure comes from the agent's own unfinished change in the current task.
  - **If unsure:** report the root cause and stop before changing code.
- [x] Change report format defined (intent, interface changes, new dependencies, deviations, security-relevant, look here first)
- [x] `RULES.md` ≤ ~100 lines, shared with ticket 02
- [x] Session-start hook reads `skills/core/RULES.md`; no longer reads a missing path
- [x] ADR-0004 lists the confirmed global and repository always-on locations for Copilot
- [x] `skills/sources.toml` declares `core` as internally maintained
- [x] `using-superpowers` remains manually invocable but no longer auto-activates
- [x] Session-hook tests verify RULES injection for Cursor, Claude Code, and Copilot CLI; OpenCode injection is tested
