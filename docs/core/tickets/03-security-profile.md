# 03: Security profile and consult

**What to build:** `templates/repo/docs/security-profile.md` (assets, actors, trust boundaries, target ASVS level, accepted risks). Import my global `owasp-security-consult` into `skills/core/` with `skillctl upstream import`, and make it read the profile first and treat cheat sheets as reference.

**Blocked by:** 01

**Status:** done

- [x] The copyable profile is one page and includes a clearly fictional filled example
- [x] Unknown and not-assessed fields are gaps, not evidence of safety
- [x] Consult maps only documented boundary-crossing surfaces and avoids generic checklists
- [x] Concerns outside the profile are flagged for approval, not silently fixed or mapped
- [x] Without a profile, the skill proposes one and asks for confirmation; no ASVS level is assumed

The approved completeness policy allows partial profiles when unknowns are explicit and high-stake
gaps are surfaced for human review.
