---
name: working-agreement
description: Use before a non-trivial implementation or when asked to investigate a failure, before choosing or applying a fix.
---

# Working agreement

Use this workflow for substantial code changes and investigations. Trivial changes are exempt.

## Implementing a change

1. Inspect the request and repository. A typo or isolated one-line fix is trivial; state that no
   contract is needed and proceed.
2. For a non-trivial change, propose a concise contract before editing:
   - observable behavior and public interfaces that change;
   - test behaviors that will prove the contract;
   - an architectural decision, its simpler alternative, and an ADR if needed.
3. Stop for approval. If the user changes the contract, revise it and ask again.
4. Implement only the approved contract. Keep a PR to about 400 changed lines or fewer; separate
   refactors from behavior changes. If the work needs multiple PRs, propose the slices and ask
   which one to do first.
5. End with a change report of at most 15 lines: intent, interface changes, new dependencies,
   deviations from the contract, security-relevant changes, and where to review first.

## Investigating a failure

If the user asks to investigate a failure, bug, or unexpected behavior without asking for a fix:

1. Reproduce or inspect the failure and identify its root cause. Show the evidence, not a long
   reasoning transcript.
2. Propose viable solutions and discuss trade-offs with the user. Iterate on the options as needed.
3. Ask: **"Should I apply the fix now, or open an issue?"** Stop without changing code until the
   user chooses.

If the user directly asks for a fix, implement it. If the failure comes from the current unfinished
change, fix it within that task. When uncertain, report the root cause and stop before editing.
