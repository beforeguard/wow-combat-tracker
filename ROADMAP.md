# Combat Tracker Roadmap

This roadmap turns the current lightweight World of Warcraft addon into a
reliable, testable combat tracker while retaining its low overhead and simple
chat-based workflow.

## Guiding principles

- Record only events attributable to the player and their active combat.
- Keep Retail, Classic, and future WoW Forever support explicit and testable.
- Prefer small, independently releasable changes over a large UI rewrite.
- Preserve backward compatibility for existing slash commands and metadata.
- Treat unsupported or unavailable APIs as compatibility differences, not
  silent failures.

## Current baseline

The addon currently:

- Starts and ends fight tracking from regeneration events.
- Tracks spell damage, spell healing, player deaths, and player-sourced kills.
- Records one fight per combat interval in memory.
- Reports a completed fight and aggregates session totals and averages.
- Exposes session statistics through `/ct sessionstats`.
- Declares Retail and Classic interface versions.

## Milestone 1: Automated validation foundation

**Goal:** Establish a repeatable test baseline before changing combat behavior.

**Deliverables:**

- Add a lightweight Lua test runner and mocked WoW globals.
- Create fixtures for the current combat lifecycle and supported combat-log
  payloads.
- Add baseline tests for state transitions, event attribution, totals, and
  session summaries.
- Add local syntax checks and a focused baseline test command.
- Run the baseline checks in CI.
- Document the required Lua version, local test commands, and a manual in-game
  test matrix for behaviors that cannot be exercised without the client.

**Acceptance criteria:**

- Baseline tests characterize the current spell damage, spell healing, death,
  kill, and session summary behavior.
- Fixtures represent invalid input and duplicate lifecycle events for the
  accounting work, while the green baseline covers supported current behavior
  and zero-fight session summaries.
- CI rejects syntax errors and failed tests.
- The README documents repeatable local validation.

**Estimate:** Small to medium; low-to-moderate risk.

## Milestone 2: Correct and complete combat accounting

**Goal:** Make the combat data trustworthy before expanding persistence or UI.

**Deliverables:**

- Guard combat-log processing with the current combat state and a valid fight.
- Add coverage for melee, ranged, periodic damage/healing, and environmental
  damage where the player is the relevant source.
- Decode combat-log fields by subevent so each statistic uses the correct
  amount position.
- Define and test death and kill attribution rules.
- Prevent duplicate fight starts and out-of-order event handling.
- Normalize and document healing and overkill accounting.
- Validate non-destructive behavior when a required combat-log value is absent.

**Acceptance criteria:**

- Every supported combat-log subevent is covered by an automated test.
- A fight cannot be started twice or ended without an active fight.
- Only the intended player's contribution affects personal totals.
- Manual smoke tests confirm slash-command and combat-cycle behavior in Retail
  and Classic.

**Estimate:** Medium; moderate risk because combat-log payloads vary by event
and client.

## Milestone 3: Persistent session history

**Goal:** Keep useful fight history across reloads without compromising the
current lightweight experience.

**Deliverables:**

- Declare and initialize SavedVariables safely.
- Version the stored schema and migrate older or malformed values explicitly.
- Add commands to inspect recent fights, clear history, and report retention
  settings.
- Define sensible retention limits so unbounded history cannot accumulate.
- Preserve the existing current-session behavior while clearly labeling
  persisted history.

**Acceptance criteria:**

- Valid history survives a reload and invalid stored data cannot break addon
  loading.
- Schema migrations are covered by tests.
- Users can clear persisted data with predictable feedback.
- Session aggregates remain backward compatible with `/ct sessionstats`.

**Estimate:** Medium; moderate risk around migrations and storage growth.

## Milestone 4: Configuration and user experience

**Goal:** Let users control reporting without requiring a full gameplay UI.

**Deliverables:**

- Add options for combat notifications, automatic fight summaries, and metric
  visibility.
- Improve `/ct` help, argument validation, and command feedback.
- Add filters for recent or persisted fight results.
- Decide whether a graphical settings panel is needed after slash-command
  options are stable.
- Centralize localization-ready user-facing strings.

**Acceptance criteria:**

- Every option has a documented default and an effective command or UI control.
- Unknown commands do not mutate state and return useful help.
- Existing installations retain the prior reporting behavior unless users
  change settings.

**Estimate:** Medium to large; low functional risk and moderate UI risk.

## Milestone 5: Cross-client compatibility

**Goal:** Support Retail, Classic, and WoW Forever through explicit compatibility
checks rather than assumptions about a shared API.

### WoW Forever compatibility goal

WoW Forever support is a release target, but API and packaging details must be
verified against an authoritative WoW Forever environment before compatibility
is claimed.

**Deliverables:**

- Verify the supported addon directory, TOC format, interface version, and
  fallback behavior.
- Compare required global APIs and event payloads against the WoW Forever
  client.
- Add a compatibility adapter for differences in frame, event, combat-log,
  player GUID, or time APIs.
- Add WoW Forever-specific TOC declarations only after the interface values
  are confirmed.
- Run the combat, command, storage, and reload smoke-test matrix on WoW
  Forever.
- Add automated CI mocks for confirmed WoW Forever behavior and unsupported
  API cases.
- Document unsupported features separately from installation or client
  failures.

**Acceptance criteria:**

- The addon loads without errors in WoW Forever.
- Entering and leaving combat produces a complete fight record.
- Personal damage, healing, death, and kill totals match controlled in-game
  tests.
- Slash commands, SavedVariables, and reload behavior work as documented.
- The README names the verified WoW Forever client/interface versions and any
  known limitations.

**Estimate:** Large; high uncertainty until the WoW Forever API and packaging
contract can be verified. This milestone must not block progress on shared
Retail and Classic fixes.

## Milestone 6: Release and distribution

**Goal:** Make releases reproducible and easy to install across supported
clients.

**Deliverables:**

- Add release packaging for each verified client target.
- Validate TOC files and required files before publishing.
- Add a changelog and repeatable version-bump process.
- Publish signed or checksum-verifiable release archives where supported.
- Document installation, upgrade, migration, and rollback steps.
- Define the minimum supported client version for each compatibility target.

**Acceptance criteria:**

- A tagged release produces installable archives for every claimed client.
- Archives contain only required addon files and pass an install smoke test.
- Release notes identify compatibility additions, breaking changes, and known
  limitations.

**Estimate:** Small to medium; low-to-moderate risk.

## Milestone sequence

1. Establish automated validation and CI.
2. Correct combat accounting.
3. Deliver persistent history with migrations.
4. Add configuration and command refinements.
5. Complete verified client adapters, including WoW Forever.
6. Automate release packaging and distribution.

Milestone 2 should extend the test baseline established in Milestone 1.
Milestones 3 and 4 should proceed only when their immediate predecessor provides
stable, tested behavior to build on. WoW Forever research and compatibility
fixtures may begin in parallel, but client support should not be announced
until its acceptance criteria pass.

## Scope boundaries

The MVP ends at Milestone 2: reliable personal combat accounting backed by
automated tests. Milestone 3 and 4 are near-term product work. Cross-client
claims and release automation are delivered once each platform's compatibility
contract has been verified.

Features such as party or raid-wide meters, external data export services,
third-party synchronization, and a replacement combat-log parser are
intentionally out of scope unless a later roadmap revision adds explicit
requirements.

## Follow-up planning

Each milestone should be split into issues that contain a user-visible outcome,
implementation notes, test expectations, and explicit acceptance criteria.
The roadmap should be revised when a client compatibility assumption is
verified, invalidated, or changed.
