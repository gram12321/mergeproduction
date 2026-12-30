# Localhost admin dashboard

- [x] Confirm current architecture and localhost integration choice.
- [x] Add a loopback-only browser admin route sharing the game store.
- [x] Add validated coin adjustment action and focused test.
- [x] Add a small game-header admin button shown only on localhost/loopback web origins and a dashboard button returning to the game.
- [x] `pnpm exec tsc --noEmit` passed after parallel persistence integration.
- [x] `git diff --check` passed (Git emitted line-ending normalization warnings).
- [x] Later focused run `node --test tests\board.test.mjs tests\spawner-cooldown.test.mjs`: 25 passed (probabilistic merge test passed on rerun).
- [x] Added explicit malformed-save recovery/reset in `app/_layout.tsx` and `game/persistence/localSave.ts`; reset replaces data with the initial board and zero balance.
- [x] Updated source-confirmed recovery behavior in `docs/WorkingDocs/gameflow.md`.


- [x] Replaced full-page admin/game navigation with Expo Router navigation; browser preview reached the dashboard from the game without a startup error. The underlying error on a full reload or direct dashboard entry is not yet diagnosed.
- [x] TypeScript passed after the navigation change.
- [ ] Verify admin save and return/reload behavior; browser automation became unavailable because the shared browser profile was in use.

Scope: local browser development only. No remote admin service or production web release.