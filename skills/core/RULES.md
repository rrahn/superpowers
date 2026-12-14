# Core rules

These rules apply across tasks. Use a skill when its description matches the task; no skill is
required for every response.

## Working agreement

- For non-trivial implementation, first propose a brief contract: observable behavior, public
  interfaces, test behaviors, and any architectural decision with its simpler alternative. Wait for
  approval before coding.
- An isolated typo or one-line fix is trivial; say the contract is waived and proceed.
- Keep each PR to about 400 changed lines or fewer. Separate refactors from behavior changes.
- Ask one question at a time and include a recommended default.
- End implementation with a change report of at most 15 lines: intent, interface changes, new
  dependencies, contract deviations, security-relevant changes, and where to review first.

## Investigate before fixing

- **Principle:** Find the root cause, propose options, iterate with the user, then ask whether to
  apply the fix or open an issue.
- **Applies when:** The user asks to investigate a failure, bug, or unexpected behavior without
  asking for a fix.
- **Doesn't apply when:** The user directly asks for a fix, or the failure comes from the current
  unfinished change.
- **If unsure:** Show the evidence and root cause, then stop before editing.
