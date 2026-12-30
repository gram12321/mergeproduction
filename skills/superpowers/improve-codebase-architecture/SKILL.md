---
name: improve-codebase-architecture
description: Use for an explicitly requested architecture review or focused cleanup of MergeProduction code when ownership, dependencies, or module boundaries are in question.
---

# Improve Codebase Architecture

Use this skill only for an explicit architecture/refactor review. It is not a mandatory completion gate and must not broaden a routine task.

## Review Focus

- Keep rendering and input handling separate from game-rule behavior where the current architecture supports that boundary.
- Keep rule outcomes testable against their approved contract; do not invent board mechanics or require a particular language or framework.
- Give runtime state and derived values clear ownership without assuming a state library.
- Keep persistence behind a clear boundary only when the product has an approved persistence design; local preference alone does not define save semantics.
- Keep game configuration and domain values out of presentation code when the source establishes that ownership.
- Prefer clear ownership over needless layers, pass-through wrappers, barrels, or abstractions.

## Workflow

1. Read relevant existing modules, repository instructions, and current domain documentation when present.
2. Identify concrete friction with file references: unclear ownership, duplicate rules, UI-owned logic, persistence leakage, stale abstractions, or input/rendering performance risk.
3. Present only focused candidates with the problem, smallest change, benefits, and risk.
4. Complete a broad refactor when the request already authorizes it. Otherwise finish the review and any authorized focused changes, then report a bounded proposal for any broader scope without blocking independent work.
5. Verify the affected behavior and preserve only technology and delivery decisions that are actually approved.

## Constraints

- Follow verified project layout and documented ownership; do not invent unapproved layers or conventions.
- Do not introduce a backend, schema changes, or shared abstractions without explicit approval.
- Follow the current project router's orchestration guidance within the authorized scope and host/tool limits; use `dispatching-parallel-agents` for suitable independent work with exclusive ownership.
