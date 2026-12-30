# Blender-rendered farm item icons

- [x] Inspect approved visual guidance, current typed item-art mapping, existing art usage, and local verification commands.
- [x] Export three original Blender-rendered farm-item icons as 320 × 320 transparent PNGs under distinct filenames; preserve existing icons.
- [x] Map the board/recipe item renderer to the new Blender icons without changing gameplay or unrelated bakery decoration.
- [x] Record asset origin and prototype status in the visual-art guidance and implementation status.
- [x] Run focused tests, TypeScript checking, and `git diff --check`; review only this task's changed paths against the pre-existing working tree.

Verification: `node --test tests\\board.test.mjs` passed 26 tests; `pnpm exec tsc --noEmit` passed; `git diff --check` passed. Each new PNG is 320 × 320 RGBA and was reviewed at a downscaled 56 × 56 within both prototype tile colors. The running localhost prototype was inspected but its saved board was not changed to force item art onscreen. No native device/emulator check was run.

Scope: grain, flour, and bread item sprites. The existing `ui/art/grain.png`, `flour.png`, and `bread.png` must not be overwritten. No dependency or renderer changes.
