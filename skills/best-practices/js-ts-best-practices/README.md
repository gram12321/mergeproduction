# JavaScript and TypeScript Best Practices

## Structure

```text
best-practices/js-ts-best-practices/
  SKILL.md             # Agent-facing instructions
  README.md            # This package guide
  AGENTS.md            # Lightweight navigation for agents
  agents/openai.yaml   # Display metadata
```

## Role in MergeProduction

Use this skill after the [project router](../../mobilegamedev-gram/SKILL.md) establishes scope and repository evidence confirms the applicable technology. See [design.md](../../../docs/WorkingDocs/design.md) for the approved mobile stack and persistence constraints; approved dependencies are not evidence of implemented gameplay.

The [Supabase skill](../supabase-best-practices/SKILL.md) is relevant only to a specifically approved backend/Supabase task. Its presence does not imply that a Supabase service exists.

## Maintenance Notes

- Keep `SKILL.md` concise and behavior-focused.
- Add heavier examples or deterministic helpers as separate files only when they become reusable.
- Keep examples aligned with approved decisions and verified repository evidence; do not present candidate tools as installed or selected.
- Follow approved code ownership and persistence constraints; do not invent project code, package scripts, save formats, or packaging.
- Do not duplicate Supabase rules here; keep the skill dormant unless explicit approval makes it relevant.
