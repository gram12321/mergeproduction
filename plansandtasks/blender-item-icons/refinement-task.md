# Refining Blender item icons

- [x] Review the user-provided board crop and compare original item sprites with the first Blender pass.
- [x] Refine grain, flour, and bread silhouettes, surface detail, contrast, warmth, and tile-scale composition in Blender while retaining all originals and earlier Blender renders.
- [x] Export centered 320 × 320 RGBA replacements and preserve the editable Blender source.
- [x] Review the new sprites side-by-side at tile size against original sprites and check alpha bounds.
- [x] Run TypeScript, focused board tests, and `git diff --check`; inspect only in-scope changes relative to the existing dirty worktree.

The first Blender pass was visibly under-centered and too plain at tile scale. The revised render uses a wider, warmer wheat sheaf and terracotta tie, a softened linen flour sack with a blue wheat badge, a fuller golden scored loaf, clean transparent margins, and camera framing centered by alpha-visible object bounds. The original `grain.png`, `flour.png`, and `bread.png` are preserved and remain available for the board header where already used. Earlier Blender renders are archived in `ui/art/sources/revision-1/`; the editable current scene is `ui/art/sources/farm-item-icons.blend`.

Verification: each active Blender PNG is 320 × 320 RGBA; alpha-threshold-128 visible bounds are centered within 2 px of canvas center; the set was compared with the original sprites at 72 × 72 over both prototype tile colors. Automated checks: `node --test tests\\board.test.mjs`, `pnpm exec tsc --noEmit`, and `git diff --check`.

This is a Blender-rendered prototype treatment, not a fully painted match to the original sprites. Formal distribution approval remains pending.
