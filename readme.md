# MySquashPlayer

MySquashPlayer is a mobile-first, local-first, single-player Android game about building a career as a professional squash player.

## Game direction

The approved reboot direction is [The Long Rally](docs/WorkingDocs/reboot-design-brief.md); its [implementation plan](docs/WorkingDocs/plans/2026-12-26-long-rally-reboot.md) records intended scope and outstanding verification. The active implementation is a weekly offline career with tournament choices, a Rally Ledger, trainable provisional skills, a basic match simulator and provisional Elo rankings. See [gameflow.md](docs/WorkingDocs/gameflow.md) for source-confirmed behavior and verification limits.

## Development

The approved technology stack and project conventions are described in [AGENTS.md](AGENTS.md).

Install dependencies and start Expo with pnpm:

```sh
pnpm install
pnpm start
```

Open the app on Android using the Expo development server and a compatible Expo Go installation, or run `pnpm android` with an Android device or emulator configured. Additional project commands and layout are listed in [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md).

Run `pnpm test` for the Node-based core and runtime test suite, and `pnpm typecheck` for the TypeScript check. Storage tests stub Expo SQLite; they do not verify native SQLite integration or Android behavior. Device-level native verification for Long Rally remains outstanding.

## Documentation

Start repository work with [AGENTS.md](AGENTS.md) and the [project router](skills/mobilegamedev-gram/SKILL.md). The [documentation workflow](docs/WorkingDocs/documentation-workflow.md) describes document ownership, and [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md) provides the repository inventory and supplementary commands.
