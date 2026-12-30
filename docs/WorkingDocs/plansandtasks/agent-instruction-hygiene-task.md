# Agent instruction hygiene

## Goal
Remove the user-installed Impeccable skill package and update project and global user skill guidance per the completed GPT-6 Astra comparison, retaining meaningful product, data, cost, privacy, licensing, and destructive-action safeguards.

## Scope
- Project authority and skill documentation only; preserve pre-existing unrelated worktree changes.
- Global user skills and metadata only where ownership is user-installed and explicitly identified; do not modify provider-managed plugin skills.
- Do not touch gameplay, implementation, version log, Git state, dependencies, or runtime servers.

## Tasks
- [x] Inventory user-installed Impeccable locations and instruction state.
- [ ] Remove Impeccable package, registrations, receipts, and stale disabled reference.
- [ ] Align project canonical authorization, review, TDD, product-question, architecture, debugging, and authoring guidance.
- [ ] Align remaining global user skill guidance with the audit recommendations, retaining scoped consent checkpoints.
- [ ] Review edits, validate links and whitespace, and report only checks actually run.

## Ownership
- Primary: project `AGENTS.md`, project `skills/`, user-global `.agents/skills/`, and removal of user-owned `.copilot/skills/impeccable`.
- Subagent: remaining user-global `.copilot/skills` outside `impeccable`.

## Pre-existing changes
The worktree already contains modified game/design files and three untracked feature-planning files. Preserve them; do not overwrite, revert, stage, or commit them.
