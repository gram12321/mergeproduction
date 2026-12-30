---
name: systematic-debugging
description: Use as the default MergeProduction debugging workflow for bugs, test failures, regressions, build failures, and unexpected tile-merge game behavior.
---

# Systematic Debugging

Find evidence for the root cause before changing behavior. A narrow fix is only safe when the failing path and responsible owner are understood.

## Workflow

1. **Reproduce:** capture the player action or system event, current state, time/background conditions, expected result, actual result, and error output.
2. **Inspect ownership:** trace the path through input/UI, command handling, game logic, runtime state, and persistence only where those layers exist and are relevant. Review recent local changes and examples that exist in the repository.
3. **Form one falsifiable hypothesis:** state what evidence would confirm or reject it. Change or instrument one variable at a time.
4. **Test the cause:** use the smallest focused test, fixture, intended-target interaction path, or log needed to distinguish the hypothesis.
5. **Fix and protect:** create a regression test when a real seam exists and a test is appropriate, make the smallest root-cause fix, rerun the original reproduction, and remove temporary instrumentation.

## MergeProduction Checks

- For board or rule bugs, compare the input and result with the approved rule contract; inspect validation, ordering, and defined edge cases without inferring tile mechanics.
- For repeated-input or UI bugs, trace the affected input to the visible result using the architecture and target that actually exist.
- For storage bugs, first establish the current persistence contract and implementation. Do not infer save, restore, or synchronization policy from a local-storage preference.
- For target-specific bugs, verify on the intended target when available. Do not treat browser and native checks as interchangeable.

## Escalation

Use `../diagnose/SKILL.md` when the defect is intermittent, performance-heavy, or cannot be isolated with a normal focused loop. Use the request and current project decisions as authorization for changes already in scope. Seek authorization only for an essential architectural change, dependency, cloud change, or broad refactor that exceeds that scope; continue diagnosis, local fixes, and independent verification meanwhile. Follow the project's explicit cloud constraints.

## Constraints

- Do not bundle speculative fixes or unrelated cleanup.
- Do not claim a bug is fixed until the original reproduction and focused verification provide evidence.
- Do not introduce a backend, schema, migration, or permanent instrumentation without approval.
