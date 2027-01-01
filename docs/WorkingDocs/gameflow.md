# Gameplay Flow and Implementation Evidence

This page records behavior confirmed by the current source, test evidence, and known implementation gaps. [design.md](design.md) owns prototype product decisions; [CONTEXT.md](CONTEXT.md) owns shared terms.

## Current implementation

The Expo Router app loads its local save before rendering the board route. The initial board is a 4-column × 5-row array with one level-1 farm spawner at index 0 and 19 empty slots. The runtime starts with a zero coin balance when no save row exists. Native-device behavior has not been verified.

### Domain model, catalogue, and economy

- [`game/core/boardTypes.ts`](../../game/core/boardTypes.ts) defines item, spawner, board, merge-mode, merge-hint, and move-result types. Items have a catalogue `type`, craft `level`, and separate `sizeLevel`.
- [`game/core/itemConstants.ts`](../../game/core/itemConstants.ts) defines 23 item identities across farm, plantation, mine-metal, mine-fuel, currency, and gems; each has six display names, a craft level, and a size-1 base value. It also owns 17 craft recipes, line bonus baselines, and size-weighted coin/diamond bonus outcomes.
- [`game/core/gameConstants.ts`](../../game/core/gameConstants.ts) defines the 4 × 5 board, six size-unit counts (1, 2, 4, 8, 16, 32), and shared value multipliers (1, 3, 10, 36, 136, 528). [`board.ts`](../../game/core/board.ts) calculates item value, recipe profit, and line/tier/size bonus chance from those definitions.
- [`sellItem`](../../game/core/board.ts) removes only an item and returns its value; the store adds that amount to the coin balance. Spawners cannot be sold through this operation.

### Spawner production and progression

- [`game/core/spawnerConstants.ts`](../../game/core/spawnerConstants.ts) defines farm, plantation, and mine prices (10, 30, and 100 coins), five named levels per kind, base capacities and recharge intervals, and mine line weights (iron ore 50, coal 49, diamond 1).
- [`game/core/spawners.ts`](../../game/core/spawners.ts) places purchased level-1 spawners in random empty slots, chooses a random empty production destination, then selects from the spawner's configured output line and its weighted item/size outcomes. The item-line selection favors lower craft levels and sizes; spawner levels change the progression-step weights.
- Level-1 capacities are farm 8, plantation 5, mine 3. Their base recharge intervals are 30, 60, and 120 seconds. Each later spawner level adds one capacity and reduces that base interval by 10% per level step. Successful production spends one charge and starts a wall-clock deadline if none is active; later spawns preserve it. Recharge catches up elapsed intervals and caps at the level's capacity. Full boards and depleted spawners do not spend a production charge.
- [`performMove`](../../game/core/board.ts) upgrades two identical spawners of the same kind and level, up to level 5. In the current working source, charges are combined up to the new level's capacity and the earlier non-null recharge deadline is retained unless the upgraded spawner is full. Different kinds, different levels, and max-level spawners are invalid merges.

### Item moves and presentation

- Moving an entity onto an empty slot moves it and empties its source. Item craft requires equal sizes and a configured recipe; multi-input recipes additionally require the remaining ingredients adjacent to the destination. The craft result remains at the input size and all participants are consumed. Invalid moves leave board contents unchanged.
- Craft is the default mode. The selected-item panel offers **Bundle instead**, which combines two identical item types at equal size into the next size; Size 6 cannot be bundled. Successful item crafts and bundles roll for a bonus item using the result's line, craft tier, and size. If the roll succeeds, a free slot receives a weighted coin or diamond at one of six sizes when space remains.
- [`ui/BakeryBoard.tsx`](../../ui/BakeryBoard.tsx) renders the board, wallet, shop, item/spawner information, recipe/profit hints, sale action, merge hints, and accessibility announcements. It supports tap selection and drag/drop; [`ui/boardGesture.ts`](../../ui/boardGesture.ts) distinguishes a tap from a drag at six pixels. A spawner is activated by a second tap on the same slot within 350 ms.
- [`ui/ItemArt.tsx`](../../ui/ItemArt.tsx) maps spawner artwork and each catalogue item's six size-specific assets. Purchase uses [`SpawnerPicker`](../../ui/SpawnerPicker.tsx) and [`PurchaseFireworks`](../../ui/PurchaseFireworks.tsx); selection, move, and spawner-activation handlers ignore input while a purchase is pending. [`useBoardSounds`](../../ui/useBoardSounds.ts) plays seven bundled effects for move, merge, multi-merge, invalid action, spawn, bonus spawn, and fireworks.
- Reduced-motion preference is read and subscribed to in the board UI; merge and purchase feedback have non-animated/announced paths. No native screen-reader, touch, animation-feel, or device layout evaluation has been recorded.

### Local persistence and admin route

- [`game/persistence/localSave.ts`](../../game/persistence/localSave.ts) uses Expo SQLite database `mergeproduction.db` and one `game_save` row (`id = 1`) with a numeric coin balance and JSON board. Writes are serialized. The adapter creates the table if absent and has no schema version or migration path.
- [`app/_layout.tsx`](../../app/_layout.tsx) waits for load before rendering gameplay. No row starts the store's initial board and zero balance. Malformed/incompatible data or read failure blocks startup; **Reset game data** deletes the row and writes a new initial save. No device/emulator SQLite check has been run.
- Known save gap: the parser in `localSave.ts` accepts only each spawner's base `level` and base maximum charge, while board rules allow spawner levels 2–5. A successfully persisted upgraded spawner therefore fails validation on the next load. The store's admin `resetAllCharges` action also uses base capacities instead of the selected level's capacity.
- Save-write errors set `persistenceError`; the board UI does not render that state. The loopback-only browser admin route at [`app/admin.tsx`](../../app/admin.tsx) does display it, accepts positive safe-integer coin additions, and resets spawner charges. Admin additions and resets write through the same save adapter.

## Verification observed on 2026-12-31

- `pnpm exec tsc --noEmit` — passed.
- `node --test tests\board.test.mjs tests\spawner-cooldown.test.mjs tests\spawnerShade.test.mjs` — 43 passed, 2 failed. The failures are the plantation and mine full-definition deep-equality checks at `tests/board.test.mjs` lines 129–136; actual definitions now also contain the five-tier `levels` array. Node emitted module-type warnings for TypeScript files.
- No native-device, emulator, or SQLite-device verification was run. See [PROJECT_INFO.md](PROJECT_INFO.md) for environment and command details.

## Evidence guidelines

- Keep approved product decisions separate from implemented behavior. Link decisions to [design.md](design.md); do not use this page to approve new mechanics.
- Describe behavior only when backed by the current source. Record repository-relative source paths and relevant symbols.
- Record automated checks with the exact command, result, and date. Do not claim a check that was not run.
- Record interactive verification with the build/revision, target/device, reproducible steps, result, and date. A design document or screenshot alone does not establish runtime behavior.
- Mark missing, incomplete, or unverified behavior plainly. Keep known limitations beside the flow they qualify.

## Source-confirmed flow template

Copy this section when an implemented flow needs a focused record. Replace each prompt with evidence, or mark it **not implemented**, **not verified**, or **not applicable**. Do not fill it from a proposal.

### [Flow name] — [implementation status]

- **Related product decision:** [link to the relevant design.md section, or “none recorded”]
- **Entry point and preconditions:** [source-confirmed state and conditions]
- **User action or input:** [what the user does, including validation]
- **State transition:** [before/after state and rule, with source references]
- **Presentation and feedback:** [what the UI displays, with source references]
- **Persistence effects:** [what is written, when, or “none”; include source references]
- **Interruption and relaunch:** [observed behavior and evidence, or “not verified”]
- **Failure handling and recovery:** [trigger, user-visible result, and source evidence]
- **Automated verification:** [test path, exact command, result, and date; or “none”]
- **Manual/device verification:** [build/revision, target/device, steps, result, and date; or “not run”]
- **Known gaps:** [unimplemented paths, assumptions, and limitations]

## Verification record template

| Date | Build/revision | Target/device | Scenario | Source/test/check and exact command | Result and limitations |
|---|---|---|---|---|---|
| [Fill in] | [Fill in] | [Fill in] | [Fill in] | [Fill in] | [Fill in] |