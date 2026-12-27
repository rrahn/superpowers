# 14: `copilot-greploop`

**What to build:** `skills/core/copilot-greploop/` with a helper script: `start` records the head and requests a verifier run, `wait` accepts only a review newer than the request, on the current head, whose provenance traces to that verifier run, and `findings` pages through unresolved threads. The skill triages each finding (fix, defer, decline with evidence), replies, resolves only what it addressed, and loops.

A login alone is not provenance: every workflow that posts with `GITHUB_TOKEN` appears as `github-actions[bot]`. The helper accepts a review only if it names the verifier's workflow run and that run, read from the Actions API, used the verifier workflow file from the base branch, ran on the current head, and succeeded.

**Blocked by:** 13

**Status:** todo

- [ ] Before each round, merges the latest `<issue>-tests` and `<issue>-code` into the PR branch and pushes (ADR-0006); refuses to start a round when either has commits the PR head lacks
- [ ] Stops at 5/5 with no unresolved actionable findings on the current head, or after 3 rounds, and then asks me
- [ ] Never force-pushes, never merges, never resolves another reviewer's threads
- [ ] Helper tested with recorded API responses: stale review, changed head, score parsing, pagination, and a review from the same login without a matching verifier run (rejected)
- [ ] When the verifier cannot run, falls back to a separate read-only Copilot CLI review and reports it as such, never as a verifier score
