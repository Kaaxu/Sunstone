# Sunstone — Build Roadmap (v2)

Derived from the [Game Bible](GAME_BIBLE.md), Section 13. **Slice-first**: prove
the core is fun with the smallest playable thing, then expand.

**Status: design only.** No v2 code exists yet. The code here is still the v1
game. The v1 roadmap is on the `v1` branch.

The order below is proposed, not agreed. Each stage must be playable on its own.

## Stage 1 — Combat slice
Proves: auto-combat with light commands is fun to step into.
- ⬜ Real-time combat with pause; units act on their own by role.
- ⬜ Commands: move here, target this, use skill, use light, fall back.
- ⬜ One signature skill per class, paid in stamina, with an auto switch.
- ⬜ Embers → stamina → max HP spending, live during the fight.
- ⬜ A few enemy behaviors, starting from v1's chase / stalker / brute.

## Stage 2 — Map slice
Proves: trading light for time is fun.
- ⬜ One random region of about 15 nodes with open, mist, and deep dark roads.
- ⬜ Day and night, with camp / push on / reach a town at dusk.
- ⬜ Shades in pursuit; being caught starts an elite fight.

## Stage 3 — People
- ⬜ Random common folk: class, name, trait.
- ⬜ Skill trees, picked when resting.
- ⬜ Tiredness across travel and combat; load levels and gear weight.

## Stage 4 — The passes
- ⬜ A boss-held pass at a region's end.
- ⬜ Corpses that hint at the threat, including your own past squads.

## Later
- ⬜ Remaining regions, specialists, named characters, sunblessed.
- ⬜ Map events, and more progress from failed runs.
- ⬜ The King Aurel finale once Alarm is full.

## What v1 code should carry over
- **Likely reusable:** data loading (`src/core/database.gd`), Alarm and saves
  (`meta.gd`), squad select, town deals, unit/enemy/ability data, the grid, and
  the ember spending rules.
- **Likely rewritten:** the map screen and world data, and combat's turn flow.
- **New:** AI for the player's own units.

## Architecture principles
- **Data-driven content**, not hard-coded.
- **A run is a data structure** (serializable).
- **Separate systems** (combat / map / town / meta) sharing run state.

## Open questions
Tracked in Bible §12. Flag them; don't answer them in code.
