# Shared Context

This glossary keeps vocabulary consistent without duplicating product rules. [design.md](design.md) owns current prototype decisions and open product questions; [gameflow.md](gameflow.md) owns source-confirmed behavior and limitations.

| Term | Meaning in this project |
|---|---|
| Board / tile | The prototype board is a fixed row-major array of 20 slots (4 columns × 5 rows). A slot is empty or contains one entity. Broader board sizing remains a product question in [design.md](design.md). |
| Entity | Either an item or a spawner; the TypeScript model is in [`boardTypes.ts`](../../game/core/boardTypes.ts). |
| Item type | The catalogue identity, such as `grain`, `syrup`, or `diamond`; its definition supplies a craft level, line, six display names, and a base value. |
| Craft tier / `level` | An item's position in its recipe line. It is not its size. Spawners also have a `level`, which selects that spawner's tier definition. |
| Size level / `sizeLevel` | One of six sizes for an item type. The unit counts and value multipliers are owned by [design.md](design.md) and implemented in `game/core/gameConstants.ts`. |
| Craft | The default merge mode. A configured recipe consumes its inputs and creates its result at the same size. Some recipes require an additional configured ingredient adjacent to the destination. |
| Bundle | An explicit alternate merge mode that consumes two identical item types at the same size and produces the next size; Size 6 cannot be bundled further. |
| Spawner | A farm, plantation, or mine that can produce items while it has a charge and an empty destination is available. Spawner levels affect capacity, recharge, and weighted item selection. |
| Recharge deadline | A wall-clock timestamp stored on a charged spawner when recharge is underway. The app computes elapsed charge recovery from the timestamp when it evaluates that spawner. |
| Bonus item | A coin or diamond item selected from the configured size-weighted bonus table after a successful craft or bundle roll. |
| Local save | The current SQLite save stores coin balance and serialized board data. Selection, feedback, and sound cues are runtime state, not save fields. See [gameflow.md](gameflow.md) for validation limitations. |
| Inspiration image | A reference for visual exploration only; it does not grant rights to reproduce or ship the image or its artwork. |

Use the source-of-truth owners for exact values and behavior; do not restate a proposal or a historical implementation as current terminology.
