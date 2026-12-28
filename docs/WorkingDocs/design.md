# Product Direction

This document records approved product decisions and open questions, not implementation claims. See [gameflow.md](gameflow.md) for source-confirmed behavior.

## Confirmed direction

- MySquashPlayer is a mobile-first, local-first, single-player Android squash career simulation.
- Design for portrait phones first. Use Expo, React Native, TypeScript, Expo Router, React Native Paper, Zustand, and Expo SQLite.
- Backend services, accounts, cloud sync, iOS, and web release are deferred without explicit approval.
- This project is early development and not live. Old saves are intentionally unsupported: do not recover or translate them, or add save versions, migrations, legacy fallbacks, or compatibility layers. Read only the current save shape. Malformed or incompatible data must fail visibly or be deliberately reset, never silently replaced while retained.
- **The Long Rally** is the approved product direction: a fictional, continuous squash career with a living shared tour, meaningful preparation and scheduling choices, persistent rivals and a chronological Rally Ledger. The [Long Rally brief](reboot-design-brief.md) describes the approved experience and intended MVP in detail; it is not evidence that these features are implemented. Where implementation differs, [gameflow.md](gameflow.md) describes the current game.
- Time is player-driven through daily manual advances in a continuous calendar beginning 1 January 2026; no offline time passes. Weekly Plan, Competition and Review phases remain, with one focus choice per seven-day game week. Tournament windows are scheduled over dated game days, with application deadlines, admission/draw, qualifying and main-draw rounds each assigned explicit dates. Same-day hero matches interrupt progression; events remain week-aligned and seasons contain exactly 52 game weeks. Hero and NPCs share the tour and core rules. Preparation includes training, recovery and scouting; events use applications, rank-based admission, waitlists, qualifying where applicable, seeded knockout draws, byes and walkovers. A disclosed reserved place in a recurring free local event prevents financial dead ends. Fees and placement prizes form the initial economy.
- Career, Circuit and People are the intended portrait-phone destinations. The player can inspect decisions, scores, draws, rankings, profiles and the Ledger; point, game and match progression present the same underlying match at different speeds. The personal courtside-notebook and modern-broadcast visual direction, accessibility, and offline interruption and resumption are described in the brief.
- The initial three trainable skills (Technique, Movement and Composure) and starting profiles are **provisional**; expanded skills and the real match simulator design are deferred. Use a basic, replaceable simulation in the meantime: point odds use a simple provisional aggregate of the three skills so improvement can affect matches. Do not treat this as a final skill mapping or prescribe detailed skill relationships, advanced simulation, or final effects of energy or intent. Match intent may be presented as a clearly labeled placeholder; do not imply an unimplemented tactical effect or causal explanation.
- Generate an initial ranking, then use primitive Elo-style rating changes based on match results for both hero and NPCs to test performance-driven ranking movement. Publish consistent ranking snapshots for admission, seeding and historical views. Elo constants are illustrative and subject to playtesting; the detailed ranking system, including its final model and rules, is deferred.
- This is approved product direction, not a claim that the current loop, interface, simulator or ranking implementation matches every detail. Balance and implementation details require playtesting.

## Code ownership boundaries

- Organize gameplay by domain. Deterministic operations and queries own business logic, validation and state transitions; cross-domain coordination orders operations without owning their detailed rules.
- UI owns rendering, interaction, presentation formatting and presentation state. It consumes domain results and sends commands, not business calculations or validation.
- Zustand and application coordination own runtime state, commands and save lifecycle orchestration. Persistence adapters own serialization, stored-data validation and storage access. Domain operations do not access persistence or UI.
- Domain `*Constants.ts` files hold runtime catalogues, balance values and declarative configuration. `*Types.ts` files hold type declarations. `*Rules.ts` files, if used, contain declarative rule definitions only. None contains executable business operations, UI or persistence.

## Open design questions

The real match simulator, final skill set and skill-to-match mapping, expanded skills, and detailed ranking system remain open. Rates, balance and the implementation details of the approved direction require playtesting. Longer-term career mechanics beyond the brief also remain open. See [gameflow.md](gameflow.md) for what is currently implemented.
