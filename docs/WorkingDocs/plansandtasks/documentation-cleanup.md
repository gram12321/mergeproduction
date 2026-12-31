# Documentation cleanup

- [x] Inventory project authorities, task locations, commits, and current worktree changes.
- [ ] Reconcile source-backed docs with the current checkout; retain current docs and useful templates.
- [ ] Consolidate task records under `docs/WorkingDocs/plansandtasks/`, keeping only recent/useful active records and removing redundant completed records.
- [ ] Reconstruct version history from the repository's version-named commits, beginning with the first commit.
- [ ] Check links, stale references, and `git diff --check`; report pre-existing worktree changes separately.

## Ownership and blockers

- Owner: Copilot
- Scope: documentation only. Existing unrelated game/source edits and in-progress task moves are preserved.
- Blocker: current worktree already contains source changes and task-file moves/deletions; validate against checkout and do not overwrite those changes.
