# Gameplay Flow and Implementation Evidence

This page owns source-confirmed gameplay flows, runtime state and persistence behavior, and verification evidence. [design.md](design.md) owns product decisions; [CONTEXT.md](CONTEXT.md) owns agreed terminology.

## Current status

The Expo Router route renders the board prototype after local-save initialization. The app persists the coin balance and full board in Expo SQLite after committed board or balance changes, including localhost admin coin additions and charge resets, and restores them before gameplay becomes available. The loopback-only web admin dashboard can reset every spawner to its configured charge capacity and clear recharge deadlines without changing the balance. Transient selection and feedback state are not saved. Malformed stored data blocks startup with a visible error and an explicit reset action. Native-device behavior has not been verified.

### First playable board — source implemented

- [`game/core/board.ts`](../../game/core/board.ts) creates a 4 × 5 board with only a level 1 farm. Typed entities carry a category, identity and level; farm activation fills a randomly selected empty slot with grain. Spawners choose from weighted item outcomes using an injectable random source; mines produce iron, coal or diamonds. Purchases check the balance and reserve a random empty tile. Item merges advance grain to level 2 flour and flour to level 3 bread without mutating input. Invalid merges leave contents unchanged. Successful merges make an additional injectable random roll for bonus items: base chance 1%, modified by the resulting item's optional `bonusitemsspawn` value; Coin and Purse of coins are selected by weights 4:1 and placed on a randomly selected empty slot when available.
- [`ui/boardStore.ts`](../../ui/boardStore.ts) holds board and transient interaction state in memory and calls the domain operations. Each spawner starts at its configured capacity and spends one charge per successful production. Its first successful spawn starts a wall-clock recharge deadline; one charge returns per interval, repeated spawns preserve the deadline, and recovered charges are capped at capacity. Failed production does not spend charge. The selected-spawner description shows available charges and the next recharge time. Committed board and balance changes are sent to [`localSave.ts`](../../game/persistence/localSave.ts); recharge deadlines are stored as part of the board.
- [`ui/BakeryBoard.tsx`](../../ui/BakeryBoard.tsx) renders the checkerboard with [`ItemArt`](../../ui/ItemArt.tsx), tap/drag handlers, double-tap spawner production, sales and a permanent coin balance and shop button above the board with a compact spawner picker. `ItemArt` maps grain, flour and bread board/recipe items to the Blender-rendered PNG alternatives in `ui/art`; the original grain and bread PNGs remain in use as header decoration. Spawner charge counts and next-charge countdowns are shown in the info box when a spawner is selected, not on board tiles. Only a spawner with zero available charges receives a shade that clears clockwise toward its next charge; spawners with charges remaining have no recharge shade. The route is [`app/index.tsx`](../../app/index.tsx).
- [`boardStore`](../../ui/boardStore.ts) charges for an accepted purchase and holds the next board until [`PurchaseFireworks`](../../ui/PurchaseFireworks.tsx) finishes its animation or reduced-motion announcement. Board actions pause during the celebration; the newly placed spawner is selected afterward.
- [`dragPoint`](../../ui/dragGeometry.ts) keeps the drop target under the finger while lifting the illustration above it. The board outlines empty spaces, marks merges with `+` and blocked targets with `×`, and settles moves from the release offset. Successful merges highlight the consumed tiles and bring their original items together at the destination before the result pops into view. Reduced motion skips the animation and shows the result immediately.
- On 2026-12-30, `node --test tests\board.test.mjs` passed ten focused tests and `pnpm exec tsc --noEmit` passed after introducing item definitions and farm production. The Node runner emits a module-type warning. The Node runner emits a module-type warning. A temporary `pnpm start --localhost --port 18971` server returned the Android development bundle with the prototype UI text; it was stopped after the check.
- On 2026-12-30, `node --test tests\board.test.mjs` passed 13 tests, including deterministic checks on both sides of Mine?s 50% threshold; `pnpm exec tsc --noEmit` passed. No device or emulator check was run.
- On 2026-12-30, `node --test tests\spawner-cooldown.test.mjs` passed four focused domain tests and `node --experimental-specifier-resolution=node --test tests\board.test.mjs` passed 21 tests; `pnpm exec tsc --noEmit` passed. Coverage includes configured capacities and intervals, first-spawn cadence, incremental catch-up, capacity capping, and blocked production. The specifier-resolution flag is needed by this Node runner for the Expo SQLite module's extensionless import. No device or emulator check was run.
- [`boardGesture`](../../ui/boardGesture.ts) records the pressed tile and distinguishes a tap from a drag after six units of movement. On 2026-12-30, Playwright reproduced the mouse drag regression and verified drag-to-empty, drag-to-merge and click-to-merge after the fix in the local browser preview.
- **Native device/emulator verification:** not run. Browser checks do not verify native touch or animation feel.

### Board sounds

[Board actions](../../ui/boardStore.ts) trigger distinct move, merge, multi-merge and invalid cues, plus a second cue when a merge places a bonus item. Producing an item plays a spawn cue; a blocked spawn plays the invalid cue. A successful purchase starts the fireworks sound once. [Playback](../../ui/useBoardSounds.ts) uses bundled effects, not saved state. Previews and restores are silent.

## Evidence guidelines

- Separate a product decision from implemented behavior. Link decisions to [design.md](design.md); do not use this page to approve new mechanics.
- Describe current behavior only when backed by the current source. Record repository-relative source paths and relevant symbols or ranges.
- Record automated verification with the exact test path or command, result, and date. Do not claim a test or check that was not run.
- Record interactive verification with the build/revision, target and device or emulator, reproducible steps, result, and date. A design document or screenshot alone does not establish runtime behavior.
- Mark missing, incomplete, or unverified behavior plainly. Keep known limitations beside the flow they qualify.

## Source-confirmed flow template

Copy this section when an implemented flow is ready to document. Replace each prompt with evidence, or mark it **not implemented**, **not verified**, or **not applicable**. Do not fill it from a proposal.

### [Flow name] — [implementation status]

- **Related product decision:** [link to the relevant design.md section, or “none recorded”]
- **Entry point and preconditions:** [source-confirmed state and conditions]
- **User action or input:** [what the user does, including validation]
- **State transition:** [before/after state and rule, with source references]
- **Presentation and feedback:** [what the UI/renderer displays, with source references]
- **Persistence effects:** [what is written, when, or “none”; include source references]
- **Interruption and relaunch:** [observed behavior and evidence, or “not verified”]
- **Failure handling and recovery:** [trigger, user-visible result, retry/reset/restore behavior, and source evidence]
- **Automated verification:** [test path, exact command, result, and date; or “none”]
- **Manual/device verification:** [build/revision, target/device, steps, result, and date; or “not run”]
- **Known gaps:** [unimplemented paths, assumptions, and limitations]

## Verification record template

Use focused checks that match the flow being documented. Keep expected behavior linked to a decision and actual behavior linked to evidence.

| Date | Build/revision | Target/device | Scenario | Source/test/check and exact command | Result and limitations |
|---|---|---|---|---|---|
| [Fill in] | [Fill in] | [Fill in] | [Fill in] | [Fill in] | [Fill in] |

## Persistence, failure, and restore

[`game/persistence/localSave.ts`](../../game/persistence/localSave.ts) stores one current-shape balance and board row in Expo SQLite, without versioning or migrations. The root layout loads before rendering gameplay and restores the store. A malformed save or SQLite read failure blocks startup and displays an error with an explicit **Reset game data** button. Choosing reset replaces the saved row with the initial board and zero balance, then enters gameplay; if reset fails, startup remains blocked. Write failures set a store error state, but no visible write-error presentation is implemented. No device or emulator persistence check has been run.

On 2026-12-30, `pnpm exec tsc --noEmit` passed. `node --test tests\\board.test.mjs` passed 21 tests. Initial test execution exposed Node failing to resolve Expo SQLite when statically imported by the store; lazy-loading the adapter fixed this test-environment issue. No SQLite device test was run.
