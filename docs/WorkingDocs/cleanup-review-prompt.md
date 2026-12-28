# Cleanup Review Prompt

Review and clean up `<scope>` in this repository. Read [AGENTS.md](../../AGENTS.md) for repository rules and the [documentation workflow](documentation-workflow.md) for ownership. Follow the [documentation-maintenance skill](../../skills/toolsskills/documentation-maintenance/SKILL.md) for documentation work. Respect the requested file boundaries; do not treat inherited predecessor content as current MergeProduction authority.

For documentation, keep approved facts, proposals, open questions, source-confirmed implementation, and history distinct. Verify implementation claims against current source. Preserve useful generic instructions, templates, and placeholders; remove predecessor-specific claims only within the authorized scope. Check links against actual files or label future destinations as pending.

For code, preserve behavior unless a behavior change was requested and verify the result against the current source. Do not add unapproved product behavior.

Do not invent stack approvals, a target platform, domain rules, persistence or migration policy, commands, test outcomes, releases, or implementation claims. Run focused checks appropriate to the scope; for documentation-only changes, check links and stale references and run `git diff --check` when available rather than broad tests. Report changed and removed files, concrete findings, deferred risks, and checks actually performed.
