# MergeProduction

MergeProduction is an in-progress, mobile-first 2D tile merge game. Tiles may be empty, and each tile can hold at most one item. Two or more identical items can merge into an item of a higher tier. A 20 × 20 board is illustrative only, not a decided size.

This checkout contains an early playable board prototype, local-save support, and focused domain tests. See [gameflow.md](docs/WorkingDocs/gameflow.md) for source-backed behavior and verification limitations, and [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md) for checkout inventory and commands.

## Project direction

The approved prototype decisions, pnpm-based mobile stack, and local-persistence constraints are recorded in [design.md](docs/WorkingDocs/design.md). Release packaging and a save implementation remain unresolved.

Any supplied reference screenshot is inspiration only—not licensed art or a completed design.

## Start the prototype

With the Node and pnpm versions listed in [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md):

```powershell
pnpm install --state-dir .pnpm-store\state
pnpm start
```

Open the development project in Expo Go on an Android device using the QR code. The device and development machine generally need to be on the same network. Only the local Android manifest and bundle have been verified so far; a device or emulator run is still needed.

## Project references

- Start with [AGENTS.md](AGENTS.md) and the existing router path [skills/mobilegamedev-gram/SKILL.md](skills/mobilegamedev-gram/SKILL.md).
- See [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md) for the confirmed repository inventory and verified commands.
- Product decisions and open questions belong in [design.md](docs/WorkingDocs/design.md).
- Use [gameflow.md](docs/WorkingDocs/gameflow.md) for source-verified implementation and its limitations.
- Follow the [documentation workflow](docs/WorkingDocs/documentation-workflow.md) for document ownership.
- Current task-specific trackers are kept in [docs/WorkingDocs/plansandtasks/](docs/WorkingDocs/plansandtasks/); completed and superseded records are removed during cleanup.
- The [visual-design guide](docs/WorkingDocs/visual-design.md) contains supplemental visual and asset-provenance guidance.
- The completed [comparative research snapshot](plansandtasks/mergeproduction-setup/research.md) records source evidence, not product decisions or implementation.
- See the [2D Game Art](skills/best-practices/2d-game-art/SKILL.md) and [Merge Board UX](skills/best-practices/merge-board-ux/SKILL.md) skills for specialist guidance; they do not approve art direction or unresolved mechanics.
