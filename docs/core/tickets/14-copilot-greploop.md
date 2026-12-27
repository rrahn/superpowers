# 14: `copilot-greploop`

**What to build:** `skills/core/copilot-greploop/` with a helper script: `start` records the head and requests a verifier run, `wait` accepts only a review newer than the request, on the current head, by the trusted login, and `findings` pages through unresolved threads. The skill triages each finding (fix, defer, decline with evidence), replies, resolves only what it addressed, and loops.

**Blocked by:** 13

**Status:** todo

- [ ] Stops at 5/5 with no unresolved actionable findings on the current head, or after 3 rounds, and then asks me
- [ ] Never force-pushes, never merges, never resolves another reviewer's threads
- [ ] Helper tested with recorded API responses: stale review, changed head, score parsing, pagination
- [ ] When the verifier cannot run, falls back to a separate read-only Copilot CLI review and reports it as such, never as a verifier score
