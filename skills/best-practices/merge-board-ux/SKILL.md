---
name: merge-board-ux
description: Use when designing, implementing, or testing a 2D tile-merge board, especially dense mobile grids, touch or pointer input, merge gestures, coordinate mapping, responsive layout, or accessibility while rules or platform choices are open.
---

# Merge Board UX

Make unresolved product and platform choices visible before encoding them. Keep interaction and rendering separate from deterministic merge rules; this skill guides evaluation and verification, but does not approve product decisions.

## Use this skill when

- Planning or building a tile-merge board, its input model, or its mobile layout.
- Reviewing board hit-testing, coordinate transforms, gesture cancellation, accessibility alternatives, or merge scenarios.
- The merge rules, board size, or target runtime are incomplete and need to stay explicit.

Do not use this skill to choose progression, economy, art direction, or a platform. Follow the relevant product authority and the selected platform's current interaction and accessibility guidance.

## Scope and known premise

For the planned board described in this task, each tile can hold at most one item and may be empty; two or more identical items can merge into a higher tier. A 20 × 20 board is illustrative, not fixed. This does not decide eligibility, grouping, gesture, item consumption, output location, undo, or board size.

Check [design.md](../../../docs/WorkingDocs/design.md) for the approved mobile stack and the current checkout for implementation or tests before making claims. Treat this guide as reusable design and engineering guidance, not product approval.

## Decision checklist before implementation

Record each point as **decided**, **open**, or **option**. Do not silently fill an open rule with a familiar game's behavior.

- **Eligibility and grouping:** What makes two items identical (including tier, variants, or modifiers)? What is the minimum or eligible group size? Is membership based on adjacency, connectivity, or explicit selection? Are diagonals, chains, overlapping groups, or selection order meaningful?
- **Tier progression:** What exact item/tier results from a merge? Are tiers distinct by stable identity as well as appearance? What happens at the top tier, and can a merge chain into another?
- **Consumption and output:** Which inputs are consumed, and when? Which tile receives the result? What if that tile is occupied or otherwise unavailable? Is the action atomic, and how are ties or multiple possible destinations resolved?
- **Invalid or ambiguous actions:** Cover mixed items, insufficient or oversized groups, blocked tiles, locked items, top-tier items, stale selections, and ambiguous groups as applicable. Decide the state change, rejection feedback, and recovery for each; do not infer that a rejected action consumes nothing unless that is the agreed rule.
- **Visual ambiguity and occlusion:** Can adjacent groups, overlapping feedback, overlays, or effects make a tile or its state hard to identify? Decide how a player distinguishes candidates and can inspect a partly obscured board visually and semantically.
- **Gesture and alternatives:** Use the approved trigger if one exists; otherwise keep input behind a neutral adapter and do not encode a guessed gameplay trigger. Continue gesture-independent domain, layout, and accessibility work. For a requested feature that depends on the trigger, present options and a recommendation, then seek the product decision before implementing that part. Define start, completion, cancellation, leaving and re-entering the board, multiple pointers, scroll/pan/pinch competition, and duplicate-event behavior. Decide whether undo is in scope; gesture cancellation and undo are separate concepts.
- **Board and content fit:** Decide supported board dimensions and what must remain visible or reachable alongside the grid. Check the usable area after system UI and safe areas, supported orientation, text scaling, and any relevant overlays.
- **Feedback and accessibility:** Define selected, eligible, blocked, and completed states; status must not rely on color alone. Specify contrast, focus and labels, screen-reader announcements and keyboard alternatives where supported, and reduced-motion behavior.

### Dense mobile grids

Small cells and a large board compete with readability and precise touch input. Do not hard-code 20 × 20 or invent cell-size, touch-target, or device thresholds. Compare candidate approaches against the chosen devices and accessibility needs:

- Keep more of the board visible, accepting smaller cells.
- Pan or zoom the board, with clear navigation and a way to recover orientation.
- Select a tile or group, then use a separate action control.
- Offer semantic controls or another accessible route to inspect and act on tiles.

These are options, not defaults. A zoomable canvas alone does not establish that every item is discoverable or operable. Decide how the board, surrounding controls, safe areas, and supported orientations fit together, then verify on the actual target form factors.

### Input lifecycle and feedback

Specify which surface owns each gesture: board selection, board pan, enclosing scroll, and pinch/zoom must not compete accidentally. Cover cancellation, pointer exit/re-entry, a second touch, focus loss or interruption where relevant, and repeated or compatibility events. Use the chosen runtime's lifecycle semantics; browser pointer capture is not a universal native-platform contract.

Show selection and action outcomes with clear visual and, where supported, semantic feedback. Keep essential status readable at different scales and with reduced motion enabled; avoid requiring hover, color discrimination, or animation to understand the board.

## Keep responsibilities separate

- **Merge domain:** Accept logical board state and an explicit logical action; apply only approved eligibility and output rules deterministically. Keep coordinates, renderer objects, input lifecycle, presentation state, and persistence out of domain operations.
- **Input and renderer adapter:** Convert platform events into logical tile/group actions and render domain outcomes. Keep transforms, hit-testing, and pointer handling in this presentation boundary. It must not decide merge eligibility, consume items, advance tiers, or save the board.
- **Runtime state and persistence:** Keep Zustand state orchestration separate from both domain rules and rendering. An Expo SQLite adapter owns durable storage; only explicitly durable game data belongs there, not transient pointer, camera, or animation state.

Confirm the presentation implementation and supported devices before prescribing platform-specific APIs. Browser event behavior does not settle native gestures or accessibility.

## Workflow

1. Read the applicable product decisions and inspect current source/tests. Distinguish approved behavior, open questions, prototype behavior, and verified implementation.
2. Resolve and record only the checklist decisions needed for the requested slice. Implement approved rules and use current decisions where available; keep open product choices isolated. Continue input-independent or otherwise unaffected work. Label an explicitly requested prototype so its assumptions cannot become product behavior accidentally.
3. Design domain actions and expected results without screen coordinates. Then connect the chosen platform's input and presentation layer to those actions.
4. Test deterministic merge cases independently from coordinate mapping and device layout. Add platform/device checks for the selected wrapper; do not treat a browser preview as native-device evidence.
5. Report only checks actually run. Until target code and tests exist, scenarios below are test-plan cases, not passed verification.

## Focused scenario tests

Build expected outcomes from the approved decision record; do not invent expected counts, thresholds, or cell sizes.

- **Coordinate mapping:** Hit tiles at every board edge and corner, just inside and outside bounds, with the supported layout offsets and scale. If camera movement or zoom is chosen, verify transformed coordinates map to the intended tile exactly once; exercise CSS-to-renderer conversion only on a browser/Pixi path.
- **Cancellation and duplicate input:** Start an action, leave and re-enter the board, cancel it, and try a second pointer or compatibility event. Assert the result matches the approved cancellation policy and cannot produce an unintended or duplicate merge.
- **Valid and blocked actions:** Once merge rules are decided, test at least one valid group and each relevant blocked/invalid case. Assert the specified result tier, input consumption, destination, rejection behavior, and absence of unrelated board mutations.
- **Grouping ambiguity and occlusion:** Exercise adjacent, diagonal, separated, overlapping, and competing groups as applicable. Assert the selected group follows approved membership and tie-breaking rules, and overlays or feedback do not hide essential item state or selection.
- **Gesture competition:** On the target runtime, try board action, scroll, pan, and pinch together, including multiple pointers. Verify the intended owner receives each gesture and cancellation or release does not repeat an action.
- **Layout and devices:** Check the smallest supported form factor and each supported orientation with safe areas, surrounding controls, and text scaling. Verify all required board content and actions remain reachable; test pan/zoom bounds and recovery if those options are selected.
- **Accessible alternatives:** With supported screen readers and keyboard input, navigate and operate the board through its non-canvas alternatives. Check labels, focus order, state announcements, equivalent rule validation, contrast, non-color status cues, and reduced-motion behavior.
- **Persistence boundary:** If saving is in scope, test the approved durable board state through its adapter separately from merge-rule and renderer tests. Confirm transient interaction and camera state are not accidentally treated as durable game state.

## References (inspiration, not target evidence)

- [PixiJS v8 Events guide](https://pixijs.com/8.x/guides/components/events) — consult for PixiJS event-system details only if that renderer is selected.
- [VisualIdle `src/map/Camera.ts`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/src/map/Camera.ts) and [`tests/e2e/map-selection.spec.ts`](https://github.com/gram12321/visualidle/blob/ebf491817c6c0f8c6a753f76d0b661c23b38c521/tests/e2e/map-selection.spec.ts), private repo at the cited commit — inspiration for browser/Pixi coordinate conversion, pointer capture/cancellation, and second-touch cases. These are not evidence of pinch support or full mobile validation.
- ClickerChess local research references: `src/game-ui/AccessibleBoard.tsx`, `src/battlefield/battlefieldPointer.ts`, and responsive docs — inspiration for semantic controls, focus/labels, cancellation, and safe-area thinking. Its web camera/mouse and 3D choices are not portable platform requirements.

Use these references to identify questions and test ideas, not as target implementation evidence or requirements. Do not copy code or art.
