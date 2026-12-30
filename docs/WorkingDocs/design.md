# MergeProduction — Product & Technical Direction

> **Authority and status:** This page owns product direction, approved technology decisions, architecture boundaries, and open product questions for MergeProduction. Decisions are not implementation claims. See [gameflow.md](gameflow.md) for implementation status and source-confirmed behavior and [CONTEXT.md](CONTEXT.md) for agreed terms.

## Known direction

- MergeProduction is a new mobile-first 2D merge game.
- The working space is tiled; each tile can hold at most one item, and tiles may be empty. A 20×20 board is an example only, not a selected size or requirement.
- Two or more identical items can merge into an item of a higher tier.
- A user-provided colorful, dense square-tile board screenshot is inspiration only. It does not establish a final visual style or grant rights to reproduce or use any depicted art.

The following decisions apply to the prototype only; future product direction remains open unless explicitly approved.

## Approved prototype decisions

These are user-approved decisions, not claims that gameplay is implemented; see [gameflow.md](gameflow.md) for source-confirmed status.

- Use a 4 × 5 board with at most one entity per tile. A new session starts with only a level 1 farm spawner; other tiles are empty.
- Items have typed identities and levels: grain level 1, flour level 2, and bread level 3. Spawners have a type and level; the farm is level 1.
- Double-tap a spawner to produce an item on a random empty tile. Farms produce grain, plantations produce sugarcane, and mines produce iron, coal or diamonds. A full board blocks production.
- Spawners begin at full charge and have per-kind capacity and continuous wall-clock recharge: farms hold 8 charges and restore 1 every 30 seconds; plantations hold 5 and restore 1 every 60 seconds; mines hold 3 and restore 1 every 120 seconds. Recharge begins after a successful spawn and restores charges incrementally up to capacity using wall-clock time, including time spent with the app backgrounded. A spawn does not reset an active recharge timer; unsuccessful spawns do not consume charge. Because the full board is saved locally, the recharge deadline continues to elapse while the app is backgrounded or closed and is evaluated when the saved spawner is used again.
- Keep the coin balance and spawner shop icon above the board at every balance. Show prices in a compact picker and disable unavailable purchases. Initial prices are 10 coins for a farm, 30 for a plantation and 100 for a mine. Require an empty tile, charge once, then celebrate with fireworks before placing the spawner.
- Support dragging an item to a destination and tap-selecting an item followed by tapping a destination. Moving to an empty tile places the item there and empties its source.
- Moving one grain onto another merges the pair into flour on the destination; moving one flour onto another merges the pair into bread on the destination. Both inputs are consumed and the source becomes empty. Invalid actions leave the board unchanged.
- Each successful merge has a 1% base chance to add one bonus item. The merged item's optional `bonusitemsspawn` modifier increases that chance relatively: flour +100% yields 2%, and bread +150% yields 2.5%. On a successful bonus roll, select Coin or Purse of coins by weights 4:1 (80%/20%), then place it on a randomly selected empty tile if one is available.
- Provide reset to restore the initial board with only the farm.
- Use warm bakery art and support reduced motion without losing essential state or action feedback. See [visual-design.md](visual-design.md) for supplemental art guidance.
- Persist and restore the prototype coin balance and full board locally with Expo SQLite. Do not persist transient selection, feedback, purchase-animation, or message state. Persist committed board and balance changes; load the save before enabling gameplay. No save versioning, migration, backend, or cloud sync is included.

## Approved technology direction

The approved stack uses pnpm, Expo, React Native, React, TypeScript, Expo Router, React Native Paper, Zustand, and Expo SQLite. Installing dependencies does not establish that an application, gameplay, or persistence has been implemented; see [PROJECT_INFO.md](PROJECT_INFO.md) for the actual checkout and verified commands.

Expo SQLite is the chosen local-device persistence technology. The save shape, timing, and user-facing recovery experience are not yet designed. The project is in early development: read and write only the current save shape; incompatible or malformed saves must fail visibly or be deliberately reset, not silently replaced while left in place. Do not add save versions, migrations, legacy fallbacks, or compatibility layers.

Cloud/backend services and accounts are deferred, as are web and iOS releases. This does not decide the remaining release target or packaging approach. The earlier PixiJS proposal is not part of the approved stack.

## Code ownership boundaries

These boundaries are requirements for future implementation, not evidence that the modules or gameplay already exist.

- **Domain:** Keep game rules and operations deterministic, typed, named, and testable independently of React Native and persistence. Domain operations do not access persistence.
- **Presentation:** React Native UI, Expo Router, and React Native Paper present state and translate user actions into commands; UI does not implement business logic.
- **Runtime state:** Keep Zustand state and coordination separate from UI, domain operations, and persistence adapters.
- **Persistence:** Isolate Expo SQLite storage in adapters separate from UI, state, and domain rules.
- **File responsibilities:** `*Rules.ts`, `*Constants.ts`, and `*Types.ts` do not contain executable business logic, UI, or persistence. Put code-owned domain catalogues, balance values, and deterministic game configuration in that domain's named `*Constants.ts` module; keep technical implementation details local to their owning module.
- **Public module surfaces:** As public surfaces are established, use `game/core/index.ts`, `game/index.ts`, and `ui/index.ts`; prefer wildcard re-exports, retaining internal leaf imports when a barrel would create a dependency cycle.
- **Verification:** Keep domain rules independently testable where practical. The test framework and verification targets have not been selected.

No board interaction, detailed save schema, or completed application is prescribed by these boundaries.

## Open questions

Resolve questions deliberately before treating a proposal as product behavior. Prototype decisions above do not settle the broader game.

### Board and merge rules

- What progression, costs, or limits should govern spawner production beyond the level 1 farm prototype?
- For the broader game, can the board change shape or size, and how should a large board remain operable on a phone?
- What feedback and cancellation behavior should accompany prototype interactions?
- Beyond the approved prototype pairs, which items count as identical, which properties affect identity, and what grouping or adjacency rules apply?
- Beyond the approved prototype tiers, how are tiers created and progressed, including behavior at the highest tier?

### Product loop and progression

- What does the player work toward beyond the prototype, and what are the core session loop and stopping points?
- Beyond prototype grain spawning, how are items produced or introduced, and what production/economy rules govern pacing and limits?
- Is any time-based or offline progression intended?
- What onboarding or help is needed, and how can it be skipped or revisited?

### Mobile experience and visuals

- Which platform(s), device classes, orientation(s), and packaging approach are intended?
- Beyond prototype reduced-motion support, what accessibility behavior is needed for touch, text scaling, assistive technology, and color-independent cues?
- Beyond the warm bakery prototype direction, what detailed visual style, sound, animation, and feedback language should the game use?
- What are the provenance, license, permissions, and attribution requirements for every reference and shipped asset?

### Data and delivery

- What save shape, save/load lifecycle, and user-facing recovery experience should be used with the approved Expo SQLite adapter and early-development constraints above?
- What data, if any, may leave the device, and what privacy/retention rules apply?
- Is a backend needed in the future? Backend services remain deferred unless explicitly approved.
- What acceptance criteria, automated checks, and device checks will demonstrate the chosen behavior?
