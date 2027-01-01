# MergeProduction — Product & Technical Direction

> **Authority and status:** This page owns product direction, approved technology decisions, architecture boundaries, and open product questions for MergeProduction. Decisions are not implementation claims. See [gameflow.md](gameflow.md) for implementation status and source-confirmed behavior and [CONTEXT.md](CONTEXT.md) for agreed terms.

## Known direction

- MergeProduction is a new mobile-first 2D merge game.
- The broader game uses a tiled working space with at most one entity per tile; the current prototype is 4 × 5. A 20 × 20 board was illustrative only, not a selected product size.
- The prototype supports configured recipe crafting into a higher craft tier and an explicit bundle mode for two identical items into the next size.
- A user-provided colorful, dense square-tile board screenshot is inspiration only. It does not establish a final visual style or grant rights to reproduce or use any depicted art.

The following decisions apply to the prototype only; future product direction remains open unless explicitly approved.

## Approved prototype decisions

These are user-approved decisions, not claims that gameplay is implemented; see [gameflow.md](gameflow.md) for source-confirmed status.

- Use a 4 × 5 board with at most one entity per tile. A new session starts with zero coins and only a level 1 farm spawner; other tiles are empty.
- Items have typed identities, craft tiers, and size levels. Size levels represent 1, 2, 4, 8, 16, and 32 base units; size valuation uses one shared multiplier sequence.
- Double-tap a charged spawner to produce one item on a random empty tile. Farm and plantation select from their item lines; mines first select iron ore, coal, or diamond with weights 50:49:1, then choose a type and size from that item's line. At spawner level 1, each item craft-tier or size step halves the relative weight. Each spawner tier multiplies each progression-step weight by 1.25, making later tiers less strongly biased toward low-tier, small items. A full board or a depleted spawner blocks production without spending a charge.
- Farm, plantation, and mine spawners have five named levels. Capacities start at 8/5/3 and grow by one per level; recharge starts at 30/60/120 seconds and falls by 10% of the base interval per level step:

| Spawner | Level 1 → Level 5 names | Capacity (L1 → L5) | Recharge seconds (L1 → L5) |
|---|---|---:|---:|
| Farm | Farm → Homestead → Estate → Manor → Agricultural Estate | 8 → 12 | 30 → 18 |
| Plantation | Plantation → Sugar Estate → Sugar Mill → Refinery → Sugarworks | 5 → 9 | 60 → 36 |
| Mine | Mine → Quarry → Deep Mine → Mining Complex → Industrial Mine | 3 → 7 | 120 → 72 |

- A successful spawn starts recharge if none is active; subsequent successful spawns preserve the deadline. Elapsed wall-clock time can restore multiple charges up to that level's capacity. Recharge is evaluated when the saved spawner is used or presented; native background/closed-app timing has not been device-verified.
- Two spawners of the same kind and level can merge into the next level up to level 5. Their charges combine up to the new capacity; the earlier non-null recharge deadline is retained unless the upgraded spawner is already full. Different kinds, different levels, and max-level spawners do not merge.
- Keep the coin balance and spawner shop icon above the board at every balance. Show prices in a compact picker and disable unavailable purchases. Initial prices are 10 coins for a farm, 30 for a plantation and 100 for a mine. Require an empty tile, charge once, then celebrate with fireworks before placing the spawner.
- Support dragging an item to a destination and tap-selecting an item followed by tapping a destination. Moving to an empty tile places the item there and empties its source.
- Moving one grain onto another merges the pair into flour on the destination; moving one flour onto another merges the pair into bread on the destination. Both inputs are consumed and the source becomes empty. Invalid actions leave the board unchanged.
- Bonus spawn chance is calculated from the result item's line baseline, craft tier, and size: farm 0.5%, plantation 0.75%, mine metal/fuel 1.5%, currency 2%, and gems 2.5% base, plus 0.5 percentage points for each craft tier above 1 and each size above 1. A successful bonus roll selects from all six coin sizes and all six diamond sizes by weighted chance. Within each line, each larger size has half the weight of the previous size; the total diamond weight is lower than the total coin weight, so diamonds are less common overall. The selected item is placed on a random empty tile when available.
- On a malformed or incompatible local save, block gameplay and offer an explicit reset to a new board with only the level 1 farm and zero coins. There is no separate in-game reset control.
- Use warm bakery art and support reduced motion without losing essential state or action feedback. See [visual-design.md](visual-design.md) for supplemental art guidance.
- Persist and restore the prototype coin balance and full board locally with Expo SQLite. Do not persist transient selection, feedback, purchase-animation, or message state. Persist committed board and balance changes; load the save before enabling gameplay. No save versioning, migration, backend, or cloud sync is included.

## Prototype catalogue, recipes, and economy

The catalogue and merge rules below are product direction; see [gameflow.md](gameflow.md) for what source implements. Items have a **craft tier** and one of six shared **size levels**. Size levels represent 1, 2, 4, 8, 16, and 32 base units. Every item has one size-1 `baseValue`; values at all sizes use the shared multiplier sequence **1, 3, 10, 36, 136, 528**. Thus `item value = baseValue × size multiplier`; the ladder is defined once instead of copied to each item.

Recipe profit is not stored separately. It is calculated as `output item value − sum(all input item values)` at the recipe's size. Bundle profit is likewise `next-size value − 2 × current-size value`. Values and recipes must keep those differences positive; the displayed profit scales with size automatically.

Default board action is craft-first: matching ingredients perform their recipe. The selected-item panel has an explicit **Bundle instead** action to combine two identical item types at the same size into the next size. Bundling is unavailable at Size 6. Recipes require equal-size ingredients and create one result at that same size. Multiway ingredients must be adjacent to the destination.

Bonus spawn chance is calculated from the result item: **line baseline + 0.5 percentage points for each craft tier above 1 + 0.5 percentage points for each size above 1**. Line baselines are Farm 0.5%, Plantation 0.75%, Mine Metal 1.5%, Mine Fuel 1.5%, Currency 2%, and Gems 2.5%. On a successful bonus roll, select among all six coin and diamond sizes. Each larger size has half the weight of the previous size within its line; the diamond line has a lower total weight than the coin line.

### Inventory catalogue

Each value cell lists the six display names in size order, Size 1 through Size 6. The number in parentheses is the Size-1 base value; multiply by the shared size multiplier to get a specific size's sell value.

| Line / craft tier | Size 1 → Size 6 names | Base value |
|---|---|---:|
| Farm — Grain | Grain; Grain Stack; Grain Bale; Grain Wagon; Grain Freight; Grain Train | 1 |
| Farm — Flour | Flour; Flour Sack; Flour Crate; Flour Cart; Flour Pallet; Flour Shipment | 3 |
| Farm — Bread | Bread; Bread Basket; Bread Crate; Bread Cart; Bread Rack; Bread Display | 8 |
| Farm — Cake | Cake; Cake Box; Cake Case; Cake Cart; Cake Stand; Cake Display | 18 |
| Farm — Pastry | Pastry; Pastry Box; Pastry Crate; Pastry Cart; Pastry Tray; Pastry Display | 31 |
| Farm — Sweetbread | Sweetbread; Sweetbread Basket; Sweetbread Crate; Sweetbread Cart; Sweetbread Tray; Sweetbread Display | 23 |
| Plantation — Sugarcane | Sugarcane; Cane Bundle; Cane Bale; Cane Wagon; Cane Load; Cane Train | 1 |
| Plantation — Sugar | Sugar; Sugar Bag; Sugar Sack; Sugar Crate; Sugar Pallet; Sugar Shipment | 3 |
| Plantation — Syrup | Syrup Jar; Syrup Pair; Syrup Case; Syrup Barrel; Syrup Vat; Syrup Tank | 8 |
| Plantation — Candy | Candy; Candy Bag; Candy Box; Candy Carton; Candy Tray; Candy Display | 19 |
| Plantation — Caramel | Caramel Piece; Caramel Bag; Caramel Box; Caramel Crate; Caramel Tray; Caramel Display | 42 |
| Mine metal — Iron ore | Iron Ore; Ore Stack; Ore Cart; Ore Wagon; Ore Pallet; Ore Train | 1 |
| Mine metal — Iron ingot | Iron Ingot; Ingot Pair; Ingot Crate; Ingot Pallet; Ingot Load; Ingot Shipment | 3 |
| Mine metal — Steel | Steel Bar; Steel Bundle; Steel Crate; Steel Load; Steel Pallet; Steel Shipment | 7 |
| Mine metal — Metal part | Metal Part; Parts Box; Parts Crate; Parts Pallet; Parts Rack; Parts Shipment | 18 |
| Mine metal — Machine | Machine; Machine Kit; Machine Crate; Machine Shipment; Machine Line; Machine Plant | 41 |
| Mine fuel — Coal | Coal Lump; Coal Stack; Coal Sack; Coal Cart; Coal Wagon; Coal Train | 1 |
| Mine fuel — Coke | Coke Lump; Coke Stack; Coke Sack; Coke Cart; Coke Wagon; Coke Train | 3 |
| Mine fuel — Fuel briquette | Fuel Briquette; Briquette Pack; Fuel Crate; Fuel Cart; Fuel Pallet; Fuel Shipment | 8 |
| Mine fuel — Industrial fuel | Industrial Fuel; Fuel Drum; Fuel Shipment; Fuel Train; Fuel Tank; Fuel Depot | 19 |
| Mine fuel — Battery | Battery; Battery Pack; Battery Crate; Power Bank; Battery Rack; Power Station | 42 |
| Currency | Coin; Coin Stack; Coin Purse; Coin Bag; Coin Chest; Coin Vault | 1 |
| Gems | Diamond; Diamond Pair; Diamond Cluster; Diamond Crate; Diamond Chest; Diamond Vault | 8 |

### Craft recipes

| Recipe | Size behavior |
|---|---|
| Grain + Grain → Flour | Same size in, same size out |
| Flour + Flour → Bread | Same size in, same size out |
| Flour + Sugar + Syrup → Cake | Three-way, same size in/out |
| Cake + Syrup → Pastry | Same size in/out |
| Bread + Sugar + Syrup → Sweetbread | Three-way, same size in/out |
| Sugarcane + Sugarcane → Sugar | Same size in/out |
| Sugar + Sugar → Syrup | Same size in/out |
| Syrup + Syrup → Candy | Same size in/out |
| Candy + Candy → Caramel | Same size in/out |
| Iron Ore + Iron Ore → Iron Ingot | Same size in/out |
| Iron Ingot + Coal → Steel | Cross-line, same size in/out |
| Steel + Steel → Metal Part | Same size in/out |
| Metal Part + Metal Part → Machine | Same size in/out |
| Coal + Coal → Coke | Same size in/out |
| Coke + Coke → Fuel Briquette | Same size in/out |
| Fuel Briquette + Fuel Briquette → Industrial Fuel | Same size in/out |
| Industrial Fuel + Industrial Fuel → Battery | Same size in/out |

Mine output remains Iron Ore, Coal, or Diamond at weights 50:49:1. Diamond is the one gem item and can bundle through its six named size forms; it remains outside the currency line.

## Approved technology direction

The approved stack uses pnpm, Expo, React Native, React, TypeScript, Expo Router, React Native Paper, Zustand, and Expo SQLite. The prototype implementation is present; its source-confirmed behavior and verification limits are in [gameflow.md](gameflow.md), and verified commands are in [PROJECT_INFO.md](PROJECT_INFO.md).

The prototype's local save contains the coin balance and full board in one current-shape SQLite row. Committed board/balance changes are queued for writing; startup loads the row before gameplay. A malformed or incompatible row blocks gameplay and can be explicitly reset to the initial board and zero balance. This is an early-development save with no versioning, migration, legacy fallback, or compatibility layer. Device behavior is not verified, and write failures are not consistently surfaced on the board screen; see [gameflow.md](gameflow.md).

Cloud/backend services and accounts are deferred, as are web and iOS releases. This does not decide the remaining release target or packaging approach. The earlier PixiJS proposal is not part of the approved stack.

## Code ownership boundaries

These boundaries describe the current intended ownership split. The existing module inventory and source-confirmed behavior are documented in [PROJECT_INFO.md](PROJECT_INFO.md) and [gameflow.md](gameflow.md).

- **Domain:** Keep game rules and operations deterministic, typed, named, and testable independently of React Native and persistence. Domain operations do not access persistence.
- **Presentation:** React Native UI, Expo Router, and React Native Paper present state and translate user actions into commands; UI does not implement business logic.
- **Runtime state:** Keep Zustand state and coordination separate from UI, domain operations, and persistence adapters.
- **Persistence:** Isolate Expo SQLite storage in adapters separate from UI, state, and domain rules.
- **File responsibilities:** `*Rules.ts`, `*Constants.ts`, and `*Types.ts` do not contain executable business logic, UI, or persistence. Put code-owned domain catalogues, balance values, and deterministic game configuration in that domain's named `*Constants.ts` module; keep technical implementation details local to their owning module.
- **Public module surfaces:** As public surfaces are established, use `game/core/index.ts`, `game/index.ts`, and `ui/index.ts`; prefer wildcard re-exports, retaining internal leaf imports when a barrel would create a dependency cycle.
- **Verification:** Keep domain rules independently testable where practical. Current focused tests use Node's built-in `node:test` runner; see [PROJECT_INFO.md](PROJECT_INFO.md) for the command and observed result.

## Open questions

Resolve questions deliberately before treating a proposal as product behavior. Prototype decisions above do not settle the broader game.

### Board and merge rules

- Beyond the current three spawners and five merge levels, what further production progression, costs, or limits should the game use?
- For the broader game, can the board change shape or size, and how should a large board remain operable on a phone?
- What further interaction affordances or cancellation behavior should be added beyond the current tap, drag, selection, and reduced-motion feedback?
- Beyond the approved recipes, should future multi-item recipes allow non-adjacent ingredients, unequal sizes, or alternate result choices?
- What progression, if any, follows the current six size levels and tier-5 catalogue, beyond the prototype rule that Size-6 items cannot bundle further?

### Product loop and progression

- What does the player work toward beyond the prototype, and what are the core session loop and stopping points?
- Beyond current farm, plantation, and mine production, how should future item lines enter the game and how should production pacing change?
- Beyond the prototype's wall-clock spawner recharge, is any other time-based or offline progression intended?
- What onboarding or help is needed, and how can it be skipped or revisited?

### Mobile experience and visuals

- Which platform(s), device classes, orientation(s), and packaging approach are intended?
- Beyond prototype reduced-motion support, what accessibility behavior is needed for touch, text scaling, assistive technology, and color-independent cues?
- Beyond the current warm bakery art, bundled action sounds, and prototype animations, what visual, audio, and feedback direction should later versions use?
- What are the provenance, license, permissions, and attribution requirements for every reference and shipped asset?

### Data and delivery

- How should future save-shape changes and recovery be handled, and how should write failures be surfaced consistently, while retaining the current early-development no-migration policy?
- What data, if any, may leave the device, and what privacy/retention rules apply?
- Is a backend needed in the future? Backend services remain deferred unless explicitly approved.
- What acceptance criteria, automated checks, and device checks will demonstrate the chosen behavior?
