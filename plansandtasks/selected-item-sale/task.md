# Selected item sale and balance

## Scope
Add a hardcoded value to each item, session balance starting at zero, and a sell button in the selected-item information panel. Selling removes the selected item, awards its value, and cannot sell a spawner or empty slot.

## Status
- [x] Inspect current item definitions, selection store, board panel, and tests.
- [x] Add item values and pure sale operation.
- [x] Wire sale and balance to store and selected-item panel.
- [x] Add focused sale tests and run typecheck/tests/diff check.

## Verification
- `pnpm exec tsc --noEmit` — passed.
- `node --test tests\board.test.mjs` — passed (16 tests).
- `git diff --check` — passed (Git emitted its normal LF-to-CRLF notices for modified TS/MJS files).

## Existing checkout context
Coin and Purse item identities/artwork are already present in the working tree. Preserve unrelated modifications and use the existing item kind `purseOfCoins` for Purse.
