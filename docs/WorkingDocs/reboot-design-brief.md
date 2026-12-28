# MySquashPlayer reboot: The Long Rally

**Status: approved product direction, not evidence of implementation.** [Product Direction](design.md) is the decision authority; [implemented gameplay](gameflow.md) describes the current game. Real match simulator design, expanded skills and the detailed ranking system are deferred. The initial three skills are provisional; use a basic replaceable simulator and primitive Elo to test ranking movement. Values and examples throughout are illustrative, not validated balance or final rules.

### Research provenance and limits

A selective source review of the [predecessor](https://github.com/gram12321/prosquashplayer) found tournament decisions, match reports and an evolving circuit worth considering; its [technical notes](https://github.com/gram12321/prosquashplayer/blob/6c890f2f112a5e376009bdf96ef656a5e64ac500/docs/AIAgentGameInfo.md) describe training and progression as not yet implemented. Its README and technical notes do not consistently characterize their status. This was not a playtest, and this direction is not an attempt to recreate that game. The current [README](../../readme.md), [product direction](design.md), and [implemented gameplay](gameflow.md) were also consulted as context, not as evidence that the new design is already built. Implementation details and balance need playtesting; explicitly deferred designs need separate decisions.

## 1. The promise

**One career. A living circuit. Every week is a trade.** The Long Rally is a portrait-phone squash career simulator about learning when to push and when to leave something in the tank. The player builds a hero from a local hopeful into a recognizable name on a continuously moving fictional tour. A win is not just a bigger number: it changes who notices you, which draws you can reach, and which rivals you meet again.

The distinctive device is the **Rally Ledger**: a compact, chronological record of choices and consequences. “Skipped the Coastal Open to sharpen movement; beat its finalist three weeks later” is more interesting than a list of stat increases. A season is a chapter, not a reset. Rivals keep playing when the hero rests; rankings change with results, and the next tournament is always approaching.

### Design pillars

1. **A career, not a treadmill.** A bounded weekly decision has visible opportunity costs; there is no mandatory daily chore or real-time timer.
2. **Squash is legible drama.** The player can watch points, jump through a game or resolve a match, with the same underlying result at every speed; explanations must not invent simulated causes.
3. **A shared, credible tour.** Hero and NPCs enter the same events, play by the same scoring and ranking rules, and carry the same consequences.
4. **Small screen, big context.** The next decision is immediately clear; depth is one tap away, never required to understand an outcome.
5. **Offline by default.** The career moves only when the player advances it. No accounts, backend, cloud, web release or iOS release is part of this direction.

### Player fantasy and boundaries

The player directs one hero's preparation and schedule, with broad match intent presented as a placeholder for future design; they do not steer a racket in real time. There is no gacha, ad-driven energy, social obligation, or guaranteed championship. The tour is fictional for MVP. Licensed or otherwise authorized real-world player simulation is a later goal, not a premise that real names, likenesses or data are freely usable.

## 2. Career loop and first session

**Loop:** inspect the next week and the field → choose one weekly preparation focus and optionally apply to one event → see admission and draw when published → play or fast-forward scheduled matches → review consequences in the Ledger → advance to the next decision. Repeat across 52-week seasons; the tour never pauses for the hero.

### First ten minutes

1. Create a hero: name, pronouns/display label, country and hometown; choose one of three balanced starting profiles: **Retriever**, **Shotmaker**, or **Competitor**. Profiles redistribute a fixed provisional skill budget; none is presented as objectively best. Names and places are cosmetic except that hometown events are highlighted, not given an unexplained match bonus.
2. A short illustrated card explains games to 11, win by two; best of five games. A simulated three-point demonstration can be skipped. It is not a real career match and consumes no career randomness.
3. Show a seeded fictional tour, the hero's provisional ranking, starting funds, current condition and a free local event opening next week. Guide the player through choosing a preparation focus and applying; explain that an application is not acceptance.
4. Advance to admission, show the locked field and draw, then present the first match. Offer **Point**, **Game** and **Match** progression with a persistent explanation that speed never changes the underlying outcome. Afterward show the score, factual result and next choice; do not claim a simulated cause the placeholder cannot support. The tutorial is optional and its state survives an interruption.

No forced victory or artificially weakened first opponent. A loss still presents the result and gives a meaningful next step. A player can skip the tutorial without missing a required mechanic.

## 3. Time, decisions and example season

### Calendar model

A season contains exactly 52 numbered weeks. The in-game calendar starts on 1 January 2026, with seven dates per game week; see [design.md](design.md) for the approved calendar model. Time is virtual, manual and independent of device date: closing the app or waiting offline advances nothing. Each advance moves one day, processing scheduled competition work and stopping for actionable hero matches. Plan, Competition and Review remain checkpoints within the weekly loop. Events may overlap or span multiple weeks.

At Plan, choose exactly one weekly focus: **Train**, **Recover**, or **Scout**. A confirmed tournament week permits only Recover or Scout; training requires an uncommitted week. No selection defaults silently: a player must choose, or explicitly select the recommended Recover option. Scouting reveals available recorded opponent information and changes no hidden skill; do not imply tendencies the placeholder does not model. The same choice is available to NPCs through a deterministic policy.

Applications can be edited until the event deadline. Each participant may hold only one application or active commitment per overlapping event window. The calendar blocks conflicting applications and explains the overlap. Withdraw before the deadline freely; after acceptance the entrant may withdraw before their next match, causing the walkover rules below. A missed deadline means no application, not automatic enrollment. Show deadlines as in-game dates, not wall-clock dates.

### Illustrative first season

| Week | Choice and tour development | Consequence |
|---|---|---|
| 1 | Retriever Mira trains movement and applies to the free local Open. | Some energy is spent; application is pending, not guaranteed. |
| 2 | Admission locks; Mira qualifies and loses in the first main-draw round. | A result, any applicable prize and a Ledger entry persist; another NPC wins the event. |
| 3 | Mira recovers rather than entering a second event. | Energy improves; rivals still compete and ranking places can move. |
| 8 | Mira enters a regional event after training technique over several free weeks. | A better seed is possible but not promised; an upset creates a recurring rivalry. |
| 20 | Mira withdraws after acceptance to preserve energy for future training. | The published bracket records a walkover; fee and prize follow the event rules. |
| 35 | A higher-tier event offers a larger prize but a stronger field and a fee. | Mira chooses the accessible lower tier instead; the forecast shows both opportunity costs. |
| 52 → 1 | The final event settles, rankings publish and the season chapter closes. | Existing careers, condition, ratings and rivals carry forward; week 1 of the next season opens. |

The example is illustrative, not a guaranteed sequence. A week may include multiple matches; no hero interaction is required for unrelated NPC matches.

Ranking changes in this example season come from played match results under the same provisional Elo rules for the hero and NPCs. Publication snapshots capture the resulting order; the illustrative season does not prescribe rating values or a final ranking system.

## 4. Tour, admission and tournament integrity

### Event template

Generate a visible 52-week calendar ahead of the season with local, regional and premier tiers. Each event specifies application deadline, admission publication, qualifying and main-draw round checkpoints, field capacities, entry fee, prize table and event window. Schedule at least one free local opportunity every four weeks, including for a player with a low initial rating or no money. Reserve one qualifying place in each such event for the hero if eligible, ensuring access even when oversubscribed; if the hero does not apply, release the place to the ranked waitlist. Disclose this fictional circuit access rule and apply the remaining places in published ranking order. The player can always skip an event and recover; lack of funds must never end the career.

A representative event has 16 main-draw places: eight direct entrants and eight qualifying winners. Up to 16 qualifying entrants play one qualifying round for those eight places. Events may also omit qualifying. Its published dates must fit all rounds; a single participant cannot be assigned overlapping matches. Fee is charged once on acceptance, not on application; prizes are granted only at settlement. Show the event's prize table before application. Match results update provisional Elo independently of event settlement.

### Admission, qualifying and draw

At the deadline, take an immutable ranking snapshot from the latest published rankings. Reject applicants who cannot afford the fee or have conflicting commitments, showing the reason. After applying the disclosed free-event hero reservation, sort eligible applicants by snapshot rank, then stable participant ID; reserve the first direct places, fill qualifying by the same order, and place the remainder on an ordered waitlist. NPCs apply under the same eligibility and affordability rules. Their preferences are explained in broad terms: event fit, prize, location and condition. An application is not a second commitment after rejection; release that participant to apply elsewhere at the next available Plan checkpoint.

Until draw publication, an accepted withdrawal opens a place to the highest eligible waitlisted applicant, who pays the fee on acceptance; rerun the documented direct/qualifying allocation from the remaining accepted pool before locking, retaining any applicable reserved qualifying place. If no replacement exists, leave the place empty. Once a bracket is published it is immutable: no late substitution, reseeding or replay. A withdrawal after publication is a walkover in the participant's next scheduled match. Entry fees are non-refundable after acceptance; tell the player this before confirming. A pre-publication withdrawal also forfeits the fee, so the replacement cannot create a duplicate charge or prize.

For each qualifying path, pair up to two entrants for one main-draw place; an unopposed entrant advances by bye. With fewer entrants than available paths, empty paths produce no qualifier. For the main draw, place actual direct entrants and qualifying winners in a 16-slot knockout bracket. Seed the highest-ranked actual participants using the admission snapshot, with stable-ID tie-breaks; distribute seeds into separate bracket sections and shuffle unseeded entrants using the saved career random stream. Place empty slots as byes, assigning them to the highest seeds first. A bye advances a participant without a match, fatigue or a fabricated score. An entirely empty pairing stays empty; its opponent advances by bye. If no one enters, cancel with no champion, prizes or fees; if one enters, declare that entrant champion by uncontested title and apply the published winner prize once. Neither outcome changes Elo without a played match.

### Match absence and settlement

A walkover advances the available opponent without simulating points or applying match fatigue; record the absent entrant, reason and winner, never a 3–0 score. If both withdraw before their meeting, the slot becomes empty and the next opponent advances by bye. A participant who withdraws retains the prize for the round reached, as defined in the event table; they cannot claim later rounds. A match already committed as complete cannot be withdrawn or replayed. Each eligible entrant receives the single prize for their final placement at settlement, including qualification-only exits if the published table provides them. A bye or walkover itself creates no Elo change. Failed payment or invalid state must block admission/settlement visibly, not create partial entries.

## 5. Rankings and a continuous world

Generate an initial rating and ranked snapshot for the full fictional field, including the hero. Use primitive Elo to test performance-driven movement: each played match updates both participants' ratings from the result and their pre-match ratings using the same rule for hero and NPCs. Byes, walkovers and uncontested titles are not played matches and do not change ratings. Starting values, update constants and bounds are illustrative prototype parameters, not approved final balance or a prescription for the eventual ranking system.

Process played results in deterministic schedule order, updating working ratings after each match. Publish a ranked snapshot after all events and matches due that week have been processed; admissions that week use the previous completed week's snapshot, or the generated initial snapshot in the first week. Order equal ratings by stable participant ID for this prototype. Every ranking view uses the relevant published snapshot; admission and seeding retain their immutable admission snapshot even after later publications. Show rating and movement since the previous publication without presenting them as placement points.

At the end of week 52, settle events due to finish that week and publish the final weekly ranking before creating the next calendar and entering season week 1. Carry ratings, money, skills, condition, rivalry and eligible NPCs forward without a seasonal reset. Calendar generation must avoid commitments spilling into conflicting windows; events spanning the boundary retain their original schedule and settle normally. A year-end summary is a view of already committed events. Persist rollover atomically so retrying it cannot create a second season or duplicate publication. The detailed ranking system remains deferred.

## 6. People, training and the cost of ambition

### A field with memory

Each NPC has a stable ID, name, country, age band, three provisional skill values, condition, a presentation style and a small set of deterministic preferences. A rivalry appears after repeated competitive meetings, a notable upset or a close match; it is a presentation of recorded facts, not an invisible bonus. Player cards show recent results and a plain-language style such as “patient retriever”; avoid inventing biographical facts beyond generated traits. The same participant can appear in the hero's draw, another bracket, the rankings and the Ledger only once per event.

NPCs train, recover, enter events and age on the same calendar and within the same caps as the hero. An initial fixed roster is sufficient for MVP; do not silently remove or regenerate rivals at rollover. Later, introduce explicit retirements and new entrants with stable histories and a controlled roster size. Real-world simulation later requires authorized data/likeness rights, provenance, a dated offline snapshot and a clear fictional-versus-real label; it must not imply live updates or require a service. How to obtain and maintain that data is outside MVP.

### Training as a choice, not a tap farm

Use three provisional 0–100 skills: **Technique**, **Movement**, and **Composure**. Their final definitions, expanded skills and detailed mapping to match performance are deferred. Starting profiles distribute equal total skill points. In an uncommitted week choose one skill to train: spend a fixed amount of energy and gain a small progress increment toward the next point, with diminishing returns near the cap. The interface shows the exact cost and expected progress before confirmation; progress never exceeds the cap. Recovery restores energy instead, while scouting improves only information. NPCs use the same progression and energy rules.

Energy is a bounded 0–100 condition shared by both sides. Training cannot take energy below zero; recovery restores readiness. The basic simulation may record a simple energy change, but does not establish how energy affects point prospects. Low energy does not prohibit competition; the preview warns rather than forbids. Recovery is capped at 100. No random permanent injury in MVP. Energy constrains training, but has no match-performance effect in the placeholder; do not imply recovery improves the odds of winning. A deeper readiness-versus-development trade-off depends on the later simulator design. All numerical rates, initial values and event prizes require calibration; no precise forecast should be presented as a guarantee.

## 7. The approachable match simulator

The approved experience lets the player follow a match point by point, advance to the end of a game, or finish the match. Use one basic, deterministic and replaceable simulation for hero and NPC matches while the real match simulator design is deferred. For point odds, use a simple provisional aggregate of each player's three skills, so improving skills can affect matches. Do not prescribe detailed skill relationships, advanced simulation or a final skill-to-match mapping; coefficients and balance are illustrative. Its inputs and saved random state must be explicit, and changing presentation speed must not reroll or change the resulting points.

Games are first to at least 11 with a two-point lead, no artificial cap; a match is first to three games. Record actual score progression and random state. Long deuces should be processed in interruptible bounded batches without changing the scoring rule or silently awarding a winner. Present scores, winner and recorded condition changes as facts; do not attribute an outcome to fatigue, pressure or another simulated factor unless an approved simulator actually models and supports that explanation.

Before a hero match, present Balanced, Patient and Aggressive as clearly labeled **placeholder intent** choices for the intended experience. Until a real simulator and tactical effects are designed, they have no claimed effect on outcome or energy; a default can be shown and changed before starting. NPC placeholder choices likewise confer no hidden advantage. Byes and walkovers have their own distinct labels and are not simulated matches.

## 8. Mobile experience and art direction

### Navigation

Replace the existing tab-first dashboard with three destinations organized around the player's questions: **Career** (what happens next and who am I becoming?), **Circuit** (where can I compete?) and **People** (who is ahead of me?). Career is the default and contains the next decision, a compact hero identity, the chronological Ledger, and a **My development** doorway to skills, condition, training and personal history. Circuit combines the upcoming calendar, entry status, field and draw. People opens on the published rankings and leads to search, rivalries and player profiles. This deliberately does not retain the current Today/Tour/Rankings/Player hierarchy under new colors.

A persistent, context-sensitive **Resume** control appears when a match or decision is pending; it returns to the exact committed checkpoint, never advances time. Details push onto the current destination's stack; Android Back closes an overlay first, then pops a detail, then returns to Career. Switching destinations preserves each stack; opening a Ledger link enters the relevant detail with a clear return to Career. Rankings and rival cards link to the same player identity, not copies of it. Navigation never advances time. In a match, hide the bottom navigation to protect score space, retaining a clearly labeled pause/return action.

```text
CAREER                       S1 · W08 / PLAN
Mira Chen                    #87    Energy 68/100
[My development]
------------------------------------------------
NEXT DECISION
Regional Open · applications close this week
Entry 40 credits · 16 main places
[Inspect field]               [Apply]

THIS WEEK'S FOCUS
[Train] [Recover] [Scout]   Not selected
[Confirm focus and advance]
------------------------------------------------
RALLY LEDGER
W07  Recovered +18 energy
W06  Lost 2–3 to A. Vale   [Match]
------------------------------------------------
Career                 Circuit                 People
```

```text
CAREER > MY DEVELOPMENT      S1 · W08 / PLAN
Mira Chen                    Energy 68 / 100
Technique  42    Movement  51    Composure  47
------------------------------------------------
THIS WEEK: choose a focus
Train movement  + progress to 52   −12 energy
Recover         +18 energy         no skill gain
Scout Vale      review recorded results
[Select focus]                      [See progress]
The exact values above are illustrative, not balance.
```

```text
MATCH                         Regional Open · R1
Mira Chen              1 games     A. Vale  1 game
Game 3                       10 – 10
Energy                        54 / 61
Intent: Patient       Placeholder - no match effect
------------------------------------------------
[Play point]       [To game end]       [Finish match]
Scorecard   11–8, 8–11, 10–10
[Pause and return to Career]
```

```text
CIRCUIT > LOCAL OPEN          S1 · W02
Free entry · 16 main places · Admission locked
Mira: qualified    [Qualifying paths]
------------------------------------------------
MAIN DRAW · first round
Mira Chen    lost 2–3    A. Vale       [Scorecard]
C. Ortiz     won 3–1     D. Singh       [Scorecard]
[Full bracket]  [Accessible match list]
Final: A. Vale defeated D. Park 3–1
[Event prize table]
------------------------------------------------
Career                 Circuit                 People
```

```text
RANKINGS                 Published S1 - W02
[Search players]       [Rating movement]
------------------------------------------------
A. Vale          rating increased after a win
Mira Chen        rating decreased after a loss
[All participants, ordered by published rank]
------------------------------------------------
MATCH REPORT               Mira 2-3 A. Vale
11-8  8-11  12-10  7-11  9-11
First-round finish - result recorded
[View scorecard]               [Back to event]
```

The ranking rows above are a filtered comparison, not adjacent ranks or a complete ranking. Their direction is illustrative, not a prescribed rating change. Tournament statuses show a settled fictional event; the full screen also shows the complete draw and every actual entrant.

A button that commits a focus, withdrawal or fast-forward previews consequences first; destructive reset has a separate confirmation. A paused or interrupted match resumes at its committed checkpoint, not a fabricated new result. Show loading, empty, no-network-needed and save-error states in plain language. The screen reader announces a score update on user request or at game end, not a flood of every fast-forwarded point.

### Visual and accessibility direction

Make the tour feel like a personal courtside notebook crossed with a modern squash broadcast: deep ink `#111C24`, warm paper `#F5F1E8`, court-line white and a restrained electric-lime accent `#C9EF45` for active controls. Use the lime against dark ink, not as small text on paper. Use a tall condensed display face for headings only, a highly legible system sans for numbers/body, tabular numerals for scores, and simple court-line motifs for brackets. Provide system-font fallback; avoid relying on bundled fonts for meaning. Cards use generous spacing and subtle dividers, not a crowded stock-market dashboard. Show a player's style through a glyph and a word, not color alone.

Target at least 48×48 dp touch areas; respect Android safe areas, font scaling, screen readers and keyboard avoidance. Text reflows rather than clipping at large sizes; horizontal brackets have a labeled list alternative. Use accessible contrast for every text/state combination and verify it on device; the palette is an art direction, not a blanket contrast claim. Reduce motion removes score-counting animations; the information and result remain identical. No flashing or audio-only cues. Landscape and larger screens can add columns but must preserve reading order and all actions.

## 9. Architecture, persistence and recovery

Use the project's approved Expo, React Native, TypeScript, Expo Router, React Native Paper, Zustand and Expo SQLite stack. This direction does not claim that any new module exists today. UI renders view models and sends commands. Pure domain operations own validation, simulator, scheduling, rankings and state transitions; they receive all inputs, including random state, explicitly. Domain constants/configuration and type declarations remain separate from executable operations. An application coordinator sequences commands and durable commits; Zustand exposes active runtime state; SQLite adapters validate, serialize and persist it. UI never calculates official ratings or prizes or writes storage; domain operations never access UI or SQLite.

### Checkpoints and transaction boundaries

Model a career with a stable ID, season/absolute week, current phase, participants, condition/progression, applications, event states and immutable match results, prizes, published rankings, Ledger events, tutorial state and random-stream state. A match additionally holds its locked inputs, score, current energy and random position. Persist enough information to resume at a point boundary; completed results and event/prize IDs have uniqueness constraints. Process the scheduled world in a deterministic order, pausing that queue at a hero match until it is resolved or the player returns; unrelated NPC matches never consume the same random stream concurrently. Advancing after resume continues that queue exactly once. Derived lists may be rebuilt from canonical records; do not make a UI cache authoritative.

Suggested event states: `scheduled → applications_open → admission_locked → qualifying → main_draw → settled`, with `cancelled` terminal when empty. A no-qualifying event can skip that phase. A match goes `scheduled → in_progress → completed`, or `scheduled → walkover/bye`; it never becomes both completed and a walkover. Week flow is `plan → competition → review → next plan`. Commands validate the current phase and relevant IDs, and return a visible rejection without mutating state if stale or ineligible.

Persist each confirmed decision and each bounded point batch with its new random state atomically. Admission publishes its snapshot, charges, assignments and waitlist in one transaction. Each match completion commits result, condition and stream position together. Match completion commits its provisional rating updates with the result once. Settlement commits event status, prizes and Ledger records together; weekly publication and rollover have their own atomic commits. A crash before commit leaves the prior checkpoint; a crash after commit loads the committed one. Retrying a command with the same operation ID is idempotent and cannot apply a rating update or prize twice. Fast-forward may resume from its last committed batch after a crash, never reroll already committed points. If storage is full or a transaction fails, keep the last durable state, block further advancement, explain the problem and offer retry; do not claim a save succeeded.

On launch validate the current save shape and cross-record invariants. A malformed or incompatible save must produce a visible recovery screen with retry and an explicitly confirmed reset; never quietly replace it while retaining incompatible data. Reset is destructive and starts a fresh career. There are no save versions, migrations, legacy fallbacks or versioned keys/tables. No cloud backup or cross-device recovery is promised. If the app is backgrounded, no clock or simulation runs unless a requested batch is already executing; resume from the last committed checkpoint.

## 10. Scope and delivery

### MVP: a complete small career

- One fictional hero, a fixed fictional NPC roster, onboarding, one local save and a deterministic seeded tour.
- Repeating 52-week calendar, choices, energy, three trainable skills and visible tradeoffs; NPCs use the same core rules.
- Applications, ranking-based admission, waitlist, qualifying, seeded knockout draws, byes, walkovers and settlement, including overlapping-event safeguards.
- Basic replaceable point/game/match simulation, placeholder intent, results, Rally Ledger, primitive Elo rankings and atomic rollover for multiple seasons.
- Three portrait destinations, accessible score/draw alternatives, save/error/recovery flow and offline play.

### Later, explicitly not MVP

Real match simulator design, expanded skills and the detailed ranking system; authorized real-world player datasets and licensing workflow; NPC retirement/newcomers; richer coaching and injuries; multiple careers, history analytics, deeper tactics, expanded tour formats and richer presentation. Any additional platforms, accounts, backend or cloud sync require separate approval. Later ideas do not change the MVP's shared rules or imply network access.

## 11. Edge cases and acceptance criteria

The following are intended acceptance targets, not claims about the existing application. Balance and performance targets should be measured on a representative Android device.

1. **Onboarding and time:** Given a fresh offline install, completing or skipping the tutorial leads to a playable career; force-closing for 24 real hours changes no virtual date or condition. Tutorial demonstration consumes no career RNG.
2. **Decision and affordability:** A confirmed weekly focus applies exactly once. Attempting an unaffordable or overlapping application is rejected with a reason; an eligible zero-funds hero can secure the disclosed reserved qualifying place in a free event within four weeks, even when it is oversubscribed.
3. **Admission:** Given equal ratings, snapshot tie-breaks yield a stable order. Withdrawal before draw publication promotes the first eligible waitlisted entrant; after publication it produces a walkover, never a replacement. No fee is charged twice.
4. **Draw:** For zero, one, odd and full fields, each participant appears at most once per stage; byes and empty slots advance correctly; no phantom matches or champions appear. An uncontested single entrant receives the published prize once. Qualifying winners occupy distinct main-draw places.
5. **Scoring and speed:** Given identical locked inputs and seed, point-by-point, game-by-game and match fast-forward produce identical points, scores, recorded condition and final RNG state. Increasing a skill while holding other inputs fixed changes the provisional aggregate and point odds, without guaranteeing a win. A game at 10–10 continues until a two-point lead; a match stops at three games. Bye/walkover records contain no played score.
6. **Ranking:** Played results update both participants under the same primitive Elo rule; byes and walkovers do not. Weekly publication and admission use the specified snapshots, ties resolve deterministically, and historic seeds do not change after a new publication. Retrying a completed match cannot apply the rating update twice.
7. **Rollover:** After week 52, week 1 of the next season preserves ratings, condition, money and player identity. An event crossing the boundary completes once on its original schedule; repeating rollover or settlement does not duplicate rating updates, prizes or calendar entries.
8. **Training and NPCs:** Training never exceeds skill or energy bounds, consumes the disclosed cost and cannot coexist with an overlapping confirmed event. NPCs experience the same match scoring, progression and rating updates; a remembered rival retains their ID and history across seasons.
9. **Recovery:** Interrupt before and after each transaction boundary, including mid-fast-forward, then reload: the state is either the prior checkpoint or the fully committed next one, with matching RNG state and no duplicate effects. A simulated storage failure blocks progression with a retry message; malformed data prompts visible recovery or confirmed reset.
10. **Accessibility:** At enlarged Android text sizes, primary actions and scores remain readable and reachable; screen-reader labels distinguish participants, score and match state; draw list alternatives expose the same entrants and progression. Reduced motion preserves information and controls.
11. **Continuity and performance:** Simulate at least five seasons with no duplicate participant in an event, negative funds from entry fees, invalid bracket, missing played-match rating update or unresolvable blocked week. On a representative device, measure checkpoint and fast-forward latency and choose explicit budgets before release; do not claim a performance target has been met without measurement.

## 12. Assumptions and deferred decisions

- The career is single-player, offline and portrait-first; all time is player-driven. The approved weekly cadence deliberately differs from any current daily flow.
- One application/commitment per overlapping event window favors clarity over attempting realistic travel logistics. A future travel system would require a fresh scheduling design.
- A single universal tour and ranking are a fictional simplification. No gender division, real governing-body rules, world-tour schedule or exact prize economics are implied.
- Provisional skills, fees, prizes, NPC decisions, energy rates and illustrative Elo constants need playtesting. Real simulator design, final skill mapping, expanded skills and the detailed ranking system require separate decisions; the placeholder must not imply unsupported causal explanations.
- A fixed roster avoids unplanned continuity problems in MVP, but eventually requires explicit lifecycle design for a believable multi-decade world.
- The Ledger summarizes existing deterministic events, not generated dialogue or a promise of human-authored stories. Real-world simulation is contingent on data rights and separate product approval.
- The reserved free-event place is a deliberately game-friendly exception to strict rank order. Its effect on NPC fairness and perceived authenticity needs playtesting; it is visible to the player, not a hidden manipulation of match results.
- The approved direction guides future work; it does not claim implementation or authorize unrelated platforms or services.
