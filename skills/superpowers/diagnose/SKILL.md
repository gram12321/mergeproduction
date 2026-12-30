---
name: diagnose
description: Use for an intermittent, performance-heavy, or otherwise difficult MergeProduction defect after baseline debugging has not isolated the cause.
---

# Diagnose

Use a repeatable feedback loop to isolate hard defects. Start with `../systematic-debugging/SKILL.md`; use this skill only when a deeper loop is needed.

## Build The Feedback Loop

Prefer the narrowest reliable signal:

1. A focused test for an approved board rule, state transition, derived result, or storage boundary, if the repository provides a suitable test seam.
2. A controlled fixture or replay of the affected input and game state.
3. Runtime logs and a focused interaction path in the environment that reproduces the symptom.
4. A reproduction on the intended target when the behavior is target-specific and that target is available.
5. A small benchmark/profiler measurement for repeated input, rendering, state updates, storage, or computation.
6. `git bisect` only when a known commit range and automated feedback loop exist.

Verify the target that actually matters. A browser check does not establish native behavior, and a native check does not establish browser behavior.

## Investigation

1. Reproduce the reported symptom and capture exact inputs, state, time conditions, and result.
2. List falsifiable hypotheses and test one discriminator at a time.
3. Add temporary, narrowly scoped instrumentation only when it separates hypotheses; remove it after the diagnosis.
4. Convert the minimized real failure into a failing regression test when a valid test seam exists.
5. Fix the root cause, rerun the original loop, and report actual evidence and any remaining gap.

## MergeProduction Focus

Check the current source and approved contract for stale or derived state, input ordering, rule validation, result calculation, state updates, and persistence boundaries if persistence exists. Do not infer tile rules, a state library, or save behavior from examples. Keep UI/input, game rules, runtime state, and persistence responsibilities separate only where the actual architecture establishes those boundaries.

## Stop Conditions

If the issue cannot be reproduced with available signals, finish source inspection, focused static analysis, and any independent checks that remain useful; record what evidence is missing. Do not guess a fix from an unverified theory. Ask for a reproduction artifact or environment only when its absence blocks a specific next diagnostic; request temporary-instrumentation authorization only if it is outside existing permission.
