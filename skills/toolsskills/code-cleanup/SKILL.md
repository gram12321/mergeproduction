---
name: code-cleanup
description: Use when the user requests behavior-preserving cleanup, simplification, or optimization of MergeProduction code.
---

# Code Cleanup

Keep the requested behavior and scope. Read relevant source, callers, and working documents before changing code. Prefer deletion and direct code over speculative abstractions.

Look for duplicated rules, dead code, stale exports, unexplained constants, comments that only restate code, needless wrappers, repeated expensive work, avoidable UI churn, and logic in the wrong owner. Use current approved requirements and source to establish boundaries; do not infer the stack, module layout, persistence policy, or test structure from inherited examples.

Make the smallest useful behavior-preserving edit. Do not add features, compatibility paths, or abstractions as part of cleanup. Update documentation only when a durable decision, behavior, or convention changes, and update its owning document. Choose focused verification based on risk; do not run broad checks without a task-specific reason. Report concrete findings, edits, risks, and checks actually performed.
