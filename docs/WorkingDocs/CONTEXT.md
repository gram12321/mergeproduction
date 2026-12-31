# Shared Context

This glossary records agreed terms only; it does not decide mechanics. [design.md](design.md) owns product direction and open questions, [gameflow.md](gameflow.md) owns source-confirmed behavior, and [the design-brief template](reboot-design-brief.md) is a place to develop proposals.

| Term | Agreed meaning | Still unknown |
|---|---|---|
| MergeProduction | A new mobile-first 2D merge game. | Platform and packaging. |
| Working space / board | A tiled space where gameplay takes place. A 20×20 board is an example only. | Shape, size, and phone presentation. |
| Tile | A position in the tiled working space that may be empty or hold one item at most. | How and when occupancy changes, including merge outcomes. |
| Item | The object held by a tile. | Item identity, properties, and catalogue. |
| Identical items | Items that qualify together for a merge. | The identity/equality rule. |
| Merge | Two or more identical items can become an item of a higher tier. | Input gesture, group/adjacency rule, consumption, result location, and feedback. |
| Craft tier | An item's place in its transformation/progression line; craft recipes create a result at a higher tier. | The catalogue and recipe tree are owned by [design.md](design.md). |
| Size level | How much of the same item is bundled into one board item; the current model uses levels representing 1, 2, 4, 8, 16, and 32 base units. | Product-specific item names and values are owned by [design.md](design.md). |
| Mobile-first | Mobile use is the design priority. | Target platform, packaging, orientation, and layout behavior. |
| Inspiration screenshot | A user-provided colorful, dense square-tile board image used for inspiration only. | Final art direction and any rights to reuse its art. |

Do not add proposed values or assumptions here as established terminology.
