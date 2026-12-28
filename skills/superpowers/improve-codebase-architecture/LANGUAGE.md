# MergeProduction Architecture Language

Use the project vocabulary below when reviewing ownership. Do not force a new abstraction merely to use one of these terms.

| Term | Meaning |
|---|---|
| UI or interaction layer | Code that renders state, receives input, and issues commands, using the implementation that exists. |
| Game rule | Logic implementing outcomes defined by the approved game contract; do not infer tile-merge behavior from examples. |
| Runtime state | The current source of truth while the game is active, without assuming a particular state library. |
| Derived value | A display or convenience value calculated from source-of-truth state. |
| Persistence adapter | Storage code that owns reads, writes, and restoration when an approved persistence design exists. |
| Boundary | A responsibility split between presentation, rules, runtime state, storage, or an external system when the code or design establishes it. |
| Interface | The types, invariants, inputs, outputs, errors, and timing a caller must understand to use a module. |

## Principles

- A boundary earns its cost only when it keeps game rules testable, separates an external system, or reduces real coupling.
- Do not add pass-through wrappers, generic repositories, ports, or barrels without a concrete need.
- A good game-rule interface exposes inputs and outcomes from the approved rules, not presentation or storage details.
- Two independently useful implementations can justify an adapter boundary; a hypothetical future implementation does not.
- Treat candidate technologies as proposals until approved. Keep save policy, delivery target, and exact board mechanics open unless a current authority settles them.
- Use the current project glossary for game-domain names when one exists; do not copy terminology from unrelated projects.
