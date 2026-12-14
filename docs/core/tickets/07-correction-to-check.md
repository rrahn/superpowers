# 07: Correction to check

**What to build:** `skills/core/correction-to-check/`: given a review correction, propose the cheapest durable outcome — a guardrail (lint rule, Semgrep rule, architecture test), a rule edit in core, or nothing with a reason — and open it as a small PR to this repository.

**Blocked by:** 02, 04

**Status:** todo

- [ ] Prefers a guardrail when the correction is mechanically checkable (ADR-0002)
- [ ] Rule edits keep the four-part format and the ~100-line budget; proposes removing a rule when adding one would exceed it
- [ ] Says "nothing" when the correction was a one-off taste call
