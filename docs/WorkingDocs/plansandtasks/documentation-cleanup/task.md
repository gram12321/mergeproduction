# Documentation cleanup

- [x] Inventory canonical docs, current source, exact commit history, task locations, and pre-existing worktree changes.
- [x] Reconcile README, agent guidance, project inventory, design, context, gameplay evidence, visual guidance, and documentation workflow with the current source.
- [x] Remove stale/redundant completed and obsolete task records; retain this current cleanup tracker only.
- [x] Rebuild version history from each available versioned commit's changed source and documentation, with exact subjects and Git line statistics.
- [x] Run focused TypeScript and test checks; inspect local documentation links and whitespace. Record the test failures accurately.

## Ownership and evidence

- Owner: Copilot.
- Scope: documentation cleanup only. Pre-existing edits to `game/core/board.ts` and `tests/spawner-cooldown.test.mjs` were inspected and preserved; the current documentation reflects the working source where noted.
- History: all 13 versioned commits from `bda2186` through `cd6bef6` were inspected by changed paths/source diff; summaries are in `docs/WorkingDocs/versionlog.md`. No official version tags were found.
- Delegation: the independent commit-diff audit agent could not start because of the monthly agent quota; the audit was completed directly from Git diffs and source.
- Checks: `pnpm exec tsc --noEmit` passed; `node --test tests\board.test.mjs tests\spawner-cooldown.test.mjs tests\spawnerShade.test.mjs` reported 43 passing and 2 failing stale definition deep-equality expectations. Local Markdown links resolved in 11 checked files; `git diff --check` passed with only Git line-ending conversion warnings.
- Known source gaps documented in `gameflow.md`: upgraded spawner saves fail strict reload validation, admin charge reset uses base-tier capacity, and save-write errors are not displayed in the board UI.
