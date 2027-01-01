# Project Information

This page records confirmed paths and setup status for the current checkout. See the [documentation workflow](documentation-workflow.md) for document ownership.

## Project direction

MergeProduction is an in-progress, mobile-first 2D merge-game prototype. The current board is 4 × 5; each tile may be empty or hold one item or spawner. Item crafting follows configured recipes, and identical items can be bundled to the next size. Broader product board sizing and release targets remain open.

The approved prototype decisions and mobile stack are documented in [design.md](design.md). The current implementation includes an Expo SQLite save adapter, but native-device persistence and interaction have not been verified. No release target or release package is established. Any supplied reference screenshot is inspiration, not permission to reuse art.

## Current checkout

The pnpm manifest and lockfile, Expo Router prototype, Expo SQLite local-save adapter, catalogue art, bundled action sounds, and focused Node tests are in the checkout. This review verified TypeScript compilation, but the focused test command currently has two stale assertion failures; see the dated results below. No native-device, emulator, or SQLite-device behavior has been verified. See [gameflow.md](gameflow.md) for source evidence and limitations.

| Existing path | Purpose |
|---|---|
| [`package.json`](../../package.json), [`pnpm-lock.yaml`](../../pnpm-lock.yaml), [`pnpm-workspace.yaml`](../../pnpm-workspace.yaml) | Dependency manifest, lockfile, pnpm and Node requirements, start script, and project-local pnpm store/cache configuration. |
| [`app.json`](../../app.json), [`tsconfig.json`](../../tsconfig.json) | Expo app/plugin settings and strict TypeScript configuration. |
| [`app/_layout.tsx`](../../app/_layout.tsx) | Providers and startup gate: load local save before rendering routes; display a reset path when load fails. |
| [`app/index.tsx`](../../app/index.tsx), [`app/admin.tsx`](../../app/admin.tsx) | Board route and a browser-only admin route restricted in source to loopback hostnames. |
| [`game/core/board.ts`](../../game/core/board.ts), [`game/core/spawners.ts`](../../game/core/spawners.ts) | Pure board initialization, movement, craft/bundle rules, sale/value helpers, merge hints, spawner purchase, weighted production, and recharge operations. |
| [`game/core/boardTypes.ts`](../../game/core/boardTypes.ts), [`game/core/gameConstants.ts`](../../game/core/gameConstants.ts), [`game/core/itemConstants.ts`](../../game/core/itemConstants.ts), [`game/core/spawnerConstants.ts`](../../game/core/spawnerConstants.ts), [`game/core/index.ts`](../../game/core/index.ts) | Typed board model, board/size configuration, item catalogue and recipes, spawner definitions, and core public exports. |
| [`game/persistence/localSave.ts`](../../game/persistence/localSave.ts) | Expo SQLite save/read/reset adapter for the current board and coin-balance shape. See the known save limitations in [gameflow.md](gameflow.md). |
| [`ui/BakeryBoard.tsx`](../../ui/BakeryBoard.tsx), [`ui/boardStore.ts`](../../ui/boardStore.ts) | Board presentation and Zustand runtime/action coordination. |
| [`ui/ItemArt.tsx`](../../ui/ItemArt.tsx), [`ui/art/catalog/`](../../ui/art/catalog/) | Explicit mapping and per-item/per-size artwork used by the board. |
| [`ui/SpawnerPicker.tsx`](../../ui/SpawnerPicker.tsx), [`ui/PurchaseFireworks.tsx`](../../ui/PurchaseFireworks.tsx), [`ui/useBoardSounds.ts`](../../ui/useBoardSounds.ts) | Purchase picker, purchase feedback, and board sound playback. |
| [`assets/sounds/`](../../assets/sounds/) | Seven bundled prototype sound effects. |
| [`tests/board.test.mjs`](../../tests/board.test.mjs), [`tests/spawner-cooldown.test.mjs`](../../tests/spawner-cooldown.test.mjs), [`tests/spawnerShade.test.mjs`](../../tests/spawnerShade.test.mjs) | Built-in Node test-runner coverage for domain, store, gesture, recharge, and shade behavior. |
| [`readme.md`](../../readme.md), [`AGENTS.md`](../../AGENTS.md), [`skills/mobilegamedev-gram/SKILL.md`](../../skills/mobilegamedev-gram/SKILL.md) | Project entry point, canonical repository rules, and task router. |
| [`docs/WorkingDocs/design.md`](design.md), [`docs/WorkingDocs/CONTEXT.md`](CONTEXT.md), [`docs/WorkingDocs/gameflow.md`](gameflow.md) | Prototype/product decisions, shared terms, and source-confirmed implementation evidence. |
| [`docs/WorkingDocs/visual-design.md`](visual-design.md), [`docs/WorkingDocs/documentation-workflow.md`](documentation-workflow.md), [`docs/WorkingDocs/versionlog.md`](versionlog.md) | Visual/art provenance guide, documentation ownership/process, and commit history. |
| [`docs/WorkingDocs/plansandtasks/`](plansandtasks/) | Current task-specific trackers. The repository-root `plansandtasks/` folder is retired. |
| [`skills/best-practices/2d-game-art/SKILL.md`](../../skills/best-practices/2d-game-art/SKILL.md), [`skills/best-practices/merge-board-ux/SKILL.md`](../../skills/best-practices/merge-board-ux/SKILL.md) | Supplemental art and board-UX guidance, not product authority. |

## Setup and test commands

The manifest pins pnpm 12.29.0 and requires Node `^22.13.0 || ^24.3.0 || >=26.0.0`. This review ran on Windows with Node 26.15.1 and pnpm 12.29.0. `pnpm-workspace.yaml` configures the project-local `.pnpm-store`. There is no test script in `package.json`; tests are invoked directly with Node's built-in runner.

| Task | Command or current evidence |
|---|---|
| Install dependencies | `pnpm install` (use the pinned pnpm version; not rerun during this documentation review). |
| Type-check the app | `pnpm exec tsc --noEmit` — passed 2026-12-31. |
| Focused tests | `node --test tests\board.test.mjs tests\spawner-cooldown.test.mjs tests\spawnerShade.test.mjs` — 43 passed, 2 failed on 2026-12-31. The failures are the two plantation/mine `SPAWNER_DEFINITIONS` deep-equality expectations in `tests/board.test.mjs`; current definitions include the `levels` array. Node also emitted module-type warnings. |
| Start the development server | `pnpm start` is the manifest script; not run during this review. |
| Native-device, emulator, or SQLite-device verification | Not run. |
| Build or package | No release build/package script is present in `package.json`; no release target is established. |

The test failures are recorded rather than hidden as a passing suite. They do not prevent the TypeScript check from passing. The local-save adapter exists, but an installed dependency or local server response is not evidence that native persistence works on a device.
