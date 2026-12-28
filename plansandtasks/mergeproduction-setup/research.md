# MergeProduction Setup Research

> **Classification:** Comparative research snapshot, not product authority, a selected technology stack, or implementation evidence. The examples below are evidence about the referenced projects only. MergeProduction's current [design.md](../../docs/WorkingDocs/design.md) owns known direction, proposals, and open questions; the [reboot-design-brief.md](../../docs/WorkingDocs/reboot-design-brief.md) and [visual-design.md](../../docs/WorkingDocs/visual-design.md) are non-authoritative templates. Do not infer decisions from predecessor code, skills, screenshots, or this comparison.
>
> **Inspected:** 2026-12-28
> **Task tracker:** [mergeproduction-setup/task.md](./task.md)

## Scope and current baseline

At inspection, the MergeProduction setup area contained the existing `task.md` tracker and no app manifest, lockfile, application/source tree, game implementation, or tests. This report does not change that status. The repository has inherited documentation and skills, but they are not evidence that a MergeProduction app or game exists.

The following are working premises supplied for this setup, not conclusions drawn from ClickerChess or VisualIdle:

- The intended game is mobile-first and 2D. A board tile may be empty or contain an item, with a maximum occupancy of one item per tile. This is a capacity limit, **not** a requirement that every tile be occupied.
- A 20 × 20 grid is an illustrative example, not a finalized board size.
- The high-level merge idea is to combine two or more identical items into a higher tier. Grouping, activation gesture, output placement, progression, and chaining rules are unresolved.
- pnpm, React, TypeScript, PixiJS, and Zustand are candidates, not a finalized or installed stack. Local-device persistence is preferred; Supabase is optional only if a concrete need justifies it.
- The delivery target and runtime (including native versus browser delivery) are not finalized. “Mobile-first” alone does not answer that question.
- Any user-provided image is visual inspiration for discussion, not approved art direction, a layout specification, evidence of mobile behavior, or a license to reuse its contents.

The task tracker records the working scope and open decisions; it is not a substitute for the current product authority in `design.md`. The brief and visual-design pages are proposal/template aids, not authorities. This document records comparative evidence and recommendations only.

## Source snapshots and evidence limits

- **ClickerChess (local checkout only):** `C:\github\clickerchess`; configured origin identifies `gram12321/clickerchess`; local HEAD is `c399b5e3ba58f74cf95832fc99387d68fd6f1e8a`. An integration check reported that GitHub API lookup for this SHA returned HTTP 422 (“No commit found for SHA”), so this report does not present it as a published revision and uses no GitHub commit/blob citations for ClickerChess. The cited manifest, Pixi skill, `AccessibleBoard.tsx`, `battlefieldPointer.ts`, and `workingdocs/documentation-workflow.md` were read from the working tree, then cross-checked with `git show HEAD:<path>`; their working-tree blob IDs match local HEAD. The working tree is dirty, including modified `workingdocs/PROJECT_INFO.md`, `workingdocs/design.md`, and `workingdocs/testing-and-tools.md`, plus other files. Those modifications are working-tree status only, not claims about `git show HEAD`; some local documentation diverges from source, so implementation statements below cite code paths only. No fetch or push was performed for this update.
- **VisualIdle:** private repository `gram12321/visualidle`, `main` commit [`ebf491817c6c0f8c6a753f76d0b661c23b38c521`](https://github.com/gram12321/visualidle/commit/ebf491817c6c0f8c6a753f76d0b661c23b38c521). Its source links require repository access.
- **PixiJS:** official versioned v8 guides are linked below. They describe PixiJS APIs; they do not prove that MergeProduction has installed or selected PixiJS.

## Comparative evidence matrix

| Area | ClickerChess evidence | VisualIdle evidence | Relevance and boundary for MergeProduction |
|---|---|---|---|
| **Runtime and renderer** | `C:\github\clickerchess\package.json` declares React/React DOM, Vite, and Three.js. It does **not** declare PixiJS. `C:\github\clickerchess\skills\pixi-rendering\SKILL.md` explicitly calls Pixi a candidate and requires checking the actual dependency/version first. | [`package.json`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/package.json) pins `pixi.js` 8.22.0, React and React DOM 18.3.1, Vite 5.4.14, and TypeScript 5.7.3. [`AGENTS.md`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/AGENTS.md) describes a browser game. | These are different browser stacks, not proof of a preferred MergeProduction runtime. Compare candidate renderers on the actual intended target before choosing dependencies or integration style. |
| **Rules, state, and persistence** | `C:\github\clickerchess\skills\pixi-rendering\SKILL.md` recommends keeping canonical state and game rules renderer-independent; that is guidance, not evidence that ClickerChess uses Pixi. | [`GameStore.ts`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/game/simulation/GameStore.ts) is a custom snapshot/listener store, not Zustand. [`GamePersistence.ts`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/app/GamePersistence.ts) uses browser `window.localStorage` and a project-specific save format. | The useful comparison is the boundary between rules/state, presentation, and storage. Neither the custom store nor browser storage is a MergeProduction requirement; decide persistence after the runtime and save needs are known. |
| **Input and accessibility** | `C:\github\clickerchess\src\game-ui\AccessibleBoard.tsx` uses semantic HTML table/button controls, labels, and keyboard navigation. `C:\github\clickerchess\src\battlefield\battlefieldPointer.ts` handles pointer capture, `pointercancel`, lost capture, and canvas-coordinate hit testing. | [`Camera.ts`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/map/Camera.ts) tracks a pointer ID, captures/releases it, handles cancellation, and converts client coordinates to renderer coordinates. [`map-selection.spec.ts`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/tests/e2e/map-selection.spec.ts) includes a CDP-emulated two-touch selection-stability scenario and a 390 × 844 top-bar check, as well as mouse-based map-selection cases. | Treat cancellation, coordinate conversion, feedback, and a semantic non-canvas path as useful patterns. These projects do not define merge gestures or demonstrate complete mobile accessibility. |
| **Lifecycle, resizing, and assets** | The Pixi skill calls out an owned application lifecycle, asynchronous setup/cleanup, resize/device-pixel-ratio handling, texture reuse, and limiting needless updates. These are recommendations, not an installed renderer. | [`main.tsx`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/app/main.tsx) initializes Pixi asynchronously, loads assets, observes resize, and tears down owned resources. [`WorldScene.ts`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/map/WorldScene.ts) owns map rendering/subscriptions and cleanup. [`BuildingAssetUrls.ts`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/assets/BuildingAssetUrls.ts) is a named asset URL catalogue. | If Pixi is selected, keep ownership and teardown explicit, use asset identities/catalogues, and verify resize and coordinate conversion at the selected runtime’s pixel scale. Do not import VisualIdle’s map, assets, or layout values. |
| **Mobile/performance evidence** | The cited ClickerChess implementation is a browser/Three.js scene; its pointer code is not a device performance result. | The cited Playwright file includes 1280 × 720 mouse map-selection examples, a CDP-dispatched second-touch selection test, and a 390 × 844 mobile top-bar assertion. These are browser-emulated checks, not physical-device or performance results. | The cited tests do not establish physical-device behavior, pinch support, target mobile-GPU performance, or safe-area handling. Set target devices and acceptance measures before claiming mobile readiness. |
| **Documentation, tests, and art** | `C:\github\clickerchess\workingdocs\documentation-workflow.md` separates document ownership and distinguishes source facts from plans. ClickerChess’s 3D/Blender workflows and chess rules are project-specific. | [`icon-guide.md`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/docs/WorkingDocs/icon-guide.md) and its map-selection test document VisualIdle’s own visual language and test scenario. [`ASSET_NOTES.md`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/assets/cividle-prototype/ASSET_NOTES.md) restricts copied CivIdle prototype images to private prototyping. | Adapt document ownership and evidence labeling, not game content or art. Use the existing `visual-design.md` asset handoff/provenance template for every asset considered for shipping. |

## Findings and transfer guidance

### ClickerChess: useful interaction and documentation patterns, not a Pixi sample

The local `C:\github\clickerchess\package.json` declares React `^19.3.1`, React DOM `^19.3.1`, Three.js `^0.187.0`, and Vite `^8.4.4`; it has no Pixi dependency. The local `C:\github\clickerchess\skills\pixi-rendering\SKILL.md` is deliberately conditional. Its transferable guidance is to keep rules and canonical state independent of a renderer, keep labels and primary controls in semantic React/HTML, give a canvas a clear lifecycle owner, handle resize and coordinate conversion deliberately, reuse assets, and test rules separately from renderer integration.

The two inspected UI/input examples are useful for different reasons. `C:\github\clickerchess\src\game-ui\AccessibleBoard.tsx` demonstrates a semantic board surface with button labels and keyboard controls alongside visual presentation. `C:\github\clickerchess\src\battlefield\battlefieldPointer.ts` demonstrates capturing a primary pointer and cleaning up completed, canceled, or lost-capture gestures while mapping client coordinates into a canvas. The latter is a Three.js raycasting and 3D drag-plane implementation; its picking logic, thresholds, chess targeting, and interaction decisions should not be transplanted into a square merge board.

The local `C:\github\clickerchess\workingdocs\documentation-workflow.md` is a useful organizational reference: place facts with an owner, link rather than duplicate, and distinguish implemented behavior from proposals. The dirty working tree and known source/document divergence reduce documentation's value as evidence for current behavior. The five cited source/skill paths were read from the working tree and verified identical to local HEAD with `git show`; the modified docs above are working-tree status only.

### VisualIdle: concrete Pixi v8 ownership example, but browser/hex/idle-specific

VisualIdle is the strongest concrete Pixi v8 reference in this comparison. Its `src/app/main.tsx` uses Pixi `Application` and `Assets` alongside React DOM, with an explicit resize observer and teardown path. `WorldScene.ts` owns scene presentation and subscriptions; `Camera.ts` owns pointer-to-map conversion and removes listeners on destruction. `GameStore.ts` uses a small custom observable store. `GamePersistence.ts` reads and writes `window.localStorage`; the implementation is browser persistence, not a Zustand or mobile-storage example.

`Camera.ts` illustrates why logical board coordinates must not be conflated with CSS pixels or renderer pixels: it derives renderer scale from the canvas bounds before converting input. It tracks one active pointer and handles cancellation; this is evidence for robust single-pointer cleanup, not evidence for pinch gestures. The cited Playwright file is broader than desktop mouse input: map-selection examples use a fixed 1280 × 720 viewport and mouse clicks; another scenario dispatches a two-touch sequence through Chrome DevTools Protocol to verify a second touch does not take over the first tile selection; and a separate 390 × 844 scenario checks the mobile top bar. These are emulated browser tests, not physical-device input, GPU-performance, safe-area, or pinch-zoom proof.

`BuildingAssetUrls.ts` provides a useful *pattern* of mapping semantic asset names to imported URLs. The asset set, icon-guide style, map colors, display sizes, hex math, idle simulation, production values, localStorage schema, and exact responsive dimensions are specific to VisualIdle. Do not adopt them as defaults. In particular, do not read VisualIdle’s local save format as a reason to choose browser storage or versioned saves for a different product.

## PixiJS v8 guidance, conditional on a future version choice

Official PixiJS v8 documentation supports these implementation checks **if** PixiJS is later selected and its installed version is confirmed:

- [`Application`](https://pixijs.com/8.x/guides/components/application): construct, then `await app.init(...)`; use the documented resize mechanisms rather than assuming a fixed canvas size.
- [`Assets`](https://pixijs.com/8.x/guides/components/assets): asset loading is promise-based and cached by URL/alias. Share loaded textures deliberately and unload only when ownership permits.
- [`Events`](https://pixijs.com/8.x/guides/components/events): pointer events cover mouse, pen, and touch. In v8, `pointermove` is hit-tested; use global pointer movement only when the interaction needs movement outside display objects. Account for `pointercancel`.
- [`Performance tips`](https://pixijs.com/8.x/guides/concepts/performance-tips): profile first, pay attention to scene complexity and texture/text costs, and measure on older target devices rather than guessing from desktop.
- [`@pixi/react` Application`](https://react.pixijs.io/components/application/): a React wrapper is an optional integration approach, not a required Pixi dependency or decision. Confirm compatibility with the chosen Pixi and React versions before adoption.

The VisualIdle [`pixijs-v8` skill](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/skills/best-practices/pixijs-v8/SKILL.md) reinforces version-gating, asynchronous initialization, explicit owner cleanup, pointer semantics, and coordinate boundaries. These guides are not installed dependencies, and their web examples do not prove behavior on a native Android target.

## What can be adapted, excluded, and left open

**Adapt as general engineering practices (not product choices):**

1. Keep item occupancy, merge validation, tier transitions, and deterministic outcomes in renderer-independent domain logic. Let UI/rendering express intents and display results; do not make canvas hit testing the authority for game rules.
2. Make empty versus occupied tiles explicit in the future state model. A tile has capacity zero-or-one; an empty tile remains a valid board state. Define invariants and focused tests when merge rules are approved.
3. Give input handlers a clear owner. Test tap/drag conflicts, pointer capture, cancellation, lost focus, out-of-bounds release, and logical-coordinate conversion. Provide an accessible interaction or equivalent controls outside the canvas where the chosen runtime supports them.
4. If a canvas renderer is chosen, own initialization, resize observation, event listeners, assets, and teardown together. Reuse shared assets and validate behavior at the renderer’s actual resolution.
5. Separate rule tests from renderer/UI tests. Later, add browser or device checks appropriate to the approved delivery target. Browser-emulated touch and viewport scenarios extend coverage, but they do not prove physical-device behavior or performance.
6. Track evidence and document ownership explicitly. Store approved choices in a product authority and implementation status in source-backed status documentation; keep comparison research, plans, and test observations labeled as such.

**Do not transfer:** ClickerChess’s chess rules, Three.js scene/raycasting, Blender pipeline, 3D models, or game-specific text; VisualIdle’s hex-grid algorithms, camera math, idle/economy systems, production values, localStorage save format, art direction, or image files. No code, images, models, fonts, icons, or screenshots from either reference were copied.

**Still undecided for MergeProduction:**

- Whether 20 × 20 is a real target, and how the board fits, scrolls, pans, or zooms at different device sizes.
- Whether a merge requires adjacency or another grouping rule; how many inputs it consumes; whether a group merges at once or in steps; whether chains/cascades occur; and where the result goes when the board is crowded.
- Whether the action is tap/select, drag/drop, or another interaction, including cancellation, feedback, undo, and accessible alternatives.
- Native Android, browser, or another delivery/runtime target; the renderer and any React/Pixi integration should follow that decision rather than precede it.
- The local persistence technology and data lifecycle. Local-first is a preference; it does not select browser storage, a native persistence adapter, or a save schema. Supabase remains optional, not an assumed dependency.
- The minimum device class, visual asset scale, performance budget, and measurable acceptance criteria.
- Final art direction and the allowed source/license terms for each asset.

## Current document owners and illustrative supplemental templates

The first rows link to current owners and templates. Additional standalone paths are explicitly illustrative: they are not current files, approved locations, or decisions to create them. Keep each page focused and link to the owner rather than repeat its facts.

| Current owner/template or illustrative option | What it owns or could record | Boundary |
|---|---|---|
| Current [design.md](../../docs/WorkingDocs/design.md) product-direction owner | Known direction, explicitly labeled candidate technologies and architecture suggestions, and open product questions. | Only its **Known direction** section is established; candidates and suggestions remain proposals. This is the current owner, not a future path. |
| Current [reboot-design-brief.md](../../docs/WorkingDocs/reboot-design-brief.md) template | Fillable, non-authoritative brief for player need, flows, platform context, board/merge options, accessibility, risks, and acceptance criteria. | Its historical filename does not imply a reboot. Use it for proposals and questions; transfer accepted decisions to `design.md`. |
| Current [visual-design.md](../../docs/WorkingDocs/visual-design.md) template | Non-authoritative visual/art direction brief and asset handoff/provenance record, including rights evidence and shipping review. | Approved visual decisions remain in `design.md`. This is the current template; do not replace it with a duplicate asset guide. |
| Existing [setup task tracker](./task.md) | Scope, tasks, owners, status, blockers, integration, and actual verification results. | Task record only; it is linked here and was not edited as part of this deliverable. |
| **Illustrative only:** `docs/WorkingDocs/assets/provenance.md` (optional future split) | Could hold a standalone per-asset register if the existing visual-design handoff table later proves insufficient. | Not a current file, owner, or approved destination; do not duplicate `visual-design.md` by default. |
| **Illustrative only:** `docs/WorkingDocs/feature-flows/<flow>.md` | Could record one flow’s start state, steps, expected/observed results, device/build, evidence, accessibility path, and unresolved cases. | Proposed path only, not an existing template or canonical owner of merge rules. |
| **Illustrative only:** `docs/WorkingDocs/benchmarks/<date>-<device>.md` | Could record device, OS/runtime, build/commit, renderer/version, viewport and pixel ratio, scenario, board size/occupancy, assets, input path, frame-time distribution, memory, and thermal conditions. | Proposed path only. Record observations first; do not invent a performance threshold before target devices and acceptance criteria are approved. |

For a future renderer benchmark, a 20 × 20 board may be a useful *test case only if selected*; include empty, sparse, and dense occupancy rather than assuming 400 occupied tiles. Record both normal play and merge-heavy/animation-heavy input. Compare on representative target hardware, not only a desktop browser. This template suggests what to observe; it does not establish a performance target.

## Asset provenance and reuse cautions

Neither inspected project root had a root-level `LICENSE`, `COPYING`, or `NOTICE` file in the examined snapshot. Absence of a root license is not legal advice and does not by itself prove ownership or permission; it is a reason not to assume reuse rights. VisualIdle’s [`ASSET_NOTES.md`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/assets/cividle-prototype/ASSET_NOTES.md) specifically says copied CivIdle prototype building images are for private prototyping and must not ship. Its [`OFL-Cabin.txt`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/assets/fonts/OFL-Cabin.txt) documents the separate SIL Open Font License for the Cabin font; that font license is not blanket permission for other images or code.

No reference artwork, code, or copyrighted graphics were copied into MergeProduction. Treat any supplied image as inspiration only; approve original art direction separately and log provenance and rights before considering assets for distribution.

## Verification limits

This is a research-only snapshot. Checks performed were source/document inspection, verification of the stated repository commit IDs and relevant manifest/source paths, and inspection of the MergeProduction setup area. No package was installed, app was built or launched, test suite was run, device benchmark was performed, or asset/code reuse attempted. The recommendations above are research conclusions, not proof that any MergeProduction feature works.
