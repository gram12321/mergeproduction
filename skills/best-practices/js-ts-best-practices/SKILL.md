---
name: js-ts-best-practices
description: Use for MergeProduction JavaScript/TypeScript work on deterministic rules for its planned mobile-first tiled-merge implementation, rendering boundaries, optional Zustand state, persistence adapters, and focused verification. TypeScript, React, PixiJS, Zustand, and pnpm are candidates, not assumed installed dependencies; confirm approved decisions and repository evidence.
---

# JavaScript and TypeScript Best Practices

Use this skill for JavaScript or TypeScript implementation after the [project router](../../mobilegamedev-gram/SKILL.md) establishes scope. This is reusable guidance, not evidence that a dependency, directory, persistence format, or command is present.

## Use When

- Writing or refactoring game/domain rules, types, constants, runtime state, rendering, persistence adapters, or tests in JavaScript or TypeScript.
- Reviewing boundaries between deterministic domain logic, a renderer, runtime state, and persistence.
- Moving code between those boundaries or tightening types while preserving ownership.

## Rules

- Keep game/domain rules deterministic for explicit inputs. Inject time, randomness, and external inputs; do not couple rules to rendering, state libraries, persistence, or display formatting.
- Keep rendering and input handling focused on presentation and translating interactions into domain commands. If React or PixiJS is adopted, components, scenes, and ticker callbacks do not own game rules or persistence orchestration.
- If Zustand is adopted, use it for explicit runtime state; keep deterministic rules outside the store and persistence behind a separate adapter.
- Keep persistence behind a narrow adapter. Validate data at that boundary against the approved contract; do not couple domain logic to a storage API, serialization format, platform, or network.
- Prefer precise domain types, narrow unions, exhaustive handling, and type guards; avoid `any` and unchecked casts. Follow the repository's existing language and type conventions.
- Keep deterministic game catalogues and balance values with their domain owner, and technical implementation details with their adapter. Follow existing boundaries; do not invent directories, filename schemes, or barrels.
- Treat save technology, format, versioning, migration policy, packaging, and distribution as undecided unless an approved project decision or current implementation establishes them. Surface unresolved choices instead of deciding them through this skill.
- Avoid unnecessary exports, abstractions, aliases, and compatibility layers. Change shared contracts and their consumers together when a task requires it.
- Backend/Supabase work is future work requiring explicit approval. Use `../supabase-best-practices/SKILL.md` only for a relevant, specifically approved task; this reference does not imply an existing Supabase service.

## Workflow

1. Establish task scope from the project router and current approved decisions. Inspect repository evidence to confirm which candidate technologies, dependencies, and commands actually exist.
2. Identify the smallest affected ownership areas: domain rules, rendering/input, runtime state, persistence, types, or tests.
3. Read the affected source and direct contracts; do not assume project directories or module paths.
4. Make the smallest change that preserves deterministic domain logic and the renderer/state/persistence boundaries.
5. Add or update focused tests when behavior changes, then run the smallest relevant existing check. Do not install dependencies or toolchains merely to assume a check is available.

## Verification

Do not assume a package manager, script, test runner, dependency, or application scaffold exists. Inspect the repository before choosing a focused check; use `git diff --check` at handoff when applicable.
