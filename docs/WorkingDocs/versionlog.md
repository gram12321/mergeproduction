# MergeProduction Version Log

## Instructions

This is the historical record of meaningful changes in the repository's version-named commits. It is not a release schedule, a current-status page, or evidence that a release exists. Use the version string at the start of each commit subject as the entry version; these repository versions do not need a separate Git tag.

For this reconstructed history, each summary and file note was checked against the specific commit's changed paths and source diff, not inferred from its subject. The statistics below are Git's text-line insertions/deletions and exclude changes to this version-log file; binary assets are not represented in those line totals. Future entries should use the exact authorized change set, actual date, exact commit version string, commit subject/hash or merge source, and available text-line statistics. Do not invent a version or hash.

This log records committed changes only. Do not add a historical entry for uncommitted working-tree changes. Before a future commit or merge directly authorized by a human, update this log with the actual meaningful changes included in that operation and ensure the log update is included. This requirement does not authorize Git publication.

Use `NEW FILE` and `REMOVED` markers when appropriate. Keep summaries factual, distinguish implementation from product decisions, and state material limitations rather than claiming validation not evidenced by the change.

## Entries

## Version 0.00042 - Core extraction and documentation cleanup
**Date:** 2026-12-31 | **Commit(s):** `cd6bef6` (`0.00042 cleanup`) | **Stats:** +261 / -703 (version-log update excluded)

### Summary
- Split spawner operations and their configuration from the board module into dedicated core modules while keeping the public core exports.
- Moved current task records into `docs/WorkingDocs/plansandtasks/`, removed completed or older root task records, and retired the root `plansandtasks/` tree.
- Updated the board header to use catalog artwork and removed superseded root-level item images.

### Changes
- `game/core/gameConstants.ts`, `game/core/itemConstants.ts`, `game/core/spawnerConstants.ts` - separated board/size configuration, item catalogue/recipes/bonus configuration, and spawner prices/tiers/definitions.
- `game/core/spawners.ts`, `game/core/board.ts`, `game/core/index.ts` - extracted spawner naming, offers, purchase, recharge, and weighted spawning; retained exports through the core barrel.
- `game/persistence/localSave.ts` - updated imports to the separated constants modules.
- `ui/BakeryBoard.tsx` - changed board-header artwork references to existing catalog assets.
- **REMOVED:** `ui/art/bread.png`, `cake.png`, `coal.png`, `coin.png`, `diamond.png`, `flour.png`, `grain.png`, `iron.png`, and `sugarcane.png` - superseded root-level item images.
- `AGENTS.md`, `docs/WorkingDocs/PROJECT_INFO.md`, `docs/WorkingDocs/documentation-workflow.md`, `readme.md` - changed task/document references to the new `docs/WorkingDocs/plansandtasks/` location and corrected the SQLite-presence statement in project inventory.
- **MOVED:** Five task records from root `plansandtasks/` into `docs/WorkingDocs/plansandtasks/`.
- **NEW FILE:** `docs/WorkingDocs/plansandtasks/documentation-cleanup.md` and `game-core-cleanup-task.md` - task-specific tracking records.
- **REMOVED:** Completed and older root task/research records and the retired root `plansandtasks/` tree.

### Notes
- The code refactor is not a release claim. Source tests and device verification are recorded separately in [gameflow.md](gameflow.md) and [PROJECT_INFO.md](PROJECT_INFO.md).

## Version 0.00041 - Spawner tiers and revised item artwork
**Date:** 2026-12-31 | **Commit(s):** `e3724a1` (`0.00041 better icons`) | **Stats:** +255 / -112

### Summary
- Added five-level spawner definitions and used spawner level in charge capacity, recharge interval, and weighted item/size production.
- Expanded bonus outcomes to all six coin and diamond sizes with decreasing within-line weights.
- Revised catalog item artwork and removed earlier Blender source/export files and obsolete task records.

### Changes
- `game/core/boardConstants.ts`, `game/core/board.ts` - defined named spawner tiers; tiered capacity/recharge behavior; weighted item and size selection based on item progression and spawner level; six-size coin/diamond bonus weights.
- `tests/board.test.mjs`, `tests/spawner-cooldown.test.mjs` - covered spawner output weighting, line selection, and the expanded bonus-size table.
- `ui/BakeryBoard.tsx`, `ui/ItemArt.tsx`, `ui/art/catalog/` - updated asset use/mapping and revised catalog artwork.
- **REMOVED:** Earlier Blender export/source files under `ui/art/` and completed/superseded icon task records.

### Notes
- The commit's historical spawner-merge behavior preserved destination charge state; later current working-tree edits are not part of this commit.

## Version 0.0004 - Resource catalogue, recipes, and size economy
**Date:** 2026-12-31 | **Commit(s):** `2b63e3e` (`0.0004 Items expansion`) | **Stats:** +4494 / -183

### Summary
- Expanded the catalogue to six sizes per item, introduced a shared unit/value ladder and recipe-based crafting, and added explicit bundle mode.
- Replaced earlier per-item values with a shared six-size value ladder and made bonus chance depend on item line, craft tier, and size; the first output table was still limited to two coin sizes.
- Added catalog artwork and updated local-save validation for the expanded item size model.

### Changes
- `game/core/boardConstants.ts`, `game/core/boardTypes.ts`, `game/core/board.ts` - added item craft levels, lines, six display names, base values, shared size values, 17 craft recipes, same-size recipe matching, multi-input participants, explicit craft/bundle modes, calculated sale/profit values, and line/tier/size bonus chance.
- `game/core/board.ts`, `game/core/boardTypes.ts` - added `SizeLevel`/`MergeMode` and made `performMove`/`findMergeHints` honor the selected mode and equal-size constraint.
- `BONUS_ITEM_DEFINITIONS` - replaced the earlier flat Coin/Purse/Diamond table with a two-outcome coin-size table; the all-size coin/diamond table arrived in `e3724a1`.
- `game/persistence/localSave.ts` - validated item size levels within the configured six-level range.
- `ui/BakeryBoard.tsx`, `ui/ItemArt.tsx`, `tests/board.test.mjs`, `tests/spawner-cooldown.test.mjs` - added bundle and recipe presentation, size-specific assets, and focused checks.
- **NEW FILES:** `ui/art/catalog/` size-specific item images and generator scripts for the expanded catalogue.
- `docs/WorkingDocs/CONTEXT.md`, `design.md`, `gameflow.md`, `visual-design.md` - documented catalogue terminology, product decisions, and implementation evidence.

### Notes
- The commit records prototype rules; it does not establish a release target or prove native-device persistence.

## Version 0.00031 - Board action sounds and merge gathering feedback
**Date:** 2026-12-31 | **Commit(s):** `a2ea92c` (`0.00031 Beta2`) | **Stats:** +282 / -37

### Summary
- Added bundled audio playback for board actions, including a distinct multi-merge cue.
- Added merge participant/bonus-result feedback data and corresponding UI gathering animation support.
- Added Blender-origin prototype item images alongside the existing artwork.

### Changes
- `assets/sounds/`, `ui/useBoardSounds.ts`, `ui/boardStore.ts` - added seven sound effects and dispatched sound events for move, merge, multi-merge, invalid action, spawn, bonus spawn, and purchase fireworks.
- `game/core/boardTypes.ts`, `game/core/board.ts`, `tests/board.test.mjs` - added merge-hint result types, returned bonus placement indices, and tested hint/bonus feedback data.
- `ui/BakeryBoard.tsx` - animated consumed merge participants toward the result and connected the board sound hook.
- **NEW FILES:** `ui/art/*-blender.png` and `ui/art/sources/farm-item-icons.blend` - prototype artwork and its authoring source.

### Notes
- This commit adds prototype feedback assets and behavior; it does not claim native listening or device interaction verification.

## Version 0.0003 - SQLite saves, spawner recharge, and three-way cake
**Date:** 2026-12-30 | **Commit(s):** `d93ce66` (`0.0003 Prototype beta`) | **Stats:** +677 / -102

### Summary
- Added an Expo SQLite adapter and gated route startup on save loading, with a visible reset path for malformed or unreadable local data.
- Added charge/recharge state to spawners and a local browser admin page for coin additions and charge reset.
- Added a three-input cake recipe and expanded shop, charge, and board presentation.

### Changes
- `game/persistence/localSave.ts`, `app/_layout.tsx` - stored balance and board JSON in SQLite; loaded before showing routes; offered reset to a new board after load failure.
- `game/core/board.ts`, `game/core/boardConstants.ts`, `game/core/boardTypes.ts`, `tests/spawner-cooldown.test.mjs` - implemented charge capacities, continuous wall-clock recharge, blocked-spawn handling, and initial multi-input cake crafting.
- `app/admin.tsx` - added local coin and charge tools restricted in source to loopback web hosts.
- `ui/SpawnerPicker.tsx`, `ui/spawnerShade.ts`, `ui/BakeryBoard.tsx`, `ui/boardStore.ts`, `tests/spawnerShade.test.mjs` - added purchase offers, charge display/shading, and related state/UI behavior.
- **NEW FILES:** `metro.config.js`, bakery background artwork, and task records for persistence, cooldown, admin, HUD, scenery, and multi-way merge work.

### Notes
- The commit adds implementation but does not establish native-device SQLite or interaction verification.

## Version 0.000231 - Spawner shop and purchase celebration
**Date:** 2026-12-30 | **Commit(s):** `0aaa947` (`0.000231 UI fixes`) | **Stats:** +234 / -18

### Summary
- Added priced farm, plantation, and mine offers based on the coin balance and available empty board space.
- Delayed board placement until the purchase celebration completes and blocked board actions during that pending state.

### Changes
- `game/core/board.ts`, `game/core/boardConstants.ts` - added prices, affordability offers, random empty-slot purchase, and balance deduction.
- `ui/boardStore.ts`, `ui/PurchaseFireworks.tsx`, `ui/BakeryBoard.tsx` - coordinated pending purchase state and fireworks/reduced-motion announcement before placement.
- `tests/board.test.mjs` - added purchase/affordability and completion-state coverage.
- **NEW FILE:** `plansandtasks/spawner-shop/task.md` - implementation tracker.

### Notes
- This describes committed prototype behavior, not a release-ready store or monetization system.

## Version 0.00023 - Additional spawners, selling, and bonus items
**Date:** 2026-12-30 | **Commit(s):** `a311311` (`0.00023 more spawners`) | **Stats:** +255 / -33

### Summary
- Added plantation and mine production options, randomized empty-slot placement, and weighted mine output.
- Added item sale and an early merge-triggered bonus-item roll with item-specific bonus modifiers.
- Added selected-item details and corresponding artwork/UI paths.

### Changes
- `game/core/board.ts`, `game/core/boardConstants.ts`, `game/core/boardTypes.ts` - added randomized production, 50:49:1 mine outputs, sale values, coin/purse/diamond bonus data, and bonus chance modifiers for flour and bread.
- `ui/boardStore.ts`, `ui/BakeryBoard.tsx`, `ui/ItemArt.tsx` - connected sale and selected-item information to presentation.
- `tests/board.test.mjs` - added deterministic production and sale/bonus coverage.
- **NEW FILES:** `ui/art/coal.png`, `coin.png`, `diamond.png`, `purse-of-coins.png`, and `sell-icon.png`.

### Notes
- The later size-based bonus catalogue supersedes this commit's simpler bonus table and modifiers.

## Version 0.00022 - First spawner item lines
**Date:** 2026-12-30 | **Commit(s):** `142b31f` (`0.00022`) | **Stats:** +38 / -22

### Summary
- Added plantation and mine spawner kinds and the first sugarcane and iron item identities.
- Replaced the single farm-only type set with explicit item/spawner types and added matching prototype sprites.

### Changes
- `game/core/boardTypes.ts`, `game/core/boardConstants.ts` - added `sugarcane`, `iron`, and `plantation`/`mine` definitions.
- `ui/ItemArt.tsx`, `ui/BakeryBoard.tsx`, `ui/boardStore.ts` - connected new spawners and item names/art to the UI.
- **NEW FILES:** `ui/art/farm.png`, `iron.png`, `mine.png`, `plantation.png`, and `sugarcane.png`.

### Notes
- At this point each new spawner had a single output item; later commits expanded item lines and weighting.

## Version x.0001 - Project skill guidance refresh
**Date:** 2026-12-30 | **Commit(s):** `1f5479b` (`x.0001 skills`) | **Stats:** +50 / -22

### Summary
- Revised project skill instructions for MergeProduction terminology and workflow and reorganized completed task records.

### Changes
- `AGENTS.md`, `skills/best-practices/2d-game-art/SKILL.md`, `skills/best-practices/merge-board-ux/SKILL.md`, `skills/superpowers/`, `skills/toolsskills/` - updated agent routing and skill guidance.
- **MOVED:** Completed board-motion, setup/research, pnpm-stack, and welcome-page trackers under `plansandtasks/completed/`.
- **NEW FILES:** `docs/WorkingDocs/plansandtasks/agent-instruction-hygiene-task.md` and `plansandtasks/plantation-sugarcane/task.md`.

### Notes
- The instruction-hygiene task record was a tracker, not evidence that its listed global/user-scope work was completed.

## Version 0.00021 - Typed board entities and farm spawner
**Date:** 2026-12-30 | **Commit(s):** `5755968` (`0.00021 typesafety`) | **Stats:** +145 / -69

### Summary
- Replaced string-only board items with typed item and spawner entities and made the initial board start with a farm spawner.
- Added explicit item/spawner definitions and farm production while retaining immutable move/merge operations.

### Changes
- `game/core/boardTypes.ts`, `game/core/boardConstants.ts`, `game/core/board.ts` - introduced discriminated entities, type-based definitions, farm spawning, and typed matching-item merge behavior.
- `ui/boardStore.ts`, `ui/BakeryBoard.tsx`, `ui/ItemArt.tsx`, `tests/board.test.mjs` - adapted state, display, and tests to typed board entities.
- `docs/WorkingDocs/design.md`, `gameflow.md`, `visual-design.md` - updated prototype decisions and evidence.

### Notes
- This commit superseded the initial two-grain starting board from `96ad5e3`.

## Version 0.0002 - Initial Expo board prototype
**Date:** 2026-12-30 | **Commit(s):** `96ad5e3` (`0.0002 First prototype`) | **Stats:** +6742 / -225

### Summary
- Added the pnpm/Expo Router/React Native TypeScript project scaffold and the first playable board UI.
- Implemented a 4 × 5 immutable board model with empty-slot movement, matching-item merging, and grain spawning.

### Changes
- `app.json`, `app/_layout.tsx`, `app/index.tsx`, `package.json`, `pnpm-lock.yaml`, `pnpm-workspace.yaml`, `tsconfig.json` - added Expo project configuration and dependencies.
- `game/core/board.ts`, `game/core/boardConstants.ts`, `game/core/boardTypes.ts`, `game/core/index.ts` - implemented the initial board, grain-to-flour and flour-to-bread progression, and safe move/merge results.
- `ui/BakeryBoard.tsx`, `ui/boardStore.ts`, `ui/boardGesture.ts`, `ui/dragGeometry.ts`, `ui/ItemArt.tsx`, `ui/index.ts` - added board presentation, Zustand state, tap/drag movement, and initial grain/flour/bread artwork.
- `tests/board.test.mjs` - added focused board tests.
- `docs/WorkingDocs/design.md`, `gameflow.md`, `PROJECT_INFO.md`, `visual-design.md`, `AGENTS.md`, `readme.md` - recorded the prototype direction and source status.

### Notes
- The first commit state started with two grains at indexes 0 and 1; the later `0.00021` commit replaced them with a farm spawner.

## Version 0.00011 - MergeProduction documentation and skill setup
**Date:** 2026-12-28 | **Commit(s):** `7fdad09` (`0.00011 Init docs and skills`) | **Stats:** +1031 / -830 (version-log update excluded)

### Summary
- Reworked project docs and repository guidance around MergeProduction and added project-specific board/art skill guidance.
- Removed generated Graphify output and replaced inherited setup references with repository-specific research and task records.

### Changes
- `AGENTS.md`, `CLAUDE.md`, `readme.md`, `docs/WorkingDocs/` - revised project authority, design/context, implementation-evidence, project-info, cleanup, workflow, and version history pages; added the visual-design guide.
- `skills/best-practices/2d-game-art/SKILL.md`, `merge-board-ux/SKILL.md`, `pixi-2d/SKILL.md`, `skills/mobilegamedev-gram/SKILL.md` - added or adapted art, UX, historical renderer, and project-router guidance.
- `plansandtasks/mergeproduction-setup/task.md`, `research.md` - added comparative setup research and implementation tracking.
- **REMOVED:** `graphify-out/` generated cache and three dated inherited working-plan records.

### Notes
- Comparative research and inherited references are not current product approval or implementation evidence.

## Version 0.0001 - Initial inherited documentation baseline
**Date:** 2026-12-28 | **Commit(s):** `bda2186` (`0.0001 Inherritaged docs`) | **Stats:** +3816 / -0 (version-log creation excluded)

### Summary
- Added the initial repository documentation, project instructions, README, and skill library baseline.

### Changes
- `AGENTS.md`, `CLAUDE.md`, `readme.md`, `docs/WorkingDocs/` - added the initial project/agent entry points, design/context/status templates, project information, cleanup prompt, and version-log template.
- `skills/` - added the initial routing, engineering, research, art, and Supabase skill references.
- `graphify-out/` - added initial generated Graphify cache files, later removed by `7fdad09`.

### Notes
- The commit subject identifies inherited documentation; its claims are historical inputs, not current MergeProduction approval or proof of implementation.

### Entry template

```md
## Version <commit version string> - <short factual title>
**Date:** YYYY-MM-DD | **Commit(s):** <hash, exact planned commit subject, or merge source> | **Stats:** +<insertions> / -<deletions>

### Summary
- 1-3 bullets describing the intent and outcome.

### Changes
- `path/to/file` - what changed and why it matters.
- **NEW FILE:** `path/to/new-file` - purpose.
- **REMOVED:** `path/to/old-file` - reason removed or replaced.

### Notes
- Relevant limitations or follow-up notes.
```