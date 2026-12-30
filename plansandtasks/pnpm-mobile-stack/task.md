# pnpm mobile-stack dependency setup

## Scope and ownership

Install the approved Expo, React Native, TypeScript, Expo Router, React Native Paper, Zustand, and Expo SQLite stack with pnpm. Do not implement gameplay, introduce backend/cloud services, start a development server, build a release, or alter unrelated work. The previous PixiJS proposal is not the approved stack.

- **Dependency installation — `mobile-dependencies` agent:** created the package manifest, pnpm lockfile and workspace configuration; installed dependencies and checked compatibility. **Status:** complete.
- **Documentation and integration — orchestrator:** owns this tracker, `.gitignore`, directly affected project documentation, and final verification. **Status:** complete.

## Checks and integration

- Baseline: no manifest, lockfile, application, or tests; the pre-existing deletion of `docs/WorkingDocs/reboot-design-brief.md` is outside this task and will be preserved.
- Reconciled the design authority, relevant active skills, and directly affected documentation with the approved mobile stack; documented installed files and verified commands without claiming gameplay exists.
- Installed direct stack versions: Expo 58.1.5, React 19.3.0, React Native 0.88.2, Expo Router 58.1.2, React Native Paper 5.15.5, Zustand 5.1.1, Expo SQLite 58.0.20, TypeScript 6.0.3; see the manifest and lockfile for the complete resolved graph.
- On Windows with Node 26.15.1 and pnpm 12.29.0, verified `pnpm install --frozen-lockfile --offline --state-dir .pnpm-store\state`, `pnpm peers check`, `pnpm exec expo install --check`, and `pnpm exec tsc --version`. A Node resolution check found all 23 dependencies then declared. The agent also ran `pnpm install --state-dir .pnpm-store\state`. Expo's check validates SDK package versions, not an app or device.
- `pnpm ignored-builds` reported that it could not identify `node_modules`, despite the directory being present. The agent traced this message to absent `ignoredBuilds` metadata and found no builds requiring approval in the metadata and installed packages. The optional `expo-sqlite` agent skill remains unapproved; this does not prevent package installation.
- After the user's subsequent welcome-screen request, the orchestrator added SDK-compatible `expo-system-ui` 58.0.7 for system appearance. A clean, separate offline installation using the project-local store and cache then installed 506 packages and resolved representative core dependencies; the temporary directory was removed. An initial attempt without redirecting the cache failed because metadata was missing in the temporary directory; the corrected attempt passed.
- Verified edited skill frontmatter, generated-directory ignore rules, and focused planning/board-guidance scenarios. A local-link check checked 94 links in 18 changed Markdown files and found only three references to the pre-existing deleted `docs/WorkingDocs/reboot-design-brief.md`; the links already existed in `HEAD`, and the deletion is preserved.
