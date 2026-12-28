# JavaScript and TypeScript Best Practices

Read `SKILL.md` first. This directory is intentionally small: it provides reusable language-level guidance and delegates specialized guidance to sibling skills.

## Quick Navigation

| Task | Use |
|---|---|
| JavaScript/TypeScript typing, deterministic domain logic, module boundaries | `SKILL.md` |
| Specifically approved backend/Supabase work | `../supabase-best-practices/SKILL.md` |
| MergeProduction routing and project boundaries | `../../mobilegamedev-gram/SKILL.md` |

## Project Assumptions

MergeProduction is a real project with a planned mobile-first tiled-merge implementation; this skill does not decide its target packaging or implementation details. TypeScript, React, PixiJS, Zustand, and pnpm are candidate technologies, not assumed installed dependencies or approved choices. Check the router, approved decisions, manifests, and source before relying on them.

Keep deterministic game/domain rules separate from rendering and persistence. Use Zustand only if adopted, and keep persistence behind a separate adapter. Do not assume project code directories, barrel files, package scripts, save technology or versioning, or target packaging.
