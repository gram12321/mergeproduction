---
name: mobilegamedev-gram
description: Default MergeProduction router for research, product decisions, mobile merge-game UX, implementation, documentation, and verification.
---

# MergeProduction Project Router

Use this existing router for MergeProduction work. Read [AGENTS.md](../../AGENTS.md) first; it is the canonical project authority. This skill routes work and does not establish product decisions or implementation status.

## Project authorities and evidence

- The project is a new 2D mobile-first merge game. Each tile can hold at most one item; tiles may be empty. Two or more identical items can merge into a higher-tier item; 20×20 is illustrative only. Do not infer exact board dimensions, merge mechanics, input gestures, progression, packaging, platform, or persistence from that seed.
- [design.md](../../docs/WorkingDocs/design.md) owns product decisions and open questions. [gameflow.md](../../docs/WorkingDocs/gameflow.md) owns source-confirmed implementation status. [PROJECT_INFO.md](../../docs/WorkingDocs/PROJECT_INFO.md) owns confirmed repository layout and commands.
- [visual-design.md](../../docs/WorkingDocs/visual-design.md) is supplemental guidance for visual direction, art assets, and provenance. Product decisions remain in `design.md`.
- pnpm, React, TypeScript, PixiJS, and Zustand are candidates, not proof of an approved or installed stack. Local-device persistence is preferred, but its technology is undecided. Keep Supabase/backend guidance dormant unless a concrete future need receives explicit approval.
- Do not carry predecessor-project decisions or implementation into this project. A plan or visual reference is not implementation evidence; verify behavior in current source and appropriate tests or device checks.

## Research and navigation

For substantive work, read the relevant current owner documents and inspect the actual checkout before proposing files, commands, dependencies, SDKs, or implementation claims. Separate approved decisions, unresolved questions, plans, and source-backed behavior. Research the relevant area rather than unrelated project history.

If `graphify-out/graph.json` and an already available Graphify tool are present, Graphify may be used as optional navigation for cross-file questions. Verify its results against current source. Do not install Graphify, silently use hosted/external services, claim automatic hooks or document synchronization, or block work when it is unavailable; use ordinary repository search instead.

## Mobile interaction and quality

- Design for mobile use without assuming a specific OS, orientation, packaging target, board size, or gesture.
- Make controls touch-usable; provide accessible labels and feedback that does not depend on color alone; consider readable text, safe areas, resizing, and reduced motion.
- Keep repeated board interactions responsive and avoid unnecessary rendering or persistence work. Measure against the chosen runtime instead of assuming a particular renderer or device behavior.
- Keep merge rules independent of UI/rendering if React or PixiJS is adopted. React/Pixi are presentation/rendering layers, not authorities for game rules.

## Orchestration and completion

- Nearly all substantive prompts should be orchestrated: research relevant context first and delegate most substantive work to bounded, independent subagent slices when it can be separated. Assign exclusive file ownership for concurrent edits; explicitly coordinate any shared contracts or files before concurrent work begins. Integrate contributions, verify, and complete the task. This is the default, not merely a suggestion.
- Prefer GPT-6 Luna for suitable subagent work when available and permitted. Respect host/tool restrictions. Do not delegate a truly trivial isolated task or a single continuous trace that should be followed directly. If delegation is unavailable or prohibited, continue directly and report the material limitation; never claim delegation that did not occur.
- Maintain a task-specific tracker for non-trivial work. When repository edits are in scope, use `plansandtasks/` unless explicit scope or host/tool restrictions forbid a repository tracker. For read-only research or review, use the host-provided session workspace rather than making project edits just for tracking; note if that workspace is unavailable. Trackers are not product authorities; respect explicit exclusions. Do not use the superseded `docs/WorkingDocs/plans/` path.
- Check that each specialist skill file exists before following it. If a separately authored game-specific skill is not yet available, continue with this router and report the gap rather than claiming it was used.

## Specialist routing

| Work | Skill | Trigger |
|---|---|---|
| Trivial isolated task | `../toolsskills/small-steps/SKILL.md` | Only work too small to benefit from orchestration. |
| Product or interaction options | `../superpowers/brainstorming/SKILL.md` | The user asks for options or needs a decision among unresolved choices. |
| Approved multi-step plan | `../superpowers/executing-plans/SKILL.md` | A written plan is approved for execution. |
| Difficult defect | `../superpowers/systematic-debugging/SKILL.md` | A bug, regression, or failed check needs diagnosis. |
| Deep or intermittent defect | `../superpowers/diagnose/SKILL.md` | The ordinary debugging loop cannot isolate it. |
| Test-first change | `../superpowers/tdd-gram/SKILL.md` | The user requests TDD or a fail-first cycle is appropriate. |
| TypeScript implementation | `../best-practices/js-ts-best-practices/SKILL.md` | TypeScript is selected and the task changes code, state, or persistence. |
| Architecture review | `../superpowers/improve-codebase-architecture/SKILL.md` | The user requests an architecture review or focused cleanup. |
| Merge-board UX | `../best-practices/merge-board-ux/SKILL.md` | Board layout, input, feedback, accessibility, or merge readability is in scope. |
| 2D game art | `../best-practices/2d-game-art/SKILL.md` | Visual language, 2D assets, or art production is in scope. |
| Pixi 2D rendering | `../best-practices/pixi-2d/SKILL.md` | Evaluate or prototype PixiJS as a candidate renderer, or work on an implementation that uses it. Before relying on APIs or adding dependencies, verify the chosen stack and exact PixiJS version in the current checkout; if they are not established, do not assume them or install anything. |
| Approved Supabase work | `../best-practices/supabase-best-practices/SKILL.md` | Dormant unless a concrete backend need has explicit approval. |
| Documentation maintenance | `../toolsskills/documentation-maintenance/SKILL.md` | Project documentation is created, revised, moved, or cleaned. |
| Skill authoring | `../toolsskills/writeskills-gram/SKILL.md` | A local skill is created, edited, or verified. |
| Behavior-preserving code cleanup | `../toolsskills/code-cleanup/SKILL.md` | The user requests scoped code cleanup or simplification. |
| Parallel agent workflow | `../superpowers/dispatching-parallel-agents/SKILL.md` | Independent delegated slices need coordination. |

Use one matching specialist workflow unless the task genuinely needs more. Never introduce a backend, runtime, renderer, or dependency merely because a related skill exists.

## Verification and delivery

- Confirm available scripts and tools in the current `PROJECT_INFO.md` and checkout before running them. For code, use the smallest focused checks that cover changed behavior; do not run broad tests by default.
- For documentation or skill changes, check local links, stale or duplicated claims, and `git diff --check` when available. Report only checks actually performed.
- Do not install packages, start a development server, create a release build, or run broad verification unless explicitly requested or clearly required. Never commit, push, or merge without direct human authorization; follow the version-log requirement in `AGENTS.md` before an authorized commit or merge.
