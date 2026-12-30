# Focused Architecture Changes

Use this reference only during an explicitly requested architecture review.

## Safe Candidates

| Candidate | Useful outcome | Guardrail |
|---|---|---|
| UI-owned calculation | Move an approved rule into a testable domain owner | Keep presentation focused on input and rendering where that boundary exists. |
| Duplicated formula | Create one named game-rule function or balance value | Do not create a generic framework around one use. |
| Derived state stored twice | Derive it through the current state/view-model mechanism | Preserve a clear source of truth without assuming a state library. |
| Storage calls mixed into UI or rule logic | Move them behind a narrow storage boundary when the approved design calls for one | Define save and restore behavior before changing its owner. |
| Large mixed-responsibility module | Split by real UI, rule, state, or persistence ownership | Do not split merely by line count. |

## External Boundaries

- Treat storage and platform APIs as boundaries only when they exist in the current implementation or approved design; isolate them when substitution or focused testing has a concrete benefit.
- Hosted services and synchronization are undecided. Do not design provider adapters, schemas, or sync layers without an approved need.

## Review Question

For each proposed change, explain the current friction, smallest affected files, intended ownership, player or maintenance benefit, risk, and focused verification. Complete refactoring already within the request; otherwise finish independent authorized work and present the broader proposal separately.
