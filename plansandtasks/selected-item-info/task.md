# Selected item information panel

## Scope
Add a compact panel directly below the board that reflects the selected entity and shows its display name, class, and supported purpose. Do not invent item uses not represented by current prototype rules.

## Status
- [x] Inspect current board, entity types, catalog, and project guidance.
- [x] Implement selected-entity information presentation in the board UI.
- [x] Verify TypeScript, focused board tests, and diff whitespace.

## Evidence and boundaries
- `ui/BakeryBoard.tsx` owns board presentation; `selected` is a board index.
- Entity identity is defined by `game/core/boardTypes.ts` and item/spawner definitions by `game/core/boardConstants.ts`.
- Existing unrelated working-tree changes must be preserved.

## Verification
- pnpm exec tsc --noEmit — passed.
- 
ode --test tests\board.test.mjs — passed (13 tests).
- git diff --check — passed (Git emitted its normal LF-to-CRLF notice for ui/BakeryBoard.tsx).
