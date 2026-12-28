---
name: verification-before-completion
description: Use before reporting a MergeProduction code, game-rule, UI, documentation, or branch task as complete when fresh evidence is needed.
---

# Verification Before Completion

Make completion claims proportionate to fresh evidence. Choose the smallest check that proves the change; never claim checks that were not run.

## Choose Evidence By Change

| Change | Minimum useful evidence |
|---|---|
| Documentation only | Read changed links and terminology; run `git diff --check`. |
| Game rules or derived results | Focused tests for the approved behavior and boundary cases, when a relevant test setup exists. |
| Runtime state or persistence | Focused state/storage check or a documented manual path that matches the actual implementation and approved behavior. |
| UI or input | Check the changed interaction on the intended target when available; do not use one platform's result to claim another platform's behavior. |
| App configuration or release work | The exact relevant command after confirming it exists. |
| Branch or pull-request work | Review the actual diff and user-requested verification. |

## Workflow

1. State what changed and what it could break.
2. Run the focused check that exists in the repository or explain why it cannot run yet.
3. Read the full result and report pass, fail, or gap accurately.
4. Match each verification claim to the target, behavior, and implementation actually checked.

## Constraints

- Do not assume a package manager, test runner, typecheck script, build command, or app scaffold exists; inspect the repository first.
- Do not run broad checks, start a server, create a build, commit, push, or open a pull request unless the task or user authorizes it.
- Do not call a task complete when required verification is unavailable; state the remaining gap instead.
