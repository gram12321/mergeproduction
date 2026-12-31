# Project Information

This page records confirmed paths and setup status for the current checkout. See the [documentation workflow](documentation-workflow.md) for document ownership.

## Project direction

MergeProduction is an in-progress, mobile-first 2D tile merge game. Tiles may be empty, and each tile can hold at most one item. Two or more identical items can merge into an item of a higher tier. A 20 × 20 board is an illustrative size only.

The approved mobile stack, prototype decisions, and local-persistence constraints are documented in [design.md](design.md). Release packaging and a save implementation remain unresolved. Any supplied reference screenshot is inspiration, not licensed art or a completed design.

## Current checkout

The pnpm dependency manifest and lockfile are present, dependencies have been installed, and an Expo Router prototype, Expo SQLite local-save adapter, and focused domain tests are in place. An Android development bundle has been served successfully; native-device persistence and interaction have not been verified. See [gameflow.md](gameflow.md) for implementation and verification details.

| Existing path | Purpose |
|---|---|
| [`package.json`](../../package.json) | Private dependency manifest, pnpm/Node requirements, and Expo start script. |
| [`app.json`](../../app.json) | Expo project, Router plugin, and system appearance configuration. |
| [`tsconfig.json`](../../tsconfig.json) | Expo-based strict TypeScript configuration. |
| [`app/_layout.tsx`](../../app/_layout.tsx) | Root Expo Router layout with safe-area and Paper providers. |
| [`app/index.tsx`](../../app/index.tsx) | Expo Router entry point for the prototype board. |
| [`game/core/`](../../game/core/) | Deterministic board operations, types, and constants. |
| [`ui/`](../../ui/) | Prototype board presentation and session runtime state. |
| [`tests/board.test.mjs`](../../tests/board.test.mjs) | Focused domain tests. |
| [`plansandtasks/first-prototype/task.md`](../../plansandtasks/first-prototype/task.md) | Prototype implementation and verification record. |
| [`plansandtasks/welcome-page/task.md`](../../plansandtasks/welcome-page/task.md) | Welcome-screen implementation and verification record. |
| [`pnpm-lock.yaml`](../../pnpm-lock.yaml) | Resolved dependency and package-manager lockfile. |
| [`pnpm-workspace.yaml`](../../pnpm-workspace.yaml) | Project-local pnpm store and cache configuration. |
| [`plansandtasks/pnpm-mobile-stack/task.md`](../../plansandtasks/pnpm-mobile-stack/task.md) | Dependency-installation tracker and verification record. |
| [`readme.md`](../../readme.md) | Concise project overview and entry point. |
| [`AGENTS.md`](../../AGENTS.md) | Repository agent-instruction entry point. |
| [`skills/mobilegamedev-gram/SKILL.md`](../../skills/mobilegamedev-gram/SKILL.md) | Existing router path for project guidance. |
| [`docs/WorkingDocs/design.md`](design.md) | Product decisions and open questions. |
| [`docs/WorkingDocs/gameflow.md`](gameflow.md) | Source-verified implementation status and verification limitations. |
| [`docs/WorkingDocs/visual-design.md`](visual-design.md) | Supplemental visual/art asset and provenance guidance. |
| [`docs/WorkingDocs/documentation-workflow.md`](documentation-workflow.md) | Documentation ownership and update process. |
| [`plansandtasks/mergeproduction-setup/task.md`](../../plansandtasks/mergeproduction-setup/task.md) | Historical documentation and skills setup task list. |
| [`plansandtasks/mergeproduction-setup/research.md`](../../plansandtasks/mergeproduction-setup/research.md) | Completed comparative research snapshot; source evidence, not product authority or implementation evidence. |
| [`skills/best-practices/pixi-2d/SKILL.md`](../../skills/best-practices/pixi-2d/SKILL.md) | Historical PixiJS guidance; PixiJS is not in the approved stack. |
| [`skills/best-practices/2d-game-art/SKILL.md`](../../skills/best-practices/2d-game-art/SKILL.md) | 2D game-art and asset-provenance guidance; not an approved art direction. |
| [`skills/best-practices/merge-board-ux/SKILL.md`](../../skills/best-practices/merge-board-ux/SKILL.md) | Merge-board UX guidance; not a product decision or implementation claim. |
| `skills/` | Existing skill library. |

## Setup and test commands

The manifest pins pnpm 12.29.0 and requires Node `^22.13.0 || ^24.3.0 || >=26.0.0`. The checks below ran on Windows with Node 26.15.1 and pnpm 12.29.0. `pnpm-workspace.yaml` keeps the pnpm store and cache under the ignored `.pnpm-store` directory; the install command below also puts pnpm's machine-local state there.

| Task | Verified command or status |
|---|---|
| Install dependencies | `pnpm install --state-dir .pnpm-store\state` |
| Verify the existing lockfile against the local cache | `pnpm install --frozen-lockfile --offline --state-dir .pnpm-store\state` |
| Check dependency peers | `pnpm peers check` |
| Check Expo SDK dependency versions | `pnpm exec expo install --check` |
| Type-check the app | `pnpm exec tsc --noEmit` |
| Start the development server | `pnpm start --localhost --port 18971` served the prototype Android development bundle locally. The prototype has not been run on a device or emulator. |
| Focused board tests | `node --test tests\board.test.mjs` |
| Build or package | Not available; there is no release packaging setup. |

The offline install requires a populated local store. pnpm reports an optional `expo-sqlite` agent skill awaiting permission; the skill has not been approved and is not required for installing the SQLite package. No device, emulator, or native-build checks have been run.
