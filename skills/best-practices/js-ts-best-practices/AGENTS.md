# JavaScript and TypeScript Best Practices

Read `SKILL.md` first. This directory is intentionally small: it provides reusable language-level guidance and delegates specialized guidance to sibling skills.

## Quick Navigation

| Task | Use |
|---|---|
| JavaScript/TypeScript typing, deterministic domain logic, module boundaries | `SKILL.md` |
| Specifically approved backend/Supabase work | `../supabase-best-practices/SKILL.md` |
| MergeProduction routing and project boundaries | `../../mobilegamedev-gram/SKILL.md` |

## Project Assumptions

MergeProduction is a planned mobile-first tiled-merge game. See [design.md](../../../docs/WorkingDocs/design.md) for the approved stack and persistence constraints; a decision is not evidence that gameplay has been implemented. Check the router, manifest, and source before relying on available commands or behavior.

Keep deterministic game/domain rules separate from React Native presentation, Zustand state, and Expo SQLite persistence. Follow the established ownership boundaries without inventing code or save formats.
