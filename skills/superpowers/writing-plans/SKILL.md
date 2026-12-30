---
name: writing-plans
description: Use when an approved MergeProduction goal needs a written multi-step implementation plan before code changes.
---

# Writing Plans

Write a concrete implementation plan only when the work is large, risky, cross-cutting, or the user explicitly requests one. For substantial work, follow the current router's orchestration guidance when authorized and available. A formal plan does not automatically require a separate tracker or delegation for trivial isolated work.

## Before Writing

1. Read repository instructions, the approved goal, relevant current design/rule documents if present, and affected source that exists.
2. Separate approved decisions from proposals and open questions. Read [design.md](../../../docs/WorkingDocs/design.md) for the approved stack, persistence constraints, and remaining product questions rather than copying an earlier proposal.
3. List only verified existing files and necessary new files. Do not invent routes, package scripts, schemas, or test frameworks.

## Plan Shape

Use a short header with goal, scope, constraints, architecture, files, and verification. Then write ordered tasks that each contain:

- exact file targets;
- the intended behavior and ownership boundary;
- focused checks or manual verification on the intended target where applicable;
- documentation updates when a durable decision changes.

Keep tasks small enough to review independently. Include commands only when the scaffold confirms they exist. Follow the current project router's orchestration guidance when delegation is authorized and useful; do not require an agent for a trivial one-read task. Do not include a commit, branch, PR, worktree, migration, or cloud step unless the user has approved it.

## Storage And Handoff

Present the plan in the conversation by default. Save it only when the user asks for a durable plan; use the repository-root `plansandtasks/` area when appropriate or the location the user names. Do not revert to a superseded nested plan location.

Review the plan against the approved goal for missing requirements, ambiguity, stack conflicts, and unowned persistence or time behavior before presenting the completed plan. Ask only if a material unresolved decision makes the requested plan impossible to specify responsibly.
