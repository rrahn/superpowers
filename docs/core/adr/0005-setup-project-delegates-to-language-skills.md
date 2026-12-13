# 0005: `setup-project` delegates to one guardrails skill per language

**Status:** accepted

Setting up a repository has a language-neutral part (templates, security profile, the CI caller,
the always-on block) and a language-specific part (which tool covers which guardrail). Putting both
in one skill makes it grow with every language and load C++ detail into a Python setup.

`setup-project` owns the neutral part and asks which language(s) the repository uses, then invokes
`guardrails-<language>` for each. Every guardrails skill covers the same categories, in this order:
format, lint and naming, type checks, public-interface boundary, tests, single check command
(`just check`), profile-driven extras. The shared CI workflow only calls `just check`, so it stays
language-neutral. A new language is a new skill with those sections; nothing else changes.
