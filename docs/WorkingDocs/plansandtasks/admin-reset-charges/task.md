# Admin reset all charges

- [x] Confirm project authority: prototype spawner charge capacities and recharge are approved; current status is documented in `docs/WorkingDocs/gameflow.md`.
- [x] Trace existing localhost admin flow, charge state, and focused tests (read-only exploration).
- [x] Implement an admin action that resets all spawners to full charge using existing runtime/persistence boundaries.
- [x] Add focused coverage and run the narrowest applicable test/type checks.
- [x] Update source-confirmed implementation evidence and record actual verification.

Verification: `node --test tests\\board.test.mjs` passed (22 tests); `pnpm exec tsc --noEmit` passed; `git diff --check` passed (Git emitted existing line-ending notices).

Scope: reset each existing spawner's available charges and recharge timing; do not alter unrelated board/economy state. Do not commit.