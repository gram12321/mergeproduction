# MergeProduction

MergeProduction is an in-progress, mobile-first 2D tile merge game. Tiles may be empty, and each tile can hold at most one item. Two or more identical items can merge into an item of a higher tier. A 20 × 20 board is illustrative only, not a decided size.

This checkout contains documentation and skills setup, not an implemented game. There is no app, game source directory, package manifest, lockfile, or test suite, and no verified install, run, or test commands.

## Proposed direction

The likely stack is pnpm, React, TypeScript, PixiJS, and Zustand; this is proposed, not installed or implemented. Local-device persistence is preferred, with Supabase only if a concrete need arises. Delivery platform and packaging, detailed merge behavior, save implementation, and testing setup remain unresolved.

Any supplied reference screenshot is inspiration only—not licensed art or a completed design.

## Project references

- Start with [AGENTS.md](AGENTS.md) and the existing router path [skills/mobilegamedev-gram/SKILL.md](skills/mobilegamedev-gram/SKILL.md).
- See [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md) for the confirmed repository inventory and future command placeholders.
- Product decisions and open questions belong in [design.md](docs/WorkingDocs/design.md).
- Use [gameflow.md](docs/WorkingDocs/gameflow.md) for source-verified implementation; no game implementation exists yet.
- Follow the [documentation workflow](docs/WorkingDocs/documentation-workflow.md) for document ownership.
- The [setup task list](plansandtasks/mergeproduction-setup/task.md) tracks this documentation and skills setup.
- The [visual-design guide](docs/WorkingDocs/visual-design.md) is a fillable guide for visual direction, assets, and provenance—not an approved art direction.
- The completed [comparative research snapshot](plansandtasks/mergeproduction-setup/research.md) records source evidence, not product decisions or implementation.
- See the [Pixi 2D](skills/best-practices/pixi-2d/SKILL.md), [2D Game Art](skills/best-practices/2d-game-art/SKILL.md), and [Merge Board UX](skills/best-practices/merge-board-ux/SKILL.md) skills. They provide specialist guidance, not approval of a renderer or art direction.
