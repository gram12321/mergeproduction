# Spawner charge and recharge

- [x] Confirm product values: farm 8/30s, plantation 5/60s, mine 3/120s; continuous wall-clock recharge.
- [x] Add typed spawner charge state and deterministic recharge/spawn domain rules.
- [x] Wire store updates and visible charge/recharge feedback into the board.
- [x] Add focused tests and update design/gameflow evidence.
- [x] Verify `node --test tests\spawner-cooldown.test.mjs` (4/4), `node --experimental-specifier-resolution=node --test tests\board.test.mjs` (21/21), and `pnpm exec tsc --noEmit`.
- [x] Verify `git diff --check`.

## Follow-up: depleted spawner visual

- [x] Shade zero-charge spawners and add a rotating clock-hand overlay; respect reduced-motion settings.
- [x] Update source-confirmed UI documentation and verify TypeScript, four spawner tests, and 21 board tests.

## Follow-up: clockwise recharge shade

- [x] Replace the clock hand with a clockwise shade reveal tied to the next-charge deadline.
- [x] Keep charge counts and next-charge countdowns in the selected-spawner info box only.
- [x] Show the clockwise shade only while the spawner has zero available charges.
- [x] Verify TypeScript, tests, and diff checks.