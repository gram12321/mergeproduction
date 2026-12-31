# In-game item icon wiring

- [x] Replace the generic item sprite lookup with size-aware catalog asset mappings for all item types; retain spawner icon rendering.
- [x] `pnpm exec tsc --noEmit` passed.
- [x] Static check found 141 referenced assets and no missing files; `git diff --check` passed (pre-existing line-ending warnings only).
