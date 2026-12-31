# Plantation Icon Name Alignment

## Scope
Generate all plantation catalog icons for sugar, syrup, candy, and caramel sizes 1–6, and sugarcane sizes 2–6. Preserve sugarcane size 1 as requested. Match exact names in `game/core/boardConstants.ts` and the visual direction in `docs/WorkingDocs/visual-design.md`.

## Assignments
- [x] Sugarcane sizes 2–6 — delegated; sugarcane-s1 retained.
- [x] Sugar sizes 1–6 — delegated.
- [ ] Syrup sizes 1–6 — blocked: earlier agent reported two acceptable generated outputs but did not install them; retrying sizes 3–6 was attempted on 2026-12-31, and the image-generation tool reported monthly credits exhausted. No syrup files were changed by the retry.
- [x] Candy sizes 1–6 — delegated.
- [x] Caramel sizes 1–6 — delegated.

## Verification
- [x] Confirmed all 30 catalog PNGs are 320 × 320 RGBA with transparent top-left pixels. Syrup files remain the prior artwork and are not considered complete.
- [ ] Run `git diff --check` and inspect status.

## Status
Partially complete; 24 requested replacements are in place, while syrup requires image-generation credits to resume.