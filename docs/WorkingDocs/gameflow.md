# Gameplay Flow and Implementation Evidence

This page owns source-confirmed gameplay flows, runtime state and persistence behavior, and verification evidence. [design.md](design.md) owns product decisions; [CONTEXT.md](CONTEXT.md) owns agreed terminology.

## Current status

No application, package manifest, implemented gameplay or gameplay source, established save policy, or test suite currently exists. There are no source-confirmed gameplay flows or save/restore behaviors to report. Product concepts and examples are not implementation evidence; do not infer behavior from the design brief or candidate architecture.

The design-level capacity concept in [design.md](design.md) is at most one item per tile, and tiles may be empty. How and when tiles become empty or occupied, and how a merge changes occupancy, are not settled or implemented. This is not implemented gameplay.

## Evidence guidelines

- Separate a product decision from implemented behavior. Link decisions to [design.md](design.md); do not use this page to approve new mechanics.
- Describe current behavior only when backed by the current source. Record repository-relative source paths and relevant symbols or ranges.
- Record automated verification with the exact test path or command, result, and date. Do not claim a test or check that was not run.
- Record interactive verification with the build/revision, target and device or emulator, reproducible steps, result, and date. A design document or screenshot alone does not establish runtime behavior.
- Mark missing, incomplete, or unverified behavior plainly. Keep known limitations beside the flow they qualify.

## Source-confirmed flow template

Copy this section when an implemented flow is ready to document. Replace each prompt with evidence, or mark it **not implemented**, **not verified**, or **not applicable**. Do not fill it from a proposal.

### [Flow name] — [implementation status]

- **Related product decision:** [link to the relevant design.md section, or “none recorded”]
- **Entry point and preconditions:** [source-confirmed state and conditions]
- **User action or input:** [what the user does, including validation]
- **State transition:** [before/after state and rule, with source references]
- **Presentation and feedback:** [what the UI/renderer displays, with source references]
- **Persistence effects:** [what is written, when, or “none”; include source references]
- **Interruption and relaunch:** [observed behavior and evidence, or “not verified”]
- **Failure handling and recovery:** [trigger, user-visible result, retry/reset/restore behavior, and source evidence]
- **Automated verification:** [test path, exact command, result, and date; or “none”]
- **Manual/device verification:** [build/revision, target/device, steps, result, and date; or “not run”]
- **Known gaps:** [unimplemented paths, assumptions, and limitations]

## Verification record template

Use focused checks that match the flow being documented. Keep expected behavior linked to a decision and actual behavior linked to evidence.

| Date | Build/revision | Target/device | Scenario | Source/test/check and exact command | Result and limitations |
|---|---|---|---|---|---|
| [Fill in] | [Fill in] | [Fill in] | [Fill in] | [Fill in] | [Fill in] |

## Persistence, failure, and restore

There is no established save policy or persistence implementation. Do not claim that progress is saved, autosaved, synchronized, or recoverable.

When persistence is implemented and verified, document these facts from source and checks:

- Data/state that is persisted and the save trigger/write behavior.
- The load and restore path, including what happens after interruption or relaunch.
- Read/write failures and malformed or incompatible data: user-visible behavior and available recovery actions.
- Retry, reset, and data-loss behavior, if implemented.
- Evidence for each claim: source paths, relevant tests and exact commands/results, and any device checks.

If any behavior remains undecided or untested, say so explicitly rather than filling the gap with a proposed policy.
