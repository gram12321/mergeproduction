# Documentation Workflow

Use this index to keep MergeProduction facts in one authoritative place. Link to the owner instead of repeating its details.

## Document ownership

| Document | Owns |
|---|---|
| [Root README](../../readme.md) | Project entry point and brief orientation. Include setup only after confirming the supported tools and commands. |
| [AGENTS.md](../../AGENTS.md) | Repository agent rules, work boundaries, and routing; it is not implementation evidence. |
| [CLAUDE.md](../../CLAUDE.md) | Entry point that directs Claude to `AGENTS.md`. |
| [design.md](design.md) | Approved project facts, explicitly labeled proposals, and open questions. |
| [CONTEXT.md](CONTEXT.md) | Shared terminology and definitions, not product decisions or implementation detail. |
| [gameflow.md](gameflow.md) | Source-confirmed implemented behavior and its limitations. |
| [PROJECT_INFO.md](PROJECT_INFO.md) | Current repository inventory and verified commands; do not duplicate design or implementation claims. |
| [visual-design.md](visual-design.md) | Fillable, non-authoritative visual/art asset and provenance guide. Approved visual decisions remain in `design.md`. |
| [reboot-design-brief.md](reboot-design-brief.md) | Fillable, non-authoritative MergeProduction design-brief template for proposals and open questions. Accepted decisions belong in `design.md`; the historical filename does not imply a reboot. |
| [versionlog.md](versionlog.md) | History of meaningful changes included in human-authorized commits or merges. |
| [WorkingDocs plansandtasks/](plansandtasks/) | Current task trackers and task-specific evidence; not authority for product decisions or implementation beyond their cited evidence. |
| [cleanup-review-prompt.md](cleanup-review-prompt.md) | Reusable prompt for scoped cleanup; this workflow and the task's ownership boundaries still apply. |

The [project router](../../skills/mobilegamedev-gram/SKILL.md) is the current MergeProduction task-routing and engineering workflow. It routes to the source-of-truth owners above; use it for workflow, not as a second product or implementation record. Use the [documentation-maintenance skill](../../skills/toolsskills/documentation-maintenance/SKILL.md) for documentation changes.

## Current status

Current implementation evidence and verification limitations belong in [gameflow.md](gameflow.md); current paths and verified commands belong in [PROJECT_INFO.md](PROJECT_INFO.md). Recheck those owners against the checkout whenever source or tooling changes. Do not duplicate dated implementation snapshots here or infer release targets, commands, test results, or releases.

## Update process

1. Define the scope and classify each claim as an approved fact, proposal, open question, source-confirmed implementation, or historical record.
2. Read the owner and the smallest relevant source. Verify implementation claims against current source; do not infer behavior from a plan, research note, README, or filename.
3. Update only the owning page. Add a short link elsewhere when needed rather than copying the full claim.
4. Keep current inventory separate from one-time checks. If a verification result needs a durable home, date it and store it with the relevant task record.
5. Keep active task trackers and task-specific verification evidence in [plansandtasks/](plansandtasks/). Remove completed, superseded, or redundant records when their durable facts are already in the owning docs or version history.
6. Remove stale material when it has no ongoing purpose, while retaining useful generic instructions, templates, and placeholders.
7. Check changed links, terminology, and stale references. Mark links to not-yet-created destinations as pending, and run `git diff --check` when available.

For work spanning multiple sessions or agents, inspect the complete authorized diff, including untracked deliverables, before summarizing. Report only checks actually performed; a research note or agent summary is not implementation evidence.
