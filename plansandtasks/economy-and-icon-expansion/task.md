# Economy and item icon expansion

- [x] Read the current design authority, visual guidance, data model, renderer, package manifest, and worktree.
- [x] Resolve product choices: six shared sizes; currency as one six-size family; diamond bundles with named package sizes; common value multipliers; explicit chance formula; 80/20 Coin/Coin Stack bonus; icon per size.
- [x] Replace redundant recipe `profitPerUnit` metadata with actual output-minus-input profit calculations; define shared size-value scaling if approved.
- [x] Implement the revised currency and gem catalogues and update bonus reward outcomes.
- [x] Generate original item icons in one isolated workstream per item line; do not touch the active Blender asset versions or source paths.
- [x] Integrate line icon assets with size-aware mapping and a deliberate fallback.
- [x] Update product direction, visual/design guidance, and source-confirmed implementation notes.
- [x] Run focused tests, type-check, documentation/diff checks, asset dimensions/mapping validation, and local browser smoke test; record actual results.

## Verification

- `node --test tests\board.test.mjs tests\spawner-cooldown.test.mjs` — 36 passed after final shared-line chance corrections.
- `pnpm exec tsc --noEmit` — passed after final shared-size unit-label constant.
- `git diff --check` — passed.
- PowerShell/System.Drawing asset check — all 138 catalog PNGs are 320 × 320; all 138 are statically mapped by `ItemArt`.
- Local browser smoke check — reloaded `http://localhost:8081/`, spawned and selected a Grain, confirmed displayed size count, 0.50% bonus chance, bundle control, recipe profit, and sale value.
- Not run: native device/emulator check. Node's existing module-type warning remains.
