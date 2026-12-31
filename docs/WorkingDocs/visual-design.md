# Visual Design and Asset Brief

> **Status:** Supplemental visual guidance and working template. Approved prototype choices are recorded in [design.md](design.md); this brief is not an implementation claim or approval of shipped assets.

## Scope and known boundaries

The approved prototype uses a warm bakery art direction, with grain, flour, and bread as its item identities; see [design.md](design.md#approved-prototype-decisions) for the decisions and board scope. Communicate the items with distinctive, readable silhouettes and markings, not color alone. Reduced-motion presentation must preserve essential state and action feedback. Detailed palette, perspective, tile size, UI style, accessibility target, supported packaging/device set, and visual budgets remain open.

The approved mobile stack is recorded in [design.md](design.md). The provisional welcome screen is not implemented gameplay; no final game assets are shipped. This brief does not authorize copying, tracing, recoloring, or shipping any reference image or asset.

## Prototype artwork

The original grain, flour, and bread 320 × 320 transparent PNGs in [`ui/art`](../../ui/art/) were drawn programmatically for this prototype on 2026-12-30 and remain in place. The board and recipe item renderer now selects the separate Blender-rendered alternatives [`grain-blender.png`](../../ui/art/grain-blender.png), [`flour-blender.png`](../../ui/art/flour-blender.png), and [`bread-blender.png`](../../ui/art/bread-blender.png). The current set uses warmer ochre/tan tones, recognizable tie/patch/scoring details, and centered square framing; its editable scene is [`farm-item-icons.blend`](../../ui/art/sources/farm-item-icons.blend). The initial Blender preview is kept separately under [`revision-1`](../../ui/art/sources/revision-1/). The Blender alternatives were procedurally modeled and rendered as original 320 × 320 sRGB RGBA prototype artwork in Blender 5.3.1. The retained original grain and bread images continue to be used in the bakery header decoration. No external artwork or pixels from the reference were used. Both icon sets are for prototype review; distribution approval is pending under the shipping gate below. The farm spawner icon was generated for this prototype on 2026-12-30 and is stored alongside them. The plantation, sugarcane, mine, and iron PNGs were also generated as original prototype artwork on 2026-12-30 and exported at 320 × 320 with transparency.

The [bakery window](../../ui/art/bakery-window.png) and [painted counter](../../ui/art/painted-counter.png) are original programmatically drawn prototype backgrounds. Keep the window behind the top bar and the wood grain outside the tiles so neither competes with the items.

## Generated catalogue item icons

One transparent 320 × 320 PNG is mapped for each of the 23 item identities at each of the six size levels (138 static PNGs total) under [`ui/art/catalog`](../../ui/art/catalog/). The farm, plantation, metal, fuel, currency, and gem folders each contain a PowerShell/System.Drawing generator script. The Size-1 grain, flour, bread, cake, sugarcane, iron ore, coal, coin, and diamond illustrations reuse the corresponding existing icon (cake was resampled to the catalog's 320 × 320 export size); other variants are original simplified prototype drawings. The artwork is a fast placeholder set, not a final visual polish pass. Review readability and family consistency at actual board size before treating it as finished art. No external sources were used. Individual export-rights review and approval for distribution are not recorded; the assets remain prototype-only pending the shipping gate below.

## Theme and style: the little bakery

The board should feel like a bakery counter with little objects you can pick up, not a grid of buttons. Use a quiet, gapless checkerboard of square tiles and a thin wood-toned rim. Leave empty squares unmarked. Put most of the contrast, color, and detail into the items so players can scan a crowded board without reading labels.

| Role | Prototype color |
|---|---|
| Counter background | Painted teal `#37736B` with subtle wood grain |
| Light / dark tiles | Biscuit `#E4D2C2` / toasted biscuit `#D2BAAA` |
| Board rim | Warm wood `#AD7953` |
| Heading / accent | Deep green `#243F34` / terracotta `#B35135` |

Use illustrated 2D objects with rounded, slightly exaggerated proportions and enough visible top surface to suggest depth. Light them from the upper left. Use warm brown edges and soft contact shadows rather than heavy black outlines. Keep each object recognizable by shape and one or two bold details; don't distinguish tiers by recoloring the same silhouette. Draw drop cues separately from the art: move the full-color sprite instead of laying a translucent duplicate over the destination. Keep the target outline and symbols legible without animation.

## How to create a board item icon

1. **Start with the silhouette.** Sketch one object on a transparent square. Make it readable in solid black before shading. Match the visual scale of the existing sprites: as a starting point, fill about 80–90% of the canvas along the object's longest axis, leaving room for the shadow. Center by eye; don't stretch a wide object to match a tall one.
2. **Block in color and volume.** Use two or three large value areas: a light-facing plane, a midtone body, and a darker lower-right side. Add a narrow warm edge where the object needs separation from the board. Keep the perspective slightly elevated rather than straight overhead or strictly isometric.
3. **Add one identifying detail.** Use a few large strokes or shapes that will survive downscaling. Add small highlights only where they describe the material, such as a golden shine on crust or a soft fold in cloth. Avoid text, photo textures, decorative frames, and tiny details that turn to noise.
4. **Ground the sprite.** Add a small, soft, warm-brown shadow just beneath the base, offset slightly down and right. Keep it close to the object and fully inside the canvas. Don't paint in the tile, a selection ring, a glow, or any drag effect.
5. **Preview in context.** Compare against the existing set on both tile colors at the smallest intended in-game size. For an early check, downscale to 64 × 64 px and try grayscale. Check whether each item is recognizable, whether adjacent icons have similar visual weight, and whether the edges stay clean against both backgrounds. Simplify the silhouette or enlarge its identifying detail before adding more contrast or texture.
6. **Export and hand off.** Export a square **320 × 320 sRGB PNG with transparency** matching the prototype assets. Use a stable lowercase filename, for example `flour.png`, and put it in [`ui/art`](../../ui/art/). Keep the editable source or reproducible drawing script, and record its origin and approval in the asset record below. For an approved item type, add the PNG to the typed sprite map in [`ItemArt.tsx`](../../ui/ItemArt.tsx); this mapping changes the illustration, not gameplay rules.

| Example | Silhouette to keep | Detail that makes it recognizable |
|---|---|---|
| [Grain](../../ui/art/grain.png) | Tall, fanned bundle | Large golden kernels and a red tie near the base |
| [Flour](../../ui/art/flour.png) | Upright sack with gathered neck and broad base | Cream folds and a blue patch with a wheat emblem, not lettering |
| [Bread](../../ui/art/bread.png) | Low, wide oval loaf on a gentle diagonal | Bold scoring cuts and a toasted lower crust |
| [Farm](../../ui/art/farm.png) | Compact timber farm building with a terracotta roof | Wheat emblem on the front sign |
| [Plantation](../../ui/art/plantation.png) | Lush clump of upright sugarcane stalks with broad leaves | Segmented stems and pale cut ends |
| [Sugarcane](../../ui/art/sugarcane.png) | Single angled cane stalk with a clear cut end | Raised nodes and a pointed leaf |
| [Mine](../../ui/art/mine.png) | Timber-framed tunnel entrance in a rocky mound | Warm lantern at the entrance |
| [Iron](../../ui/art/iron.png) | Chunky dark ore rock with a bright metallic vein | Silvery exposed iron and rust-colored edge |
| [Coal](../../ui/art/coal.png) | Compact pile of angular black coal chunks | Faceted slate highlights and distinct chunk silhouettes |
| [Diamond](../../ui/art/diamond.png) | Single large faceted gemstone | Distinct pointed silhouette and broad geometric facets |

**Diamond prototype asset record:** Original AI-generated artwork for this prototype on 2026-12-30; exported as a 320 by 320 PNG at ui/art/diamond.png. It is not externally sourced. Formal distribution-rights approval is not recorded; distribution remains blocked pending the shipping gate below.
| Coin (bonus item) | Thick, round gold coin, shown slightly tilted | Large embossed crown-like mark and bright upper-left rim; no lettering |
| Purse of coins (bonus item) | Squat, rounded cloth pouch with a clearly open mouth | Several visible coin edges above the rim, gathered neck and braided drawstring; distinguish it from the single coin at small size |

**Bonus-item prototype assets:** Original generated artwork was made for this prototype on 2026-12-30 and exported as separate 320 × 320 transparent PNGs: [`coin.png`](../../ui/art/coin.png) and [`purse-of-coins.png`](../../ui/art/purse-of-coins.png). Keep each object centered with a soft warm contact shadow, upper-left lighting and warm brown edges. These are prototype visuals; editable source and formal distribution-rights approval are not recorded, so distribution remains blocked pending the shipping gate below.

**Coal prototype asset record:** Original AI-generated artwork for this prototype on 2026-12-30; exported as a 320 by 320 PNG at `ui/art/coal.png`. It is not externally sourced. Editable source and formal distribution-rights approval are not recorded; distribution remains blocked pending the shipping gate below.

## Fillable art and presentation brief

- **Brief owner / status / date:** [Fill in]
- **Decision owners and review:** Product owner [name/date]; art owner [name/date]; accessibility and rights reviewers [name/date]. Record accepted product decisions in [design.md](design.md).
- **Audience and intended feel:** Warm bakery for the prototype; audience and further details open.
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

**Large-board navigation beyond the prototype is open.** Evaluate alternatives such as pan/scroll, pinch or stepped zoom, an overview with a focused detail view, or region navigation. These are options to compare, not selected gestures or requirements. The prototype board size does not imply a fixed viewport, tile size, or zoom model for the broader game.

### Mobile review checklist

- Check narrow screens, supported orientations, safe-area/inset behavior, and reachability on the eventual device set.
- Check text and item readability at intended and enlarged text settings; evaluate contrast and ensure meaning is not conveyed by color alone.
- Check selection, tier, merge feedback, and error/disabled states in context, including a dense board.
- Check touch interaction, keyboard/assistive input where applicable, accessible names and reading order, and any chosen accessibility target.
- Check reduced-motion behavior: provide a static or minimized-motion alternative without hiding state changes or essential feedback.
- Record device, OS/runtime, build, renderer version, scenario, and profiler evidence. Accessibility and performance acceptance criteria remain to be decided.

## Rendering and implementation guidance

Keep merge rules and authoritative game state independent of presentation and rendering. Presentation translates input into game commands; it is not the authority for merge eligibility or outcomes. Keep asset identity and mapping separate from presentation construction.

Recheck input, resizing, asset loading and unloading, and rendering behavior when the target or implementation changes. Profile representative board and asset-loading scenarios on actual supported devices before setting budgets; record reproducible device/build evidence rather than assuming a desktop preview proves mobile performance. PixiJS is not part of the approved stack; its historical references below do not authorize adopting it.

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
- Local context: [project overview](../../readme.md), [design authority](design.md), and [implementation status](gameflow.md).
- Companion guidance (does not choose art direction): [2D game art](../../skills/best-practices/2d-game-art/SKILL.md) and [merge-board UX](../../skills/best-practices/merge-board-ux/SKILL.md). [Pixi 2D](../../skills/best-practices/pixi-2d/SKILL.md) and the official [PixiJS v8 events](https://pixijs.com/8.x/guides/components/events), [assets](https://pixijs.com/8.x/guides/components/assets), and [performance tips](https://pixijs.com/8.x/guides/concepts/performance-tips) are historical references only, not the approved renderer.
- Accessibility references, not a selected conformance target: W3C WAI guidance on [contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) and [use of color](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html).

**Cake prototype asset:** Original AI-generated artwork for the prototype, exported as `ui/art/cake.png` at 320 � 320 PNG with transparency. Use a distinct round, layered sponge cake with pale frosting and berry garnish; preserve a bold silhouette that reads differently from the low, plain bread loaf at small sizes. Rights review and formal distribution approval are not recorded; distribution remains blocked pending the shipping gate below.

**Multi-way merge preview:** While a valid three-item recipe is targeted, outline and softly pulse every consumed item�including the dragged item and both stationary flour items�with a shared warm highlight and a clear �3� cue. Keep the target outline visibly distinct from ordinary pair merges. The cue must identify the exact participants, not just the destination, and reduced-motion mode must retain a static, high-contrast participant treatment until the drag ends.
