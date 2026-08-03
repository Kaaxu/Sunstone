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

### Stage 2 — The sacrifice economy  ⬜ (next)
Proves the *other half* of the core risk: resource-spend drama inside combat.
- Sunstone Charge as an in-fight meter.
- Abilities (data-driven) that cost Charge/life.
- The three-rung flare ladder: embers → recoverable health → max health (aging).
- Mist exposure drains Charge during a fight.
- Keep abilities genuinely expensive so "what do I spend" stays as loud as
  "where do I move" (Bible §6b warning 1).

### Stage 3 — The run wrapper  ⬜
Proves the between-combat loop.
- 3–4 travel nodes (FTL-style), mist drains Charge while travelling.
- One town: refuel Charge at a tithe (life) cost; maybe one recruit/item.
- A pursuer/clock advancing behind you (Highfleet "being hunted" feel).
- `RunState` as serializable data (roster, Charge, position, resources).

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
