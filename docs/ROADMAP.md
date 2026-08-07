# Sunstone — Build Roadmap

Derived from the Game Bible, Section 13. **Slice-first**: build the smallest
playable thing that proves the core loop is fun, then expand in playable stages.
Never build breadth (regions, roster, art) on an unproven core.

## The vertical slice, in playable stages

Each stage must be runnable and testable on its own.

### Stage 1 — Grid combat skeleton  ✅ (built, needs playtest in Godot)
Proves: units on a grid, taking turns, moving and attacking feels workable.
- Data-driven units/enemies (`data/*.json` → `UnitData`).
- Compact grid (8×6), turn order by Speed, limited movement (BFS range).
- Basic attack by range (Manhattan), win/lose, restart.
- 3 enemy behaviors that differ in target choice, not just stats
  (`chase`, `stalker` = hunts backline, `brute` = slow/tanky).
- Programmer art only (colored squares, role letter, HP text).

### Stage 2 — The sacrifice economy  ✅ (built, needs playtest in Godot)
Proves the *other half* of the core risk: resource-spend drama inside combat.
- **Sunstone Charge**: a shared group meter (starts 8, max 12). Abilities spend
  it; the mist drains it `MIST_DRAIN`/round. At 0 the mist "gets in" — chip
  damage to each player unit per round.
- **Abilities** (data-driven, `data/abilities.json`): one signature power per
  role, each costing Charge. Arm with **Q**, click a target; **blast** shape
  hits target + orthogonal neighbours.
- **The three-rung flare ladder**, as three visible resources with a live cost
  preview before you commit:
  1. **Charge** (group light) — normal.
  2. **Stamina** (per-unit, recoverable) — when Charge can't cover it.
  3. **max HP** (permanent *aging* this run) — the frightening deep end; enough
     over-flaring burns a unit to dust.
- **Charge-draining enemy**: the Shade Stalker saps Charge when it hits, so the
  meter matters defensively too.
- Kept abilities expensive so "what do I spend" stays as loud as "where do I
  move" (Bible §6b warning 1).

### Stage 3 — The run wrapper  ✅ (v2: free-roam, needs playtest in Godot)
Proves the between-combat loop and completes the vertical slice. **Redesigned
per playtest feedback** from a linear node line to Highfleet-flavoured free-roam.
- **Continuous free-roam map** (`data/world.json`): click to move the party in
  world space; camera follows. Towns and the capital cast safe **light-circles**;
  the mist is the dark between them.
- **Embers** (rare, renamed from "Charge"): fall only when *spent* (abilities) or
  while *crossing mist* — no idle bleed. Zero embers in the mist starts an
  exposure clock that ends the run if you don't reach light.
- **Hunters chase in real space.** Catching you triggers a **fight, not a game
  over** (FTL-style). Win it and you shove them back; but you're now `hunted`
  and their fights are harder (extra enemy).
- **Each town differs** (§7): generous (big sunstone, +8 embers), proud (+3),
  desperate (+2 and a one-time recruit). Reach the **Capital** to win.
- **`RunState`** (shared via the `Run` autoload) carries embers, roster, aging,
  and world positions **across** fights — aging sticks, **permadeath** is real.
- Scene flow: `map.tscn` (entry) ↔ `combat.tscn`, sharing run state.

#### Design decisions from post-slice feedback (folded in)
- Map = **fuller Highfleet free-roam** (user chose the higher-scope option over
  the bible's cheaper discrete-node default — built slice-first as a minimal
  prototype, not a full world).
- **Fewer sunblessed**: only the Ranger has a light-powered ability; the rest are
  plain fighters (matches §8's "reliable anchor").
- Deferred within this direction: true fog-of-war (hiding distant tokens),
  wandering/encounter nodes beyond the hunter, richer town situations.

**With Stage 3, the vertical slice is complete.** Next steps expand *within* the
proven loop (more enemies/behaviors, abilities, events, the Alarm meta-arc),
never breadth on an unproven core.

## Architecture principles (holding to these)
- **Data-driven content**, not hard-coded. Enemies/abilities/events/towns/
  characters are data; systems read them generically.
- **A run is a data structure** (serializable) — clean permadeath + meta.
- **Separate systems** (combat / map / town / meta) sharing run state, not one
  tangled loop. Current layout: `src/combat`, later `src/map`, `src/town`,
  `src/meta`; shared state in `src/core`.

## Combat clarity & fog — backlog (requested 2026-08-05)

Combat must read clearly. Ordered plan; each increment is playable.

**Now:**
1. Larger grid (12×8, was 8×6). *Flag: diverges from §6b "keep fights punchy /
   Into-the-Breach-sized" — larger + fog = more exploratory, longer fights; watch
   run pacing.* — increment ①
2. Fire-Emblem-style range: movement tiles (blue) + threat/attack tiles (red) for
   the selected unit. — increment ①
3. Clearer unit selection (strong highlight + cursor). — increment ①
4. Charge/ember bar: current embers + how much an armed ability will spend
   (ember → stamina → aging preview). — increment ②
5. Floating damage numbers. — increment ②
6. ✅ Fog of war + combat mist: player units have a Chebyshev sight radius
   (`vision` stat); unseen tiles are shrouded in mist; enemies are hidden until
   a unit sees them, and can't be targeted while hidden (nor does the turn label
   name them — "something in the mist"). — increment ③ done

**Later (user deferred):**
- Terrain: impassable tiles + modifier tiles.
- Animations: ability-select (BG3-style) and attack animations.

## Meta depth (started 2026-08-05)

Making Alarm *matter*, not just flavor. Plan:
1. ✅ **Alarm-gated squad unlocks.** Data-driven squads (`data/squads.json`,
   `SquadData`); the menu is now a squad-select — companies unlock at Alarm
   thresholds (Messenger Company 0, Soldiers 1, Vanguard 2 — placeholder pacing,
   tune in JSON). `Run.new_run(squad_id)` builds the roster from the chosen squad.
2. ⬜ Map events / encounter nodes (FTL-style choices; the "sidequest unlocks"
   layer for non-Alarm progression).
3. ⬜ The King Aurel finale — a real end objective once Alarm is maxed (currently
   reaching Meridia just keeps raising Alarm with no cap payoff).

## Anti-boredom priority when expanding combat (Bible §6b)
Enemy variety first → resource-cost depth second → synergy-over-numbers third →
gear/levels last. Do not lean on leveling/gear for freshness.

## Open questions — DO NOT invent answers (Bible §12 / §14)
Canon decisions now live in Bible §14. Resolved so far: tone (bleak world,
defiant heart), message = carved proof-relic, embers = the carried light, **Alarm**
(the meta-meter, renamed from "belief" — reserved for the religion) = delivered
warnings only (other progression via event unlocks), names (Solenne / the
Sunlands, capital Meridia, King Aurel, frontier fort Dawnhold), and the Alarm
spine (deliver to Meridia to raise Alarm; win by reaching King Aurel, gated by
Alarm).

Still open — flag, don't paper over in code:
- What relights the Heartstone — and is relighting it even right?
- How is the King the linchpin, specifically (strongest sunblessed vs sole anchor)?
- Tier 1 legends vs Tier 2 bench counts for the first build.
- Which squads get marquee unique starts beyond King's Guard, and each one's
  one-line objective.
- One shared kingdom map vs bespoke maps per marquee squad (start shared/cheap).
  (The relic-vs-Alarm reconciliation and delivery-vs-win are resolved — see the
  Alarm spine above and Bible §14.)

Placeholder content used in the slice (Warden/Skirmisher/Ranger, the three mist
enemies, all stat values) is **programmer-art data**, not canon. Real roster and
balance come later.
