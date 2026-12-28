---
name: executing-plans
description: Use when the user has approved a written MergeProduction implementation plan and wants it executed in order.
---

# Executing Plans

Execute an approved plan without expanding its scope or taking ownership of Git workflow.

## Workflow

1. Read the plan, relevant current decision/rule documents if present, and affected files that exist.
2. Identify material gaps, outdated stack assumptions, or missing decisions before editing. Ask only when an essential decision remains unresolved; continue independent authorized work.
3. Complete one planned slice at a time, preserving the ownership boundaries established by the current design and source.
4. Use focused verification appropriate to the slice. Confirm each command exists before using it.
5. Report completed work, verification actually run, and any remaining plan items.

## Constraints

- Do not automatically create a branch, worktree, commit, pull request, or merge.
- Follow the current project router's orchestration guidance within the authorized scope and host/tool limits; use `../dispatching-parallel-agents/SKILL.md` for suitable independent work with exclusive ownership.
- If execution requires a decision the plan has not resolved—such as exact board rules, delivery target, persistence semantics, cloud scope, package choice, or a large architecture boundary—seek the necessary approval. Treat proposed technologies as proposals, not approval. Do not ask again for a change already approved in the plan.
- Use `../finishing-a-development-branch/SKILL.md` only when the user explicitly asks to finish a branch or choose an integration action.
