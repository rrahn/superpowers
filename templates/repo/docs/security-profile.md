# Security profile

Copy the fields below into `docs/security-profile.md` and keep that project profile to one page.
The example is reference only, not project data. Group similar surfaces rather than listing every
endpoint. Unknown or not-assessed fields are gaps, not evidence that a risk is absent. Update the
profile when assets, actors, data flows, or trust boundaries materially change.

## Context and assets

- **System and scope:**
- **Purpose and deployment:**
- **Assets/data and impact if exposed, changed, or unavailable:**

## Actors and trust boundaries

- **Actor/source -> destination:** data or action crossing the boundary; impact; known controls
  or unknowns.

## Security target

- **ASVS version and level, or not applicable/unknown:**
- **Rationale and scope:**

## Accepted risks and unknowns

- **Item:** status (accepted / unknown / not assessed); rationale, owner, or next review.

---

## Filled example (fictional; remove when creating a project profile)

### Context and assets

- **System and scope:** Internal knowledge base; web app and managed database.
- **Purpose and deployment:** Employees share team notes; one cloud environment.
- **Assets/data and impact:** Internal notes (confidentiality and integrity); login tokens
  (account access).

### Actors and trust boundaries

- **Employee browser -> web app:** reads and edits notes; internet-to-app; OIDC sign-in;
  authorization details unknown.
- **Web app -> managed database:** notes and session data; app-to-database; network restrictions
  not assessed.
- **Web app -> identity provider:** login request and tokens; external identity boundary.
- **Operator -> cloud control plane:** deployment and backup access; privileged boundary; access
  path not assessed.

### Security target

- **ASVS version and level, or not applicable/unknown:** Level 1 (illustrative, not a default).
- **Rationale and scope:** Internal prototype with low-impact data; re-evaluate before broader
  access or storing sensitive data.

### Accepted risks and unknowns

- **Backup access path:** unknown; confirm before pilot; no risk acceptance implied.
- **Other risks:** none accepted; reassess when deployment or data changes.
