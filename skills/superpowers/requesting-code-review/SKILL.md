---
name: requesting-code-review
description: Use when the user explicitly requests a review of a MergeProduction change, feature slice, branch, pull request, or implementation plan.
---

# Requesting Code Review

Review the actual diff and requirements. This is an explicit quality workflow, not a mandatory subagent or merge gate.

## Workflow

1. Establish the review target: working tree, commit range, branch, pull request, or plan.
2. Read the relevant requirements and the actual changed files before reaching conclusions.
3. Check behavior against approved requirements, rule/state/storage ownership, target-specific interaction, tests, and documentation claims.
4. Categorize findings as **Critical**, **Important**, or **Minor**. Every finding needs a file reference, evidence, impact, and a practical correction.
5. State any verification gaps separately from defects.

## Project Checks

- Review tile-merge behavior only against an approved rule contract; do not infer mechanics from the project name or a hypothetical example.
- Check state and persistence boundaries against current source and approved decisions; local persistence preference does not settle save semantics.
- Treat candidate technologies as proposals unless approved. Native versus browser delivery and Supabase remain undecided unless current authority resolves them.
- Match target-specific UI claims to the target actually implemented and checked.
- Separate approved decisions, proposals, plans, and evidence in current source and checks. Do not treat unrelated project material as implementation evidence.

## Constraints

- Do not modify code, create a commit, push, or open a pull request unless the user separately asks.
- For a non-trivial review, follow the current project router's orchestration guidance when authorized and available; keep reviewer scopes bounded and non-overlapping. Do not require an agent for a trivial one-read review.

Use `code-reviewer.md` as the review-output template.
