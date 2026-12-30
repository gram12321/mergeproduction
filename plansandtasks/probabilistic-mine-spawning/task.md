# Probabilistic mine spawning

- **Scope:** Add weighted spawn outcomes to spawner definitions, configure Mine for 50% iron / 50% coal, and integrate original coal prototype art.
- **Domain and tests:** Orchestrator â€” in progress; update `game/core/boardTypes.ts`, `boardConstants.ts`, `board.ts`, `tests/board.test.mjs`, and barrel exports only if needed.
- **Art and mapping:** Orchestrator â€” pending; create original transparent PNG following `docs/WorkingDocs/visual-design.md` and map it in `ui/ItemArt.tsx`.
- **Documentation:** Orchestrator â€” pending; update visual asset record and source-backed `docs/WorkingDocs/gameflow.md`.
- **Verification (2026-12-30):** `node --test tests\board.test.mjs` passed 13 tests; `pnpm exec tsc --noEmit` passed; `git diff --check` passed.
- **Status:** Implementation complete; no release or distribution approval implied for prototype art.