# 0004: The rule block is installed into the always-on instructions, not only as a skill

**Status:** accepted

Copilot loads skills on demand by description; copying `skills/core/` into a scope does not put
anything in every session. Plugin harnesses (Claude Code, Cursor, Codex) can inject context through
`hooks/session-start`, but `skillctl` installs skills, not plugins.

So the always-on content lives in one file, `skills/core/RULES.md` (≤ ~100 lines), and has two
delivery paths:

- **Copilot:** `skillctl install --collection core` writes it as a marker-delimited managed block
  into the scope's always-on instructions file: the user-level instructions file for the global
  scope and `AGENTS.md` (or `.github/copilot-instructions.md`) for the repository scope. Text outside
  the markers is never touched. Ticket 01 confirms the exact locations against current Copilot docs
  and records them here.
- **Plugin harnesses:** `hooks/session-start` injects the same file.

Accepted only when a fresh session in each scope answers from the block.
