# Random spawn tile selection

- [x] Inspect product authority and trace spawner/bonus spawn paths.
- [x] Select uniformly from currently empty tiles in both spawn paths, using injected randomness.
- [x] Add focused tests for non-first empty selection, occupied-tile exclusion, and full-board behavior.
- [x] Update source-confirmed gameplay documentation and run focused verification: `node --test tests\\board.test.mjs`, `pnpm exec tsc --noEmit`, and `git diff --check` all passed.
