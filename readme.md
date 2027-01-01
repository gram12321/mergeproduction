# MergeProduction

MergeProduction is an in-progress, mobile-first 2D merge-game prototype. Its current board is 4 × 5; tiles may be empty or hold one item or spawner. Item crafting follows configured recipes, and identical items can also be bundled into a larger size. The prototype does not settle the broader product's board size or release target.

This checkout contains an early playable board prototype, local-save support, and focused domain tests. See [gameflow.md](docs/WorkingDocs/gameflow.md) for source-backed behavior and verification limitations, and [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md) for checkout inventory and commands.

## Project direction

The current prototype decisions and approved pnpm-based Expo/React Native stack are recorded in [design.md](docs/WorkingDocs/design.md). The prototype stores its board and coin balance with Expo SQLite; native-device persistence and release packaging have not been verified. See [gameflow.md](docs/WorkingDocs/gameflow.md) for implementation details and known gaps.

Any supplied reference screenshot is inspiration only—not licensed art or a completed design.

## Start the prototype

With the Node and pnpm versions listed in [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md):

```powershell
pnpm install
pnpm start
```

Choose a target from the Expo development server. The project has not been verified on a native device or emulator; see [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md) for the exact current verification record.

## Project references

- Start with [AGENTS.md](AGENTS.md) and the existing router path [skills/mobilegamedev-gram/SKILL.md](skills/mobilegamedev-gram/SKILL.md).
- See [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md) for the confirmed repository inventory and verified commands.
- Product decisions and open questions belong in [design.md](docs/WorkingDocs/design.md).
- Use [gameflow.md](docs/WorkingDocs/gameflow.md) for source-verified implementation and its limitations.
- Follow the [documentation workflow](docs/WorkingDocs/documentation-workflow.md) for document ownership.
- Current task-specific work is tracked in [docs/WorkingDocs/plansandtasks/](docs/WorkingDocs/plansandtasks/); completed and superseded trackers are pruned when their durable evidence is recorded elsewhere.
- The [visual-design guide](docs/WorkingDocs/visual-design.md) contains supplemental visual and asset-provenance guidance.
- See the [2D Game Art](skills/best-practices/2d-game-art/SKILL.md) and [Merge Board UX](skills/best-practices/merge-board-ux/SKILL.md) skills for specialist guidance; they do not approve art direction or unresolved mechanics.
