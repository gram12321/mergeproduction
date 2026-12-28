# MergeProduction Design Brief — Working Template

> **Path note:** This file keeps the historical `reboot-design-brief.md` path so existing links continue to resolve. MergeProduction is a new game, not a game reboot. This is a fillable, non-authoritative template—not an approved detailed design.
>
> [design.md](design.md) owns agreed direction and product decisions. Use this brief to prepare proposals and questions; move accepted decisions to that source of truth. [gameflow.md](gameflow.md) records implementation only after it is supported by source and verification.

## Brief details

- **Brief owner:** [Fill in]
- **Status:** [Working draft / Ready for review / Superseded]
- **Date:** [Fill in]
- **Question or feature in scope:** [Fill in]
- **Audience and intended player need:** [Fill in]
- **Related decision(s) in design.md:** [Link or “none recorded”]

Keep assumptions, proposed options, and accepted decisions distinct. Do not treat an empty field, example, mockup, or screenshot as a requirement.

## 1. Product intent and scope

- **Player need or motivation:** [Fill in]
- **Experience/promise being explored:** [Fill in]
- **Player goal and meaningful choices:** [Fill in]
- **In scope:** [Fill in]
- **Out of scope:** [Fill in]
- **How success would be observed:** [Fill in]

## 2. Platform and mobile context

- **Target platform(s) and packaging:** [Open; record a proposal and rationale without assuming web or native]
- **Target devices and screen conditions:** [Fill in]
- **Orientation and layout behavior:** [Fill in]
- **Board visibility and interaction on a phone:** [Record options and the selected proposal; board scaling is not decided]
- **Safe areas, reachability, and interruption considerations:** [Fill in]

## 3. Board, items, and merge interaction

Use the agreed concepts in [design.md](design.md); record only the proposed details for this brief.

- **Board shape and size:** [Fill in]
- **Per-tile capacity and empty tiles:** A tile may be empty or hold one item at most (see [design.md](design.md)).
- **Occupancy changes:** How and when tiles become occupied or empty, and how merges affect occupancy: [Fill in]
- **Item identity and properties:** [Fill in]
- **Merge gesture and confirmation/feedback:** [Fill in]
- **Group and adjacency eligibility:** [Fill in]
- **Input consumption and resulting item placement:** [Fill in]
- **Behavior when a merge cannot complete or space is unavailable:** [Fill in]
- **Undo, cancellation, or error behavior, if any:** [Fill in]
- **Visual, audio, haptic, or motion feedback:** [Fill in]

## 4. Progression and production/economy

- **How items enter or are produced:** [Fill in]
- **Tier sequence and progression rules:** [Fill in]
- **Pacing, limits, and player choices:** [Fill in]
- **Time-based or offline behavior, if any:** [Fill in]
- **Resources, costs, rewards, and balancing approach:** [Fill in]
- **Monetization or ads, if considered:** [State whether this is in scope; do not assume it]

Do not present illustrative rates, board sizes, item catalogs, or algorithms as requirements. Label any examples as illustrative and keep them separate from accepted decisions.

## 5. Mobile accessibility

For each item, state the intended behavior, how it will be checked, and any unresolved limitations.

- **Touch target, reachability, and alternative input:** [Fill in]
- **Screen-reader names, roles, hints, and reading order:** [Fill in]
- **Text scaling, contrast, and information not conveyed by color alone:** [Fill in]
- **Motion, animation controls, and reduced-motion behavior:** [Fill in]
- **Audio/haptic controls and feedback alternatives:** [Fill in]
- **Orientation, safe areas, and assistive-technology testing:** [Fill in]

## 6. Visual direction and asset rights

- **Art direction and visual hierarchy:** [Fill in; not established by this template]
- **Item/tile readability at intended phone scale:** [Fill in]
- **Color, animation, sound, and motion references:** [Fill in]
- **Reference material provenance and permitted use:** [Record creator, source, permission/license, and attribution requirements]
- **Shipped asset source and rights evidence:** [Fill in before reuse or release]

The user-provided colorful, dense square-tile board screenshot is inspiration only. It does not establish final art direction or rights to copy, trace, or ship its art.

## 7. Onboarding and help

- **First-session goal and teaching sequence:** [Fill in]
- **What is taught in context versus in advance:** [Fill in]
- **Skip, pause, revisit, and accessibility behavior:** [Fill in]
- **Unclear or invalid actions and their explanations:** [Fill in]

## 8. Data, privacy, persistence, and services

- **Data handled and purpose:** [Fill in]
- **What stays on device, if anything:** [Fill in whether persistence is adopted.] See [design.md](design.md) for the local-device preference; it is not a save decision.
- **Save timing, load/restore, deletion, and failure behavior:** [Fill in; no save policy is established]
- **Network, permissions, analytics, or third-party services:** [Fill in, or “none proposed”]
- **Retention, privacy, and user controls:** [Fill in]
- **If a backend is proposed, the concrete need and alternatives:** [Fill in; Supabase is only a possible future option if needed]

## 9. Risks, edge cases, and open questions

| Question or risk | Impact | Options/evidence | Owner | Status/next decision |
|---|---|---|---|---|
| [Fill in] | [Fill in] | [Fill in] | [Fill in] | [Fill in] |

## 10. Acceptance criteria and verification

Write observable criteria for the agreed scope. Identify how each will be verified and avoid implying an unselected platform or existing test suite.

| Scenario/criterion | Preconditions | User action | Observable pass condition | Verification method and target | Status |
|---|---|---|---|---|---|
| [Fill in] | [Fill in] | [Fill in] | [Fill in] | [Fill in] | [Proposed / Verified / Open] |

Consider coverage for merge eligibility and outcomes, mobile board usability, accessibility, interruption/recovery, privacy, and failure cases when they are in scope.

## 11. Review and decision transfer

- **Reviewers and date:** [Fill in]
- **Accepted decisions to transfer to design.md:** [List or “none”]
- **Unresolved questions:** [List]
- **Implementation evidence to add to gameflow.md later:** [List or “not implemented”]

This brief remains a working aid. It becomes neither product authority nor proof of implementation merely because it is completed or reviewed.
