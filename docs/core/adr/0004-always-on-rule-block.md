# 0004: The rule block is installed into the always-on instructions, not only as a skill

**Status:** accepted

Copilot loads skills on demand by description; copying `skills/core/` into a scope does not put
anything in every session. Plugin harnesses that register `hooks/session-start`
(Claude Code, Cursor) can inject context through it, but `skillctl` installs skills, not plugins.

So the always-on content lives in one file, `skills/core/RULES.md` (≤ ~100 lines), and has two
delivery paths:

- **Copilot:** `skillctl install --collection core` writes it as a marker-delimited managed block
  into the scope's always-on instructions file: the user-level instructions file for the global
  scope and `AGENTS.md` (or `.github/copilot-instructions.md`) for the repository scope. Text outside
  the markers is never touched. Ticket 01 confirms the exact locations against current Copilot docs
  and records them here.
- **Plugin harnesses that register the hook (Claude Code, Cursor):** `hooks/session-start` injects
  the same file. The documented Codex install only links skills, so Codex is out of scope until it
  gets its own instructions-file integration and acceptance check.

Accepted only when a fresh session in each scope answers from the block.
