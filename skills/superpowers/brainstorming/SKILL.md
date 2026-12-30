---
name: brainstorming
description: Use when the user asks to explore MergeProduction tile-merge design, interaction, progression, or other unresolved product requirements before implementation.
---

# Brainstorming

Explore a product decision with the user before implementation. This is an explicit design workflow, not a gate for routine changes.

## Use When

- The user asks for ideas, alternatives, trade-offs, or a design discussion.
- A tile-merge rule, interaction, progression system, persistence policy, delivery target, or integration need is unclear enough that coding would guess at product behavior.

## Do Not Use When

- The user has asked for a narrow, clear implementation or documentation edit.
- The answer is already established in a current authoritative document or source.

## Workflow

1. Read repository instructions and the smallest relevant current design or rule context, if present.
2. Separate confirmed decisions, proposals, and open questions.
   - MergeProduction is a tile merge game, but its exact board mechanics are not established here.
   - Use [design.md](../../../docs/WorkingDocs/design.md) for the approved stack and persistence constraints; do not reopen decisions without a relevant request.
   - Detailed merge mechanics, the save shape and lifecycle, and remaining release choices may still be open.
3. Resolve questions from the repository and current authorities first. Group independent material open choices into one concise request with a recommended default for each; ask sequentially only when an answer determines the next question.
4. Present the smallest useful set of options with player impact, implementation impact, and a recommendation.
5. Record durable approved decisions in their current owning document when requested or appropriate. Do not turn a proposal or brainstorm into an implementation claim.
6. Do not implement, commit, create implementation plans, or use browser mockups unless the user asks for that work. Follow applicable project orchestration requirements for substantial work when the host permits them; do not force delegation or a tracker for a trivial lookup or one-read task.

## Design Checks

- Do not invent board mechanics, tile values, merge outcomes, progression, monetization, save behavior, or offline rules before the user approves them.
- Include accessibility, input feedback, and repeated-input responsiveness when relevant to the chosen delivery target.
- Keep rules, UI, runtime state, and persistence responsibilities distinct; follow the approved stack instead of introducing an unapproved framework or storage provider.
- State unresolved choices explicitly rather than filling them with assumptions from unrelated projects.

## Output

End with confirmed decisions, open questions, and the smallest next action. If the user approves a substantial implementation, use `../writing-plans/SKILL.md` only when a written multi-step plan is actually needed.
