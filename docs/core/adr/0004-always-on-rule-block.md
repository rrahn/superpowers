# 0004: The rule block is installed into the always-on instructions, not only as a skill

**Status:** accepted

Copilot loads skills on demand by description; copying `skills/core/` into a scope does not put
anything in every session. Harness integrations can deliver the rule block through native
instructions, session hooks, a plugin message transform, or a root instruction import; `skillctl`
installs skills, not plugins.

So the always-on content lives in one file, `skills/core/RULES.md` (≤ ~100 lines), and has two
delivery mechanisms:

- **Copilot:** global instructions live in `~/.copilot/copilot-instructions.md`; repository
  instructions may use `AGENTS.md` or `.github/copilot-instructions.md`. `skillctl install
  --collection core` writes a marker-delimited managed block into the selected file. Text outside
  the markers is never touched. See [VS Code custom instructions
  reference](https://code.visualstudio.com/docs/agents/reference/custom-instructions-reference).
- **Claude Code, Cursor, and Copilot CLI:** `hooks/session-start` injects the same file using each
  harness's expected session-start payload.
- **OpenCode:** the plugin injects the file into the first user message. **Gemini CLI:** `GEMINI.md`
  imports the file.
- **Codex:** out of scope until collection install supports its instructions file and has an
  acceptance check.

Accepted only when a fresh session in each scope answers from the block.
