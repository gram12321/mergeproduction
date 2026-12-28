# Interface Design For MergeProduction

Use this reference when an approved architecture review needs alternatives for a real module boundary.

## Process

1. Describe the current caller, owner, inputs, outputs, invariants, and dependencies using `LANGUAGE.md` and current project documentation when present. Distinguish implemented interfaces from proposals.
2. Sketch two small alternatives only when the existing interface cannot meet the approved goal safely.
3. Compare them by player-facing behavior, testability, ownership clarity, and implementation cost.
4. Recommend the smallest interface that hides complexity without creating a speculative layer.

## Project Constraints

- Keep rule contracts independent of presentation and storage details when the actual architecture needs that boundary.
- UI interfaces should express input and render-ready data, not persistence or formula details, where those responsibilities are separated.
- Persistence interfaces should reflect an approved save/restore contract; do not infer that contract from a local-first preference.
- Do not introduce backend/cloud services, accounts, synchronization, or schema changes without explicit approval.
- Do not encode unapproved tile values, merge outcomes, or other board mechanics in an interface.

Follow the current project router's orchestration guidance within the authorized scope and host/tool limits. For suitable parallel design exploration, use `../dispatching-parallel-agents/SKILL.md` after dividing work into non-overlapping research scopes.
