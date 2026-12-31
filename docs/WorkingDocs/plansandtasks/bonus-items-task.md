# Bonus items task

- [x] Research project authorities and identify merge path (agent: merge-flow).
- [x] Add bonus-item definitions, weighted selection, and merge-triggered spawn with item modifiers.
- [x] Add focused tests and update Coin/Purse visuals and guidance.
- [x] Run focused tests, TypeScript check, and diff checks; all passed.
- [x] Expand bonus selection to every coin and diamond size with decreasing size weights and lower aggregate diamond weight.
- [x] Update product decision and focused tests to match the expanded bonus catalogue.
- [x] Verify with `node --test tests\board.test.mjs`, `pnpm exec tsc --noEmit`, and `git diff --check`.

## Decisions
- Base bonus chance: 1% per successful merge.
- Item bonus modifiers: flour +100% => 2%; bread +150% => 2.5%.
- Previous conditional bonus selection used configured weights Coin 4, Purse of coins 1 (80%/20%); this is superseded by the current expansion task.
