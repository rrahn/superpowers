# 0005: `setup-project` delegates to one guardrails skill per language

**Status:** accepted

Setting up a repository has a language-neutral part (templates, security profile, the security-scan
workflows, the always-on block) and a language-specific part (project scaffold, checks and their
commands). Putting both in one skill makes it grow with every language and load C++ detail into a
Python setup.

`setup-project` owns the neutral part and asks which language(s) the repository uses, then invokes
`guardrails-<language>` for each. Each language skill follows the setup sequence: inspect and ask
about the existing project and desired CI workflows; scaffold only what is missing; configure and
prove its applicable checks; define one local `just check` command; create the selected CI workflow
files, one per check not already covered (ADR-0003). The skills cover the same outcomes—format,
lint and naming, type checks, public-interface boundary, tests, profile-driven extras—but order the
work to fit the language. A new language is a new skill with that sequence; nothing else changes.
