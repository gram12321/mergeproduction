# Project Information

This page inventories the current checkout and supplementary commands. See the [documentation workflow](documentation-workflow.md) for ownership.

## Repository layout

| Area | Purpose |
|---|---|
| `app/` | Expo Router root layout and career entry route. |
| `ui/reboot/` | Active Long Rally phone interface. |
| `game/reboot/` | Reboot domain, career orchestration, runtime state and local persistence. |
| `ui/`, `game/core/`, `game/state/`, `game/persistence/` | Previous daily-game implementation retained in the checkout. |
| `tests/` | Node-based core and runtime domain/state/storage tests. |
| `docs/WorkingDocs/plans/` | Task-specific implementation plans. |
| `package.json`, `pnpm-lock.yaml` | Dependencies, scripts, and locked dependency resolution. |
| `app.json`, `tsconfig.json`, `pnpm-workspace.yaml` | Expo, TypeScript, and pnpm configuration. |
| `docs/WorkingDocs/` | Project documentation and its workflow. |
| `skills/` | Local agent skills and supporting materials. |
| `AGENTS.md`, `CLAUDE.md` | Agent instructions and entry point. |

## Commands

See the [README](../../readme.md#development) for installation and startup. Run `pnpm test` for the Node-based core/runtime suite and `pnpm typecheck` to check TypeScript without emitting files. Product decisions belong in [design.md](design.md), and implemented gameplay in [gameflow.md](gameflow.md).
