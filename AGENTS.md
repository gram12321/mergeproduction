# MergeProduction Agent Instructions

This file is the sole canonical cross-environment project authority for MergeProduction. It defines project-wide agent workflow and conventions; product decisions and implementation evidence have separate owners.

## Project scope and evidence

- MergeProduction starts as a new 2D mobile-first merge game. Each tile can hold at most one item; tiles may be empty. Two or more identical items can merge into a higher-tier item. A 20×20 board is illustrative, not a requirement.
- [design.md](docs/WorkingDocs/design.md) owns product decisions and open questions. [gameflow.md](docs/WorkingDocs/gameflow.md) owns source-confirmed implementation status. [PROJECT_INFO.md](docs/WorkingDocs/PROJECT_INFO.md) owns confirmed repository layout and commands. Check their current contents and the checkout; do not duplicate detailed product rules here.
- [visual-design.md](docs/WorkingDocs/visual-design.md) is supplemental visual, art-asset, and provenance guidance. It does not replace or override `design.md` as the product-decision authority.
- Exact board shape and size, interaction, merge mechanics, progression, persistence technology, runtime and platform, and packaging or delivery target remain undecided unless the current design authority says otherwise. Keep decisions, plans, and implementation evidence distinct.
- pnpm, React, TypeScript, PixiJS, and Zustand are candidates, not an approved or necessarily installed stack. Local-device persistence is preferred, but the save technology is undecided. Supabase is only a conditional future option for an approved concrete need; keep backend, account, and cloud work dormant.
- The current brief establishes no MergeProduction package manifest, game implementation, test suite, or commands. Verify the checkout before naming paths, dependencies, SDKs, scripts, or claiming behavior. Do not reuse predecessor-project decisions, implementation, documents, commands, or tests as current project facts.
- Never present a plan, mockup, or design note as implemented behavior. Support implementation claims with current source and appropriate test or device evidence.

## AI check

Start user-facing repository work with one concise line:

```text
AI check: <1-5> — <brief reason>
```

Use the number for scope and uncertainty, not confidence or effort: `1` is a simple lookup or tiny change; `2` a narrow implementation; `3` several related files or focused uncertainty; `4` cross-cutting behavior or uncertain architecture/input; `5` a major product decision, irreversible action, or blocking ambiguity. Follow with a concise plan, relevant skills/tools, and one scope statement. State when scope changes; do not add a long ritual or ask questions already answered by the repository.

## Research, orchestration, and tracking

- Nearly all substantive prompts should be orchestrated: research relevant context first, then delegate most substantive work to bounded, independent subagent tasks where it can be separated. Assign exclusive file ownership for concurrent edits; explicitly coordinate any shared contracts or files before concurrent work begins. Integrate contributions, verify against primary sources, and complete the authorized task; orchestration is the default, not merely a suggestion.
- Prefer GPT-6 Luna for suitable subagent work when available and permitted. Respect host/tool restrictions. Do not delegate a truly trivial isolated task or a single continuous trace that should be followed directly. If delegation is prohibited or unavailable, continue directly and report the material limitation; never claim an agent or capability that was unavailable.
- For non-trivial work, maintain a task-specific tracker. When repository edits are in scope, use `plansandtasks/` unless explicit scope or host/tool restrictions forbid a repository tracker. For read-only research or review, use the host-provided session workspace rather than making project edits just for tracking; note if that workspace is unavailable. Keep owners, status, blockers, integration, and actual checks current. Trackers are working records, not product authority; respect explicit exclusions and do not edit a forbidden tracker. Do not use the superseded `docs/WorkingDocs/plans/` path.
- Use `skills/toolsskills/small-steps/SKILL.md` only for truly trivial isolated work. Use other local skills when the task or the user calls for them; verify a skill is present before claiming to have followed it.

## Engineering and mobile quality

- Do not assume a framework, runtime, directory layout, state model, persistence adapter, or board interaction before the current design and checkout confirm it.
- If React and PixiJS are adopted, keep them responsible for presentation/rendering; keep merge rules and other domain operations independent of React and PixiJS. Keep presentation, domain behavior, runtime state, and persistence responsibilities separate as the chosen architecture allows.
- Design mobile-first without inferring an operating system, orientation, packaging target, or particular gesture. Consider usable touch targets, accessible labels and feedback that is not color-only, readable text, safe areas and resizing, reduced motion, and responsive board performance.
- Do not invent save formats, sync, migration/versioning policy, or backend needs. Prefer local-device persistence, but choose its technology only through an approved product decision.

## Documentation, verification, and delivery

- Follow the local documentation-maintenance and skill-authoring guidance when changing project documentation or skills. Keep each fact with its designated owner and link to it instead of copying it across instructions.
- Verify commands in the current `PROJECT_INFO.md` and checkout. Run the smallest focused checks appropriate to changed code; for documentation or skill edits, check links and stale terminology and use `git diff --check` when available. Report only checks actually run.
- Do not install packages, start a development server, create a release build, or run broad verification unless explicitly requested or clearly required by the task.
- Never commit, push, or merge without direct human authorization. Before any human-authorized commit or merge, update [versionlog.md](docs/WorkingDocs/versionlog.md) with the actual included changes and ensure the operation includes that update. Updating the version log does not authorize a commit or merge.

## Project AI rules and guidence
- The approved stack is Expo, React Native, TypeScript, Expo Router, React Native Paper, Zustand, and Expo SQLite.
- Keep React Native UI, pure domain logic, Zustand state, and Expo SQLite adapters separate.
- Follow the strict file responsibilities in [design.md](docs/WorkingDocs/design.md#code-ownership-boundaries): UI does not implement business logic; domain operations do not access persistence; `*Rules.ts`, `*Constants.ts`, and `*Types.ts` do not contain executable business logic, UI, or persistence.
- Keep domain rules and formulas deterministic, typed, named, and testable outside UI components.
- As code is organized, put code-owned domain catalogues, balance values, and deterministic game configuration in that domain's named `*Constants.ts` module. Keep technical implementation details, such as numerical tolerances and SQLite identifiers, local to their owning module.
- As public module surfaces are established, use `game/core/index.ts`, `game/index.ts`, and `ui/index.ts` as public barrel surfaces. Prefer wildcard re-exports there; keep internal leaf imports when a barrel would create a dependency cycle.
- Cloud/backend services, accounts, web release, and iOS release are deferred. Do not add them without explicit approval.
- This is early development and the game is not live. Do not add save versions, backward-compatibility layers, migrations, legacy fallbacks, or versioned persistence keys/tables. Data loss from an incompatible save is acceptable. Read and write only the current save shape; if stored data is malformed or incompatible, fail visibly or deliberately reset it. Never silently load defaults while leaving an incompatible save in place.
- Never commit or merge without a direct human request or authorization. Before any human-authorized commit or merge, update [versionlog.md](docs/WorkingDocs/versionlog.md) with the actual changes included and ensure the operation includes that update. Version-log maintenance does not itself authorize a commit or merge. Do not push, launch a development server, create a release build, or run broad verification unless the user explicitly asks or the task clearly justifies it.
- Choose verification by impact: run focused tests for the files or behavior changed. Do not run the full test suite for every change; reserve it for cross-cutting work, changes affecting many domains, or an integration/release checkpoint.
- Use focused verification and report only checks that actually ran.
- Complete the entire authorized task, including integration and appropriate verification. Do not stop for another approval or a partial status when authorization already covers the work. Ask only when essential human input, authorization, or intervention is actually required; continue independent work where possible.
- For every non-trivial task, spawn at least one subagent early and create and maintain a `task.md` tracker, following the [project router](skills/mobilegamedev-gram/SKILL.md). This is an explicit project request for subagents and delegation, even when the current user prompt does not repeat it