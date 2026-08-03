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

### Stage 3 — The run wrapper  ✅ (built, needs playtest in Godot)
Proves the between-combat loop and completes the vertical slice.
- **Travel map** (`data/map.json`): Frontier → Village (combat) → Border Keep
  (town) → Trade Road (combat) → Capital. Linear for the slice.
- **Route choice** (§6) per edge: **Mist** (−Charge, stay ahead) vs **Safe**
  (spare Charge, hunters gain ground).
- **The pursuer** advances on the same line; reach-the-player = run over. Reach
  the Capital = deliver the warning (win).
- **Town tithe**: +Charge, but lingering lets the hunters gain ground.
- **`RunState`** (shared via the `Run` autoload) carries Charge, roster, and
  aging **across** fights — so aging sticks and **permadeath** is real. Combat
  reads the roster/Charge in, writes survivors/Charge/aging out, returns to map.
- Scene flow: `map.tscn` (entry) ↔ `combat.tscn`, sharing run state.

**With Stage 3, the vertical slice is complete.** Next steps expand *within* the
proven loop (more enemies/behaviors, abilities, events, the belief meta-arc),
never breadth on an unproven core.

## Architecture principles (holding to these)
- **Data-driven content**, not hard-coded. Enemies/abilities/events/towns/
  characters are data; systems read them generically.
- **A run is a data structure** (serializable) — clean permadeath + meta.
- **Separate systems** (combat / map / town / meta) sharing run state, not one
  tangled loop. Current layout: `src/combat`, later `src/map`, `src/town`,
  `src/meta`; shared state in `src/core`.

## Anti-boredom priority when expanding combat (Bible §6b)
Enemy variety first → resource-cost depth second → synergy-over-numbers third →
gear/levels last. Do not lean on leveling/gear for freshness.

## Open questions — DO NOT invent answers (Bible §12)
These are deliberately unresolved. Flag them; don't paper over them in code.
- Names for the kingdom, capital, and King.
- What relights the Heartstone — and is relighting it even right?
- What exactly is the physical message object (sunstone shard? carved relic?).
- How is the King the linchpin, specifically (strongest sunblessed vs sole anchor)?
- Does the player carry a portable sunstone as the "ship"?
- Tone target: grim-and-tragic vs hopeful-against-the-dark.
- Tier 1 legends vs Tier 2 bench counts for the first build.
- What counts toward the "belief" meta-meter (clears / distance / delivered warnings).
- Which squads get marquee unique starts beyond King's Guard, and each one's
  one-line objective.
- One shared kingdom map vs bespoke maps per marquee squad (start shared/cheap).

Placeholder content used in the slice (Warden/Skirmisher/Ranger, the three mist
enemies, all stat values) is **programmer-art data**, not canon. Real roster and
balance come later.
