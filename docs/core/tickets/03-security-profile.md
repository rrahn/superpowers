# 03: Security profile and consult

**What to build:** `templates/repo/docs/security-profile.md` (assets, actors, trust boundaries, target ASVS level, accepted risks). Import my global `owasp-security-consult` into `skills/core/` with `skillctl upstream import`, and make it read the profile first and treat cheat sheets as reference.

**Blocked by:** 01

**Status:** todo

- [ ] Profile template fits on one page, with a filled-in example
- [ ] Consult only maps surfaces that cross a trust boundary in the profile
- [ ] Changes outside the profile are flagged to me, not fixed silently
- [ ] Without a profile, the skill proposes one instead of assuming ASVS L3
