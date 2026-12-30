# Bonus items task

- [x] Research project authorities and identify merge path (agent: merge-flow).
- [x] Add bonus-item definitions, weighted selection, and merge-triggered spawn with item modifiers.
- [x] Add focused tests and update Coin/Purse visuals and guidance.
- [x] Run focused tests, TypeScript check, and diff checks; all passed.

## Decisions
- Base bonus chance: 1% per successful merge.
- Item bonus modifiers: flour +100% => 2%; bread +150% => 2.5%.
- Conditional bonus selection uses configured weights Coin 4, Purse of coins 1 (80%/20%).
