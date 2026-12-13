# 0001: The working agreement replaces superpowers' bootstrap

**Status:** accepted

`using-superpowers` makes the agent invoke a skill before any response and drives every task through
brainstorm → plan → subagent-driven TDD with agent self-review. Self-verification loops don't raise
design quality; my review does, if it's cheap enough to do.

The session bootstrap loads `core/working-agreement` instead: contract first, stop for my approval,
implement in small PRs, end with a change report. Superpowers skills stay in the catalog and can be
installed and invoked individually; nothing loads them by default.
