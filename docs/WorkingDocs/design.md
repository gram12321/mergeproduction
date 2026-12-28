# MergeProduction — Product & Technical Direction

> **Authority and status:** This page owns the known product direction, candidate technologies, architecture suggestions, and open product questions for MergeProduction. Only the items under **Known direction** are established. Candidates and suggestions are not decisions or implementation claims. See [gameflow.md](gameflow.md) for implementation status and source-confirmed behavior, [CONTEXT.md](CONTEXT.md) for agreed terms, and [the design-brief template](reboot-design-brief.md) for a non-authoritative worksheet.

## Known direction

- MergeProduction is a new mobile-first 2D merge game.
- The working space is tiled; each tile can hold at most one item, and tiles may be empty. A 20×20 board is an example only, not a selected size or requirement.
- Two or more identical items can merge into an item of a higher tier.
- A user-provided colorful, dense square-tile board screenshot is inspiration only. It does not establish a final visual style or grant rights to reproduce or use any depicted art.

These facts do not settle the board model, merge rules, platform, progression, or presentation. Those details remain open below.

## Candidate technology proposal

The following are proposed candidates, not fixed choices, installed dependencies, or evidence of an existing application. Local-device persistence is preferred if persistence is adopted, but whether to persist and how remain open. Confirm platform and packaging needs before selecting implementation technologies.

| Area | Candidate or preference | Status |
|---|---|---|
| Package management | pnpm | Proposed; no package manifest or installation is established. |
| UI framework | React | Proposed; no UI or runtime target is established. |
| Language | TypeScript | Proposed; no application source is established. |
| 2D rendering and input adapter | PixiJS | Proposed; renderer choice and platform compatibility are unconfirmed. |
| Runtime state | Zustand | Proposed; state ownership and command model are unconfirmed. |
| Persistence | Local-device persistence is preferred. | Preference only; whether to persist, the underlying technology, format, save/load lifecycle, and recovery/failure behavior are open. |

Supabase is a possible future service only if a concrete need is established. It is not part of the current proposal by default. Mobile-first describes the experience priority; it does not select a web or native target or packaging approach.

## Suggested architecture boundaries

These are transferable design suggestions, not approved module layouts or current implementation. Comparative research on the actual VisualIdle and ClickerChess projects supports separating renderer-independent game rules and state, Pixi display/input adapters, optional React UI, and deliberate local persistence. Those projects are references only; their code and behavior are not MergeProduction implementations.

- **Game rules and state:** Keep board/item representations and game transitions independent of UI and rendering. Once rules are decided, make them deterministic and testable without a renderer. Do not place game rules in scene objects or UI components.
- **Display and input adapter:** If PixiJS is selected, keep drawing, animation, and mapping physical input to game commands in an adapter. It should present game state rather than become the authority for game rules.
- **Optional UI shell:** If React is selected, use it for surrounding interface and presentation. It need not own game calculations or dictate the runtime platform.
- **Runtime coordination:** If Zustand is selected, use it for active application state and command coordination, not as the only definition of game rules or persistence policy.
- **Persistence boundary:** If persistence is adopted, local-device storage is the preferred direction. Isolate storage and serialization behind a deliberate adapter, separate from game rules and presentation. The technology, save format, timing/lifecycle, recovery, and failure behavior are undecided.
- **Verification:** Keep domain rules independently testable where practical. The test framework and verification targets have not been selected.

No directory structure, save schema, input gesture, or target platform is prescribed here.

## Open questions

Resolve questions deliberately before treating a proposal as product behavior.

### Board and merge rules

- What board shape and size should the game use, and can the board change size? How and when do tiles become empty or occupied, and how do merges change occupancy?
- How should a large tiled board remain understandable and operable on a phone?
- What input gesture initiates or confirms a merge, and what feedback should it provide?
- Which items count as identical, and which properties (if any) affect identity?
- What group or adjacency rules determine which items may merge?
- What happens to the input items, where does the resulting item go, and what happens if there is no suitable destination?
- How are tiers named, created, and progressed?

### Product loop and progression

- What does the player work toward, and what are the core session loop and stopping points?
- How are items produced or introduced, and what production/economy rules govern pacing and limits?
- Is any time-based or offline progression intended?
- What onboarding or help is needed, and how can it be skipped or revisited?

### Mobile experience and visuals

- Which platform(s), device classes, orientation(s), and packaging approach are intended?
- What accessibility behavior is needed for touch, text scaling, assistive technology, color-independent cues, and motion?
- What visual style, sound, animation, and feedback language should the game use?
- What are the provenance, license, permissions, and attribution requirements for every reference and shipped asset?

### Data and delivery

- Should progress be persisted at all? If so, what technology, format, save/load lifecycle, and recovery/failure behavior are appropriate? The current preference is local-device persistence; no save implementation or policy is decided.
- What data, if any, may leave the device, and what privacy/retention rules apply?
- Is a backend needed at all? Consider Supabase only if a concrete future need justifies it.
- What acceptance criteria, automated checks, and device checks will demonstrate the chosen behavior?
