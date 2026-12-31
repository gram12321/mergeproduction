# MergeProduction Version Log

## Instructions

This is the historical log for meaningful MergeProduction changes. It is not a release schedule, project-status page, or evidence that a release exists. The log starts empty; inherited predecessor entries are not MergeProduction history.

Before every commit or merge directly authorized by a human, update this file with the actual meaningful changes included in that operation and ensure the update is included. This requirement does not authorize a commit or merge; separate direct human authorization is required. Editing this file during ordinary work does not itself create a history entry.

Review the exact change set instead of inferring behavior from a commit subject. Include only changes that the authorized commit or merge will contain, not unrelated working-tree edits. For a pre-operation entry, identify the exact planned commit subject or merge source; do not invent a hash. Use the actual date and change statistics when available. Use an official version tag only if one exists; otherwise write `unversioned`. Put newest entries first and keep descriptions factual and concise.

Use `NEW FILE` and `REMOVED` markers where applicable. Describe meaningful features, fixes, refactors, architecture changes, or substantial documentation changes; omit routine formatting and minor wording edits.

## Entries

These entries reconstruct the repository's existing commit history. Subjects and dates come from Git; summaries are limited to changes visible in each commit and are not release claims.

## Version unversioned - Better item icons
**Date:** 2026-12-31 | **Commit(s):** `e3724a1` (`0.00041 better icons`) | **Stats:** see Git commit

### Summary
- Updated item artwork and related visual guidance.

## Version unversioned - Item catalogue expansion
**Date:** 2026-12-31 | **Commit(s):** `2b63e3e` (`0.0004 Items expansion`) | **Stats:** see Git commit

### Summary
- Expanded item progression and supporting rules/documentation.

## Version unversioned - Prototype iteration
**Date:** 2026-12-31 | **Commit(s):** `a2ea92c` (`0.00031 Beta2`) | **Stats:** see Git commit

### Summary
- Continued the playable prototype and supporting documentation.

## Version unversioned - Prototype beta
**Date:** 2026-12-30 | **Commit(s):** `d93ce66` (`0.0003 Prototype beta`) | **Stats:** see Git commit

### Summary
- Advanced the board prototype and its UI.

## Version unversioned - UI fixes
**Date:** 2026-12-30 | **Commit(s):** `0aaa947` (`0.000231 UI fixes`) | **Stats:** see Git commit

### Summary
- Fixed prototype UI behavior and presentation.

## Version unversioned - Additional spawners
**Date:** 2026-12-30 | **Commit(s):** `a311311` (`0.00023 more spawners`) | **Stats:** see Git commit

### Summary
- Added further spawner behavior to the prototype.

## Version unversioned - Skills update
**Date:** 2026-12-30 | **Commit(s):** `1f5479b` (`x.0001 skills`) | **Stats:** see Git commit

### Summary
- Added and updated project skill guidance.

## Version unversioned - Prototype safety and typing
**Date:** 2026-12-30 | **Commit(s):** `142b31f` (`0.00022`) and `5755968` (`0.00021 typesafety`) | **Stats:** see Git commits

### Summary
- Tightened types and prototype implementation.

## Version unversioned - First prototype
**Date:** 2026-12-30 | **Commit(s):** `96ad5e3` (`0.0002 First prototype`) | **Stats:** see Git commit

### Summary
- Introduced the initial playable board prototype.

## Version unversioned - Documentation and skills setup
**Date:** 2026-12-28 | **Commit(s):** `7fdad09` (`0.00011 Init docs and skills`) | **Stats:** see Git commit

### Summary
- Established project documentation and skills.

## Version unversioned - Inherited documentation baseline
**Date:** 2026-12-28 | **Commit(s):** `bda2186` (`0.0001 Inherritaged docs`) | **Stats:** see Git commit

### Summary
- Created the initial inherited documentation baseline. This is repository history, not evidence that inherited product claims were approved or implemented.

### Entry template

```md
## Version <official tag or unversioned> - <short factual title>
**Date:** YYYY-MM-DD | **Commit(s):** <hash, exact planned commit subject, or merge source> | **Stats:** +<insertions> / -<deletions>

### Summary
- 1-3 bullets describing the intent and outcome.

### Changes
- `path/to/file` - what changed and why it matters.
- **NEW FILE:** `path/to/new-file` - purpose.
- **REMOVED:** `path/to/old-file` - reason removed or replaced.

### Notes
- Relevant limitations or follow-up notes.
```
