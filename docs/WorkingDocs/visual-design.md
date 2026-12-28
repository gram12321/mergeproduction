# Visual Design and Asset Brief

> **Status:** Working template and research-informed guidance—not an approved art direction, implementation plan, or claim of shipped assets. Fill in proposals as proposals; move accepted product choices to [design.md](design.md), the authority for approved choices.

## Scope and known boundaries

Known direction: a mobile-first 2D merge game; each tile holds at most one item; two or more identical items produce an item of a higher tier. A 20 × 20 board is an example only. Palette, perspective, tile size, progression identities, UI style, accessibility target, supported packaging/device set, and visual budgets remain open.

The proposed React, PixiJS, TypeScript, Zustand, and local-device persistence stack is not installed or implemented. No art, gameplay, application code, or tests are implemented; no assets are shipped. This brief does not authorize copying, tracing, recoloring, or shipping any reference image or asset.

## Fillable art and presentation brief

- **Brief owner / status / date:** [Fill in]
- **Decision owners and review:** Product owner [name/date]; art owner [name/date]; accessibility and rights reviewers [name/date]. Record accepted product decisions in [design.md](design.md).
- **Audience and intended feel:** [Fill in; proposal only]
- **Supported packaging, devices, orientation, and accessibility target:** [Open; decide before sign-off]
- **Palette and semantic color roles:** [Open; include background, board, item, selection, warning, and text roles]
- **Perspective, camera, tile geometry, and tile size:** [Open]
- **Item silhouettes and visual language:** [Open]
- **Tier identity:** [Open; distinguish tiers with more than hue—consider silhouette, shape, markings, pattern, outline, or readable labels. Check at small display sizes and in grayscale.]
- **Lighting, shading, depth cues, and texture:** [Open]
- **Motion and feedback language:** [Open; define a reduced-motion alternative that preserves state and action feedback]
- **Screen layout and hierarchy:** [Open; account for board, controls, status, and safe areas on narrow phones]
- **Scaling and export approach:** [Open; identify source format, device scaling behavior, and supported asset formats]
- **Visual/performance budgets:** [Open; decide only after target devices and packaging are selected, then validate by profiling]
- **Acceptance examples and review evidence:** [Fill in; identify target device, scenario, and owner]

### Board and mobile legibility

Prototype the board at narrow-phone widths and with the intended text scaling before settling layout or item detail. Keep item identity, tier, selection, and actionable states readable without relying on color alone. Check that controls and board content remain distinguishable, tappable, and unobscured by device insets.

**Large-board navigation is open.** Evaluate alternatives such as pan/scroll, pinch or stepped zoom, an overview with a focused detail view, or region navigation. These are options to compare, not selected gestures or requirements. The example board size does not imply a fixed viewport, tile size, or zoom model.

### Mobile review checklist

- Check narrow screens, supported orientations, safe-area/inset behavior, and reachability on the eventual device set.
- Check text and item readability at intended and enlarged text settings; evaluate contrast and ensure meaning is not conveyed by color alone.
- Check selection, tier, merge feedback, and error/disabled states in context, including a dense board.
- Check touch interaction, keyboard/assistive input where applicable, accessible names and reading order, and any chosen accessibility target.
- Check reduced-motion behavior: provide a static or minimized-motion alternative without hiding state changes or essential feedback.
- Record device, OS/runtime, build, renderer version, scenario, and profiler evidence. Accessibility and performance acceptance criteria remain to be decided.

## Rendering and implementation guidance

Keep merge rules and authoritative game state independent of the renderer. If PixiJS is selected, use it to present state and translate input into game commands; do not make display objects the authority for merge eligibility or outcomes. Keep asset identity/mapping separate from scene construction.

PixiJS is only a proposed renderer. Select and pin a version before relying on its APIs, and use documentation for that exact version; the linked v8 pages are version-scoped references, not a project version decision. Recheck event/input, resize, asset loading/unloading, and renderer behavior when the version or target changes. Profile representative board and asset-loading scenarios on actual supported devices before setting budgets; record reproducible device/build evidence rather than assuming a desktop preview proves mobile performance.

## Asset handoff and rights record

Create one record per proposed or used asset. Keep the original source and evidence; a reference image or a public download page alone does not establish permission.

| Field | Record |
|---|---|
| Asset ID and purpose | [Stable ID; item, UI, background, effect, or other role] |
| Source and creator/rightsholder | [Origin URL or source-file location; creator; rights holder/contact] |
| Specific license and permitted use | [Exact license/grant and version or written-permission link; allowed distribution, commercial use, edits/derivatives, attribution, and restrictions] |
| Status and approvals | [Proposed / in progress / rights review / approved / blocked / retired; owner and approval date] |
| Credits | [Required wording and where it will appear; or “none required” with evidence] |
| Source resolution and exports | [Authoring dimensions, format, transparency/color handling, exported variants, and intended display/scaling behavior] |
| Atlas and mapping lifecycle | [Source-to-export steps, atlas/build manifest, regeneration owner/process, stable asset ID, typed mapping, and replacement/removal steps] |
| Fallback | [Rights-cleared or generated fallback that preserves the asset’s meaning; never silently substitute unlicensed art] |

**Shipping gate:** Do not package, publish, or distribute an asset unless its specific rights and permitted uses—including derivative changes and the intended distribution—are documented, required credits are ready, and the designated rights and product/art owners have approved it. Missing, ambiguous, or unverified rights mean **blocked**: replace the asset or obtain written permission. A screenshot, repository visibility, or “free” label is not a license.

## Reference notes and sources

These are research examples, not MergeProduction requirements or asset licenses.

- [VisualIdle, reviewed source snapshot](https://github.com/gram12321/visualidle/tree/ebf491817c6c0f8c6a753f76d0b661c23b38c521): its icon guidance and typed asset mapping are process inspirations only. Its copied CivIdle art is private-prototype-only and must not be reused.
- [ClickerChess repository](https://github.com/gram12321/clickerchess) (reviewed local checkout revision: `c399b5e3ba58f74cf95832fc99387d68fd6f1e8a`): its 3D assets and 3D production workflow are not adopted.
- Local context: [project overview](../../readme.md), [design authority](design.md), [design brief template](reboot-design-brief.md), and [implementation status](gameflow.md).
- Proposed companion guidance (does not choose art direction): [2D game art](../../skills/best-practices/2d-game-art/SKILL.md), [Pixi 2D](../../skills/best-practices/pixi-2d/SKILL.md), and [merge-board UX](../../skills/best-practices/merge-board-ux/SKILL.md).
- Official, version-scoped rendering references: [PixiJS v8 events](https://pixijs.com/8.x/guides/components/events), [assets](https://pixijs.com/8.x/guides/components/assets), and [performance tips](https://pixijs.com/8.x/guides/concepts/performance-tips).
- Accessibility references, not a selected conformance target: W3C WAI guidance on [contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) and [use of color](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html).
