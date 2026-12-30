---
name: 2d-game-art
description: Guides work involving original 2D mobile-first merge-game art, including item inventories, merge tiers, board tiles, icons, sprites, atlases, and asset provenance.
---

# 2D Mobile Merge-Game Art

Make every game object recognizable at its real on-screen size, consistent across its uses, accessible without relying on color alone, and traceable to an approved source. Art direction and asset choices are not permission to change game rules or silently decide an unapproved aesthetic.

## Use this skill for

- Item inventories, merge chains, board tiles, item icons, sprites, visual states, and art handoff or runtime integration.
- Establishing a practical art brief, production checklist, manifest, and release-readiness gate.

Use the owning product/design documents for approved mechanics, terminology, theme, and platform decisions. Keep unspecified art direction explicitly open.

## Workflow

### 1. Establish a brief before making a set

Fill in the brief from the request and current design evidence. Mark undecided items `OPEN` and present a concise recommendation for material visual choices; do not turn an example, reference, or guess into an approval. Continue asset-independent preparation and any explicitly requested, clearly labeled prototype work.

Treat the colorful square-cell screenshot supplied with this task as inspiration only: it is neither a licensed asset source nor an approved aesthetic. Use only high-level observations if useful; do not copy its assets, recognizable artwork, protected work, or exact visual composition.

- Goal, audience, tone, and gameplay contexts where art appears:
- Theme, world, and visual motifs:
- Camera/projection and perspective: `OPEN`
- Board scale, item-to-cell relationship, and visible board density: `OPEN`
- Palette, value range, materials, outline, and detail level: `OPEN`
- Lighting direction, shadows, and rendering treatment: `OPEN`
- Merge-chain identity and how tiers visibly progress:
- Screen backgrounds, contrast, safe areas, and localized labels:
- Motion needs, triggers, and reduced-motion/static alternative:
- Supported devices/platforms and verified rendering/asset pipeline:
- Reference, allowed purpose, rights, and decisions still needing an owner:

Distinguish the icon's visible bounds from its touch target. UI owns hit areas and interaction feedback; artwork must not imply or encode hitbox size.

### 2. Inventory the art before producing it

Create a small, searchable catalogue of the board surfaces, item families, tiers, variants, and visual states actually required by the design. Reuse the game's canonical item names and chain order; do not infer merge mechanics from artwork. Record where each asset appears (board, inventory, reward, detail view, drag preview) and whether it is shared or intentionally redrawn for a different context.

Give each asset a stable semantic ID independent of filenames, atlas positions, or renderer APIs. Keep visual identity consistent across contexts while allowing deliberate, documented crops or detail changes.

### 3. Establish reusable visual rules

- Make each item identifiable by silhouette and characteristic construction/details. Tiers should retain a recognizable family motif while becoming distinguishable in monochrome; color may reinforce, never be the only tier cue.
- Review at actual board-cell and inventory-icon sizes, plus any larger detail or reward presentation. Remove detail that collapses at mobile size.
- Keep perspective, object proportions, light direction, shadow behavior, outline treatment, material rendering, and visual padding coherent across item families and tiers.
- Specify transparent-canvas and trim policy. Check visible alpha bounds, edge halos, clipped shadows, and contrast against the real light and dark surfaces where the art is used.
- Keep the board cell, item illustration, selection/drag state, status badge, and label as separable layers or UI where appropriate. Avoid baking dynamic text, localized labels, or interaction feedback into reusable item art.
- Check semantic clarity, contrast, and labels at representative board scales and supported mobile pixel densities. Do not rely on hue alone for meaning.

### 4. Produce a representative set, then expand

Prototype a small cross-section of item families and merge tiers. Review the full progression together before scaling production. Use a contact sheet or in-app mockup to compare silhouette, relative scale, detail density, and family consistency; do not approve from a zoomed-in source image alone.

For sprite sequences, document frame names/order, intended state or trigger, whether motion loops, and the static or reduced-motion alternative. Keep interaction cues and changing labels outside the sprite unless the design explicitly requires them.

Keep editable source art separate from exported or packed output. For a spritesheet/atlas, preserve a clear owner for packing and frame naming; map stable semantic IDs to named frames; record which source assets and rights records each frame represents. Group related assets by their real loading and lifetime needs. Do not invent atlas dimensions, packing rules, formats, or density variants before verifying the target pipeline.

### 5. Maintain an asset manifest and rights record

The manifest should contain, at minimum:

| Field | Record |
|---|---|
| Identity | Stable semantic asset ID; concept/name; family, tier, variant, or state |
| Use | Screen/context, intended display role, and relevant size/density metadata once verified |
| Mapping | Editable source path; export path or atlas/frame name; transparent-boundary or crop notes |
| Ownership | Art owner, current status (`placeholder`, `in progress`, `review`, `approved`, or `retired`), and provenance-record ID |

Keep a linked provenance record for each asset or clearly scoped asset batch:

- Creator and rights holder; origin (original, commissioned, or external); source URL/path and version/date.
- License or written permission, proof location, and allowed uses/limits relevant to the intended release.
- Attribution/notice requirements and whether edits or derivative works are permitted.
- Material changes made, reviewer, review date, approval status, and any restrictions.

An external asset is blocked from release until its license/permission and required notices are verified for the intended use. A screenshot or prototype bundle is not proof of permission. Mark placeholders visibly and in the manifest, assign an owner for replacement or explicit approval, and block release while an unapproved placeholder remains. Never copy recognizable artwork, protected work, supplied screenshot assets, or its exact visual composition.

### 6. Verify integration against the actual stack

Before selecting file formats, resolution targets, density suffixes, atlas tooling, or runtime APIs, verify the approved platform, installed renderer/library and version, bundling path, supported formats, device limits, and scale conventions. A mobile UI framework alone does not establish a game-specific asset pipeline.

Resolve renderer-neutral semantic IDs through a renderer-specific manifest or adapter. Keep file paths, atlas indexes, and renderer objects out of gameplay data. Confirm dependency/version behavior from the installed stack's documentation; do not assume PixiJS or transfer its APIs to another renderer.

Define loading and failure behavior for critical and optional art. Verify that repeated use follows the intended cache path, asset lifetimes/unloading do not invalidate visible screens, and a missing file or frame yields a deliberate visible fallback/error rather than a blank or misleading item. Keep fallback art visibly marked as non-final.

## Focused review and release gate

Review the whole item chain in context at representative board scales and supported mobile densities. Check silhouette at actual icon size and in monochrome; contrast on applicable backgrounds; transparent edges; visual/touch-size separation; safe areas and localized labels; and a static alternative when reduced motion is enabled. Exercise loading, missing-asset, and fallback states on the target device or emulator where available.

Before release, confirm every referenced asset/frame exists and is mapped, manifest ownership and provenance are complete, external rights and notices are cleared, and no placeholder remains without explicit approval. Report device checks only when actually performed; a mockup or successful asset import is not device or release approval.

## Provenance and references

- Pattern inspiration only: the requester-supplied research on private `gram12321/visualidle@ebf491817c6c0f8c6a753f76d0b661c23b38c521`, specifically `docs/WorkingDocs/icon-guide.md` and `src/assets/BuildingAssetUrls.ts`, for actual-size readability, coherent UI/world representations, semantic asset mapping, and provenance. Do not reproduce its source code or art; its prototype art is not a reusable asset source.
- General lifecycle/checklist inspiration only: local ClickerChess working notes and skills. Their Three.js/Blender workflows are not evidence of a 2D pipeline and are not adopted here.
- Renderer-specific reference, only if PixiJS is actually selected: [Official PixiJS v8 Assets guide](https://pixijs.com/8.x/guides/components/assets) covers asset aliases, supported asset types, loading, bundles, caching, and failure options. Verify the installed version and use its current official documentation; this link does not approve PixiJS or prescribe a format.
