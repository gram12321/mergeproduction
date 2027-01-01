# Visual Design and Asset Guidance

> **Authority:** This page is supplemental visual and asset-provenance guidance, not a second product-decision record. The current warm bakery prototype direction is owned by [design.md](design.md); implemented asset use is in source and [gameflow.md](gameflow.md).

## Current prototype inventory

- [`ui/art/catalog/`](../../ui/art/catalog/) contains size-specific item artwork, organized by farm, plantation, metal, fuel, currency, and gems. [`ItemArt.tsx`](../../ui/ItemArt.tsx) maps each item type to six size images; update that explicit mapping when catalogue assets change.
- [`ui/art/`](../../ui/art/) also contains the farm, plantation, and mine spawner sprites, the bakery window and painted-counter backgrounds, a sell icon, and the purse artwork used for the shop control. The purse image is not a board item in the current item catalogue.
- [`assets/sounds/`](../../assets/sounds/) contains the seven bundled prototype action effects. Playback and action mapping are implemented in [`useBoardSounds.ts`](../../ui/useBoardSounds.ts).
- Several catalog folders include PowerShell artwork-generation scripts. Not every asset has a checked-in authoring source or a complete provenance record. These assets are prototype content, not a release-cleared asset pack; verify the origin, permissions, and required credits before distribution.
- Device-size, text-scaling, accessibility, and performance review have not been recorded on a native target. A local browser preview is not a substitute for that review.

## Prototype art direction

The prototype uses a warm bakery counter, a teal painted background, a quiet biscuit-colored checkerboard, and illustrated item silhouettes. The current board and palette are visible in [`BakeryBoard.tsx`](../../ui/BakeryBoard.tsx); this is implementation evidence, not a specification for future screens.

Keep the item readable by silhouette and distinctive details rather than hue alone. Check the six sizes at actual small display size and against both tile colors. Keep foreground action cues distinct from artwork. Reduced-motion mode must still communicate state changes and action feedback.

The prototype should remain responsive at narrow mobile widths. The broader product's platform, packaging, orientation, board navigation, text-scaling target, and visual/performance budgets remain open in [design.md](design.md). Do not choose a gesture, renderer, or release target from this guide.

## Adding or revising prototype artwork

1. Confirm the item type and size in [`itemConstants.ts`](../../game/core/itemConstants.ts); artwork does not define game rules.
2. Create a readable silhouette on a transparent square and preview all sizes at the intended board scale, on both tile colors, and in grayscale.
3. Keep the stable type/size mapping in [`ItemArt.tsx`](../../ui/ItemArt.tsx) explicit. Verify that every mapped path exists and that every supported type has six entries.
4. Preserve any reproducible source or generator where appropriate. Record the asset's origin and permissions; do not treat an image in the repository, a reference screenshot, or an AI-generated label as a license.
5. Recheck responsive layout, accessibility, reduced-motion feedback, and loading behavior after changing assets. Record native-device evidence separately from browser checks.

## Asset provenance and release gate

Keep a record for each proposed or shipped asset, including:

| Field | Record |
|---|---|
| Asset ID and purpose | Stable item/UI/background/effect identifier and use. |
| Source and creator/rightsholder | Origin file or URL, creator, and rights holder/contact. |
| License or written grant | Exact license/version or permission evidence, including distribution and derivative-use terms. |
| Approval and credits | Review owner/date, status, required attribution, and where it appears. |
| Authoring and exports | Source format, generator, output dimensions/format, and mapping/build location. |
| Replacement/fallback | Rights-cleared replacement and steps to remove the asset from the app. |

**Shipping gate:** Do not distribute an asset unless its intended use is permitted, required credits are prepared, and designated product/art reviewers have approved it. Missing or ambiguous evidence means blocked pending review, replacement, or written permission.

## Fillable visual brief

- **Owner / status / date:** [Fill in]
- **Audience and intended feel:** [Fill in; current prototype is warm bakery]
- **Supported targets, orientation, and accessibility target:** [Open; decide before sign-off]
- **Palette and semantic roles:** [Fill in]
- **Perspective, tile geometry, and item scale:** [Fill in]
- **Silhouette and tier/size differentiation:** [Fill in; check grayscale and small sizes]
- **Motion and static/reduced-motion alternatives:** [Fill in]
- **Responsive layout and safe-area behavior:** [Fill in]
- **Asset provenance, license, attribution, and approval evidence:** [Link records]
- **Acceptance examples and target-device review:** [Fill in]

## References

- [Project decisions](design.md), [implementation evidence](gameflow.md), and [project inventory](PROJECT_INFO.md) are the local authorities.
- [2D Game Art](../../skills/best-practices/2d-game-art/SKILL.md) and [Merge Board UX](../../skills/best-practices/merge-board-ux/SKILL.md) are supplemental process guidance, not approved art or product decisions.