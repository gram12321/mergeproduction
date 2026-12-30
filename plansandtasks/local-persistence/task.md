# Local balance and board persistence

- **Scope:** Persist and restore only the current balance and board using Expo SQLite; no versions, migrations, backend, or transient UI state.
- **Architecture review:** Complete — store owns runtime state; SQLite adapter remains separate.
- **Implementation:** Complete — validated Expo SQLite adapter, load-before-gameplay startup, ordered writes for committed balance/board changes, and no transient UI state in the save.
- **Verification:** Passed `node --test tests\\board.test.mjs` (21 tests), `pnpm exec tsc --noEmit`, and `git diff --check`.
- **Limitations:** Native-device SQLite behavior is unverified. Read failures block startup with a message; write failures are tracked in store state but are not yet presented in the UI. No retry/reset UI exists.
- **Integration:** Updated product decision and source-confirmed implementation notes in `docs/WorkingDocs/design.md` and `docs/WorkingDocs/gameflow.md`.
