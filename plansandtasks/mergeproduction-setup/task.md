# MergeProduction setup — research and task tracker

## Goal and constraints

Replace inherited MySquashPlayer guidance with an accurate, usable starting point for MergeProduction. The user describes a mobile-first 2D merge game with a tiled workspace (20 × 20 is an example), capacity for at most one item per tile, and merging two or more identical items into a higher tier. Exact merge interaction, grouping, and output rules are not yet decided. The likely stack is pnpm, React, TypeScript, PixiJS, and Zustand, with local-device persistence preferred and Supabase only if needed; treat these as proposed rather than implemented or finalized.

This setup covers research, planning, documentation, skills, and investigation/reset of stale Graphify output, not game implementation. Do not copy predecessor game facts, graphics, or 3D-specific assumptions into this project as current requirements. Distinguish approved user direction, tentative choices, unknowns, and implementation evidence.

## Research assignments

- [x] Verify read access to local ClickerChess and the VisualIdle GitHub repository. Owner: orchestrator. Result: directory and Git checkout accessible; VisualIdle metadata and source tree accessible through `gh`.
- [x] Research ClickerChess skills and transferable 2D/mobile workflows. Owner: `clicker-skills-research`. Result: its Pixi skill is guidance, not a tested integration; reusable ideas include renderer/domain separation, Pixi lifecycle and cleanup, responsive input coordinates, semantic controls, and focused browser checks. Avoid Three.js/Blender assumptions and importing artwork or code without clear reuse terms.
- [x] Research ClickerChess documentation, code, architecture, and templates. Owner: `clicker-docs-research`. Result: verified React/browser and Three.js implementations, semantic board, responsive layout and pointer-cancel patterns; its 3D pipeline, browser persistence and chess rules are not MergeProduction requirements. Its source and docs sometimes disagree, so follow source-based evidence.
- [x] Research VisualIdle skills and graphics workflows. Owner: `visualidle-skills-research`. Result: the actual React/DOM + Pixi project separates rules, scene input/rendering and React UI; its asset map and lifecycle are useful patterns. Its hex camera, idle systems and some prototype art are unsuitable for direct reuse; its copied prototype art is explicitly private-prototype only.
- [x] Research VisualIdle documentation, architecture, and implementation. Owner: `visualidle-docs-research`. Result: verified Pixi/React browser implementation, typed assets, pointer/resize boundaries, custom state and localStorage with focused tests. No claim of device, pinch, or complete accessibility coverage; avoid its hex/idle logic and copy-restricted assets.
- [x] Research official PixiJS guidance for mobile 2D rendering, input, and assets. Owner: `pixi-official-research`. Result: official v8 guidance supports separating resize from scene layout, converting input into board-local coordinates, explicit cancellation/cleanup, shared texture ownership, and profiling on real target devices; these are version-scoped recommendations, not an installed stack.
- [x] Audit inherited MergeProduction documentation and instructions. Owner: `destination-docs-audit`. Result: all old product/implementation facts require removal or replacement; retain fact ownership and useful process guidance, with accurate blank templates.
- [x] Audit inherited skills and Graphify state. Owner: `destination-skills-audit`. Result: inspected 20 skill entry points, several of which contained squash/native assumptions; six tracked Graphify artifacts refer to the predecessor checkout and there is no graph.json. There are no active Graphify hooks; no local CLI is available.

Research source snapshots: ClickerChess HEAD `c399b5e3ba58f74cf95832fc99387d68fd6f1e8a` (its working tree has user changes, including some inspected documentation, and was not modified); VisualIdle default-branch commit `ebf491817c6c0f8c6a753f76d0b661c23b38c521`.

## Planned integration and delegated work

- [x] Synthesize the research, record source-specific findings and decide what to adapt, import, omit, or leave undecided. Owner: orchestrator; completed initial synthesis. Primary-source checks confirmed VisualIdle's cited commit pins PixiJS 8.22 and React 18.3, and verified the ClickerChess Pixi skill is candidate-only guidance. These are reference-project facts, not MergeProduction dependencies.
- [x] Write an evidence-linked research snapshot and reusable templates. Owner: `research-synthesis-write`; result: a dated source comparison with pinned VisualIdle revision, local-only ClickerChess revision, mobile/Pixi limitations, reuse cautions, open questions and future templates. Integration corrected the VisualIdle mobile-test summary and removed unavailable ClickerChess remote revision links.
- [x] Rewrite the project authority and router. Owner: `authority-router-update`; result: explicit orchestrator-first default, host limitations, correct tile capacity, read-only tracking, specialist routing, and exclusive file ownership for concurrent edits. Integrated and scenario-reviewed.
- [x] Rewrite product decisions, glossary, gameflow and design-brief template. Owner: `product-docs-update`; result: four core documents rewritten; integration reconciled empty-tile language and the local-persistence preference.
- [x] Rewrite documentation process and clean predecessor history/plans. Owner: `doc-process-update`; result: ownership/workflow and version-log template rewritten, three inherited old-game task records removed. Links and dated status reconciled.
- [x] Rewrite README and current repository inventory. Owner: `readme-inventory-update`; result: no phantom app or setup commands; links cover the completed guides and research.
- [x] Clean generic inherited workflow skills. Owner: `workflow-skills-update`; result: 18 files adapted while preserving generic workflows and host-aware delegation; integration refined the delegation example and local-persistence wording.
- [x] Clean technology and documentation-maintenance skills. Owner: `technology-skills-update`; result: adapted JS/TS and documentation guidance, removed inherited product/SQLite assumptions from the conditional Supabase skill, and avoided calling the new project hypothetical.
- [x] Create PixiJS lifecycle/input skill. Owner: `pixi-skill-create`; result: version-gated Pixi guidance for transforms, async teardown, shared resources and focused checks. Integrated, including non-prescriptive orientation wording.
- [x] Create 2D asset/art skill. Owner: `art-skill-create`; result: covers art brief, readability, rights, sprite/atlas lifecycle and evidence checks. Integrated and scenario-reviewed.
- [x] Create a visual-direction and asset-handoff documentation template. Owner: `graphics-docs-update`; result: fillable mobile art brief, visual quality checks, provenance and explicit rights gate. Integrated and linked from the documentation workflow.
- [x] Create mobile merge-board interaction skill. Owner: `board-ux-skill-create`; result: explicit decision checklist, mobile/accessibility alternatives and scenario tests without fixing open mechanics. Integrated with the correct capacity semantics and scenario-reviewed.
- [x] Reset confirmed stale Graphify caches safely. Owner: `graphify-reset`; result: removed the six clean tracked predecessor-generated cache files; added a narrow `/graphify-out/` ignore rule. No current graph or usable local CLI exists, so no rebuild was attempted; removed files remain in Git history.
- [x] Exercise the rewritten router and new skills against orchestration, trivial-task, unresolved-rule, Pixi touch, and art-rights scenarios. Owner: `skill-pressure-test`; result: all five fresh-context scenarios pass after clarifying exclusive file ownership and shared-contract coordination for parallel edits. Scenario review only; no application or device tests exist.
- [x] Integrate all edits, review cross-links and consistency, run focused documentation/skill checks, and record actual results. Owner: orchestrator. Baseline: this checkout had no `package.json`, lockfile, app/source directory, tests, or `.gitignore`; a narrow `.gitignore` was added only for generated Graphify output. No runnable app commands or implemented components were invented.

## Decisions and open questions

- Confirmed: local-first preference; each board tile can hold an item (at most one); two or more identical items can merge into a higher-tier item; mobile-first 2D direction.
- Illustrative, not final: a 20 × 20 board.
- Proposed, not implemented or finalized: pnpm, React, TypeScript, PixiJS, Zustand, and local-device persistence; Supabase only if a future need justifies it.
- Undecided: merge grouping and gestures, output placement and tier progression, board sizing/viewport, art direction, delivery targets, persistence technology, backend, and economy details.
- Visual input: the supplied screenshot illustrates a densely populated, colorful square-tile merge board. It is a reference for discussion, not an approved layout, asset source, proof of licensing, or a decision overriding the 20 × 20 example. No image/model assets are tracked under the inherited docs or skills.

## Verification

Baseline: a Node.js scan found 76 tracked Markdown files and 22 candidate unresolved local links, including inherited plan links; examples and non-HTTP URI schemes can cause false positives. A tracked-file search found `MySquashPlayer` in 28 files, `Expo SQLite` in 20, and `React Native` in 14. `python` was unavailable, so Node.js was used for local checks.

Completed checks (2026-12-28):

- A Node.js scan of the completed workspace checked 79 Markdown files, 93 local links and 23 skill frontmatters; no missing local paths or heading anchors were detected. This is a lightweight Markdown scan, not a full parser or remote-link checker.
- All 16 specialist skill routes in the router resolve. A separate metadata check found 23 valid, uniquely named skill entry points within the defined description and length limits.
- An independent fresh-context evaluator applied five scenarios: substantial delegation with exclusive file owners, a trivial isolated lookup, undecided merge rules, scaled Pixi mobile input, and screenshot/asset rights. All passed after clarifying shared-file coordination; this was a written-guidance scenario review, not an app or device test.
- The complete tracked diff passed `git diff --check`. A separate Node.js check covered all 43 modified or new text files, including untracked deliverables, for trailing whitespace, final newlines and unexpected binary content.
- Tracked active docs/skills contain no selected predecessor game/stack terms. Repository-wide review found those terms only in this historical task record. Searches found no always-occupied tile, nonexistent pnpm command, or falsely installed-stack claim.
- Confirmed the VisualIdle manifest and representative browser tests against the cited commit. ClickerChess references point to its local checkout because the local HEAD SHA was not available via the GitHub commit API; independently verified five cited working-tree files match local HEAD. No fetch or push was performed. All 15 revision-specific VisualIdle citations in the research remain pinned.
- Confirmed there is no current Graphify graph, the ignore rule matches only the intended generated output, and no Graphify CLI was available. No graph was generated or verified.

No game code, dependencies, app test suite, build, server, device test, or release was created or run. The screenshot and referenced projects were research inputs only; no reference art or code was copied. The version log remains an empty MergeProduction template because no commit or merge was requested.
