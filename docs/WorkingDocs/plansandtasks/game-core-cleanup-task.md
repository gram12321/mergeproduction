# Game Core Cleanup

- [x] Research current board code, callers, design, and commands. Agent delegation was attempted but unavailable due to quota.
- [x] Split spawner operations out of `game/core/board.ts` into `game/core/spawners.ts` and retain public exports.
- [x] Split `boardConstants.ts` by ownership into item, spawner, and game constants; update imports/barrels.
- [x] Confirm getter usage and remove only genuinely unused getters.
- [x] Run focused board tests, TypeScript check, and diff checks; record outcomes. Board tests: 32/34 pass; two existing assertions compare exported spawner definitions without the `levels` field although the current definitions include it. TypeScript check and `git diff --check` pass.

## Findings

All four getters are currently used by UI and/or domain logic/tests. They provide distinct display, valuation, profit, and chance calculations and should remain. Spawner behavior should be extracted; board dimensions and shared size progression belong in game constants, item catalogue/recipes/bonus tuning in item constants, and spawner prices/tiers/definitions in spawner constants.
