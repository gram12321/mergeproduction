---
name: pixi-2d
description: Use when prototyping, implementing, or reviewing mobile-first 2D merge-game visuals, board and cell rendering, touch input, responsive coordinate mapping, sprite and texture ownership, or renderer lifecycle and performance.
---

# Mobile-First 2D Merge Graphics

Treat the renderer as a projection of authoritative game state, not as the owner of merge rules. Keep board transitions deterministic outside the renderer; render a view of state and translate input into intents.

## Use this skill when

- Building or reviewing a 2D mobile merge board, cells, sprites, animation, or canvas scene.
- Handling touch or pointer input, board hit-testing, resizing, asset loading, or rendering performance.
- Integrating a candidate renderer with application state or a UI framework.

## Workflow

1. **Verify the actual runtime.** Read the current project instructions and product decisions, then inspect source, manifests, lockfiles, and the installed dependency tree if present. Confirm the renderer and its major version before using its APIs; a skill, example project, or package name alone is not proof of installation. Keep source/device evidence, explicit project decisions, and unresolved runtime or interaction questions distinct. PixiJS, React, and Zustand are candidates, not commitments. This skill does not choose a web/browser, DOM, native-wrapper, or React Native runtime, nor authorize adding dependencies.
2. **Set ownership boundaries.** Keep merge legality, results, and canonical board state in the domain/application state owner. Give the renderer a render model and have it emit discrete input intents; do not duplicate or commit merge logic in display objects. If React is chosen, it may own semantic controls and accessibility while the renderer owns pixels. Avoid mirroring every animation frame into React state.
3. **Choose one renderer lifecycle and resize owner.** That owner manages application creation, scene, resize handling, input subscriptions, ticker callbacks, and teardown. Avoid competing automatic and manual resize paths. Make asynchronous startup safe if its owner unmounts: do not attach or use a late-created view, surface startup failures, and dispose late resources that the owner actually owns. Remove listeners and ticker callbacks, stop rendering, and destroy the application using the verified version's API. Do not destroy shared textures during scene cleanup.
4. **Define the board transform.** Make the mapping explicit from platform event coordinates to renderer logical coordinates, scene/world coordinates, and board-local coordinates before deriving a cell. On web, distinguish client/CSS pixels from the canvas backing buffer and device resolution; use the chosen runtime's actual coordinate convention elsewhere. Apply the inverse of the same board transform used to render. Recompute it on resize, safe-area, orientation, and any chosen pan/zoom changes.
5. **Design for a phone-sized board.** Use a narrow portrait viewport as one representative mobile test case, not as an orientation decision; keep cell boundaries, tile visuals, labels, and feedback legible at actual display size. Use more than color alone to distinguish important states. Respect the interaction model already chosen; visuals do not decide whether a gesture is a tap, drag, zoom, or something else.
6. **Make input cancellation explicit.** Track the active pointer/contact for the chosen interaction. Handle release outside the starting cell, pointer/touch cancellation, and owner teardown so no gesture or pressed visual state is left stuck. Use global movement or capture only when the chosen interaction requires it and the verified runtime supports it.
7. **Own asset loading and tune to target hardware.** Reuse shared atlas/texture resources through a clear owner, show a deliberate fallback for failed required assets, and do not silently leave a blank board. Size assets and render resolution for the target device. Render only what changed or is needed; avoid per-frame allocations and needless text/graphics rebuilds. Profile before optimizing, on representative target hardware.
8. **Verify the boundaries below** with focused tests and a run on the chosen target runtime. A browser preview does not prove native behavior, or vice versa.

## PixiJS v8 notes — only after confirming v8

- PixiJS v8 initializes asynchronously: construct `Application`, then `await app.init(...)` before using its renderer, stage, or canvas. Guard the async result against unmount or superseding setup.
- In v8, `pointermove`, `mousemove`, and `touchmove` are hit-tested; they do not mean movement anywhere on the canvas. For a chosen drag that must keep tracking outside a display object, use the appropriate global-move event, such as `globalpointermove`, after checking its lifecycle and cost.
- `Assets.load()` is promise-based and caches by URL or alias. Treat cached assets as shared; only unload a resource when its ownership is explicit. Check load failures and avoid destroying shared texture sources.
- Follow the installed version's destruction options: destroying a scene or application must not accidentally release assets still used elsewhere.

## Focused verification

- Test board-local coordinate conversion with translation and scaling at more than one viewport/device resolution, including cell edges and points outside the board.
- Test the chosen touch interaction through down, movement outside the original target, release, and cancel; verify no stuck contact or unintended duplicate intent.
- Test resize and any supported orientation/safe-area/zoom changes; confirm hit-testing still matches rendered cells.
- Test lifecycle cleanup, including async initialization completing after unmount and repeated setup/cleanup; confirm no stale canvas/view, listener, resize observer, or ticker remains.
- Test ownership by tearing down a scene while a shared texture is still in use, and test that a failed required asset produces its fallback/error state.
- Profile frame time and memory on representative target hardware after the scene is functionally correct. Report only checks actually performed.

## Sources and attribution

**Project inspiration, not implementation requirements**

- ClickerChess local reference: `skills/pixi-rendering/SKILL.md`. Treat it as candidate guidance only, not evidence that PixiJS is installed in ClickerChess or this project.
- [`gram12321/visualidle` at `ebf491817c6c0f8c6a753f76d0b661c23b38c521`](https://github.com/gram12321/visualidle/tree/ebf491817c6c0f8c6a753f76d0b661c23b38c521): its [`pixijs-v8` skill](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/skills/best-practices/pixijs-v8/SKILL.md) and [`package.json`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/package.json) show a browser-oriented React app pinned to PixiJS 8.22.0. Adapted ideas here are state-in/rendering-out with intents, explicit async lifecycle and coordinate boundaries, and shared texture ownership. Its hex map and idle logic are not requirements for this skill.
- Do not copy reference artwork, code, or large text blocks. Reuse artwork only when its rights and license are established.

**Primary references**

- [PixiJS v8 Application](https://pixijs.com/8.x/guides/components/application) — async init, resize, and cleanup.
- [PixiJS v8 Assets](https://pixijs.com/8.x/guides/components/assets) — loading, caching, and unloading.
- [PixiJS v8 Events](https://pixijs.com/8.x/guides/components/events) — pointer events and global movement.
- [PixiJS v8 Performance Tips](https://pixijs.com/8.x/guides/concepts/performance-tips) — profile-first rendering guidance.
- React [`useEffect`](https://react.dev/reference/react/useEffect) and [`useRef`](https://react.dev/reference/react/useRef) — conditional references for lifecycle cleanup and imperative handles when React is selected.
