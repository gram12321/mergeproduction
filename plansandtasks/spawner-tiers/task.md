# Spawner tiers

- [x] Inspect project instructions, design authority, and current spawner implementation.
- [x] Confirm five named levels, same-kind/same-level merges, and scaling direction with the user.
- [ ] Add typed spawner tier definitions, display names, scaling, and deterministic merging.
- [ ] Add focused domain tests and run the narrow checks documented by the project.
- [ ] Update implementation evidence in `docs/WorkingDocs/gameflow.md` and close this tracker.

Scope: spawner progression only; existing purchase mechanics and unrelated economy/UI behavior are out of scope. Five levels per kind; same-kind, same-level pairs advance one level; max-level pairs cannot merge. Level 1 values remain unchanged; each level adds one capacity, reduces recharge interval by 10%, and weights output odds 1.25× per item-tier/size step above base. Merged spawners preserve destination charge and recharge state.
