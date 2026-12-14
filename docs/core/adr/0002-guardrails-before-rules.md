# 0002: Guardrails before rules, rules state their limits

**Status:** accepted

A prose rule makes good behaviour likely; a guardrail makes it certain. Anything checkable
mechanically (naming conventions, import boundaries, tests importing private names, secrets, known
insecure patterns) becomes a guardrail. Rules cover judgement only, and stay under ~100 always-loaded
lines; depth lives in skills loaded on demand.

Agents over-apply guidance (OWASP, design patterns) because guidance rarely says where it stops.
Every rule therefore states: principle, applies when, doesn't apply when, if unsure (default: the
simpler option, and ask me). Security rules defer to the repository's security profile.
