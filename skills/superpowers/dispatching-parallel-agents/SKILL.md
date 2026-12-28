---
name: dispatching-parallel-agents
description: Use when two or more independent development, research, documentation, or design tasks can proceed in parallel with bounded ownership.
---

# Dispatching Parallel Agents

Use parallel agents to shorten independent development or research work when the host and applicable instructions permit it. The primary agent remains responsible for decomposition, integration, verification, and the final result.

## When To Use

Follow the current project router's orchestration guidance, subject to user authorization and host/tool constraints. Use this parallel workflow when all of these are true:

- Agent delegation is permitted and available.
- At least two tasks are genuinely independent.
- Each task has a bounded goal and a clear output.
- Each implementation task has exclusive file ownership.
- No task needs another task's result before it can begin.

Good candidates:

- Independent research on named technical options that the user has asked to evaluate; keep recommendations distinct from approved decisions.
- Separate read-only audits of unrelated documentation or subsystems.
- Independent design proposals for distinct game systems.
- Implementation slices with non-overlapping files after interfaces and ownership are already defined.

## Do Not Use

Do not force parallel work for a trivial lookup or one-read task, or split work that has no independent outcomes. If substantial work needs orchestration but cannot be split into independent implementation, assign a bounded read-only investigation or review only when delegation is authorized and available; otherwise report the limitation and proceed within the assigned scope. If host policy does not permit delegating a short review, keep it with the primary agent; never route around that restriction.

- Requirements, interfaces, terminology, or architecture are still being decided.
- Tasks edit the same files, database schema, router, shared types, or package configuration.
- One task's result determines another task's implementation.
- The work is small enough for one agent to finish faster than coordination would.

## Workflow

1. Split the work into independent outcomes, not arbitrary file groups.
2. State file ownership, interfaces, constraints, and expected output for each agent.
3. Give research agents read-only scopes and ask for evidence, trade-offs, and a recommendation.
4. Give implementation agents exclusive files and prohibit unrelated refactors, commits, package changes, and edits outside their scope.
5. Confirm that the host supports delegation and that the caller is authorized to launch agents; do not claim an assignment was delegated if it was not.
6. Run agents concurrently only after verifying that their scopes do not overlap.
7. Review every result, reconcile conclusions or contracts, inspect the combined diff, and run the smallest relevant integration verification.

## Agent Prompt Template

```text
Goal: <one independent development or research outcome>

Scope:
- Own/read only: <exact files, directories, or sources>
- Do not touch: <shared files and out-of-scope areas>

Context:
- <relevant project decision or interface>

Output:
- <research findings, proposed design, or implemented change summary>
- <verification performed and result>

Constraints:
- Do not commit or change package configuration.
- Do not make unrelated refactors.
```

## Integration Rules

- The primary agent alone changes shared contracts, resolves disagreement, and combines overlapping conclusions.
- Treat research findings as input, not as an approved decision.
- Re-run verification after integration; parallel agents cannot verify the combined result independently.
- Report each delegated scope and any unresolved conflict to the user.

## Example

For a substantial, user-approved tile-merge feature with settled rules and interaction contracts, one agent could own the rule-side implementation and its domain tests while another owns the separate input/presentation slice and its UI tests. After inspecting the repository, give each exact, disjoint files; neither scope may include shared contracts or depend on the other's result. Both follow the approved brief, and the primary agent integrates and verifies the combined work. Do not delegate a one-read check or short review when the host disallows it.

For implementation, delegate only slices with settled contracts and exclusive file ownership. Do not split work around undecided tile rules, delivery targets, or persistence semantics.
