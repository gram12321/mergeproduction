# Project Information

This page records confirmed paths and setup status for the current checkout. See the [documentation workflow](documentation-workflow.md) for document ownership.

## Project direction

MergeProduction is an in-progress, mobile-first 2D tile merge game. Tiles may be empty, and each tile can hold at most one item. Two or more identical items can merge into an item of a higher tier. A 20 × 20 board is an illustrative size only.

The likely stack—pnpm, React, TypeScript, PixiJS, and Zustand—is proposed, not installed or implemented. Local-device persistence is preferred; Supabase should be considered only if a concrete need arises. Delivery platform and packaging, detailed merge behavior, save implementation, and testing setup are unresolved. Any supplied reference screenshot is inspiration, not licensed art or a completed design.

## Current checkout

This is a documentation and skills setup, not an implemented game. There is currently no app, game source directory, package manifest, lockfile, test suite, or project scripts. No install, run, test, build, or packaging commands have been verified or established.

| Existing path | Purpose |
|---|---|
| [`readme.md`](../../readme.md) | Concise project overview and entry point. |
| [`AGENTS.md`](../../AGENTS.md) | Repository agent-instruction entry point. |
| [`skills/mobilegamedev-gram/SKILL.md`](../../skills/mobilegamedev-gram/SKILL.md) | Existing router path for project guidance. |
| [`docs/WorkingDocs/design.md`](design.md) | Product decisions and open questions. |
| [`docs/WorkingDocs/gameflow.md`](gameflow.md) | Source-verified implementation status; no MergeProduction gameplay is implemented yet. |
| [`docs/WorkingDocs/visual-design.md`](visual-design.md) | Fillable visual/art asset and provenance guide; not an approved art direction. |
| [`docs/WorkingDocs/documentation-workflow.md`](documentation-workflow.md) | Documentation ownership and update process. |
| [`plansandtasks/mergeproduction-setup/task.md`](../../plansandtasks/mergeproduction-setup/task.md) | Current setup task list. |
| [`plansandtasks/mergeproduction-setup/research.md`](../../plansandtasks/mergeproduction-setup/research.md) | Completed comparative research snapshot; source evidence, not product authority or implementation evidence. |
| [`skills/best-practices/pixi-2d/SKILL.md`](../../skills/best-practices/pixi-2d/SKILL.md) | Mobile-first 2D renderer and input guidance; PixiJS remains only proposed. |
| [`skills/best-practices/2d-game-art/SKILL.md`](../../skills/best-practices/2d-game-art/SKILL.md) | 2D game-art and asset-provenance guidance; not an approved art direction. |
| [`skills/best-practices/merge-board-ux/SKILL.md`](../../skills/best-practices/merge-board-ux/SKILL.md) | Merge-board UX guidance; not a product decision or implementation claim. |
| `skills/` | Existing skill library. |

## Setup and test commands

No project commands are currently available. Add commands here only after a manifest, application, and relevant tooling exist and each command has been checked.

| Task | Current status | Add when available |
|---|---|---|
| Install dependencies | Not available; there is no package manifest or lockfile. | The verified package-manager command. |
| Run or preview the game | Not available; there is no app or run script. | The verified development command and target. |
| Test | Not available; there is no test suite or test setup. | The verified test command and its scope. |
| Build or package | Unresolved; delivery platform and packaging are undecided. | The verified platform-specific command. |
