# Sunstone — Game Bible

> Canonical design document. Sections 0–12 are the design; Section 13 is the
> build plan and is the entry point for anyone implementing. **Do not invent
> answers to the Section 12 open questions** — flag them (tracked in
> [ROADMAP.md](ROADMAP.md)).

A roguelike of light, sacrifice, and a kingdom dying from the edges in. You are
one of many messengers racing to warn the King before he rides into a trap.
Structure inspired by FTL. Tone inspired by Mistborn's mist-shrouded world.

If you are implementing this game: read **Section 13** first — it has the engine
call, the vertical slice to build first, and architecture principles. Build the
vertical slice before anything else; do not build breadth on an unproven core.
Items in Section 12 are intentionally still open — don't invent answers, flag
them.

## 0. The Locked Premise

The King has ridden out from the capital with his forces to destroy the threat
"once and for all." It is a feint. The King is the linchpin of the Heartstone
(see Section 3), so drawing him away from the center is the whole point: with him
gone, the Heartstone begins to fail and the dark starts eating the kingdom from
the edges in.

The King doesn't know. He rode out believing he was protecting the kingdom by
destroying a threat. He has no idea his leaving is the very thing that dooms it.
He would turn back in a heartbeat, if only someone reached him. That gap is the
emotional core of the story.

The player's frontier fortress learns the truth, too late to matter for
themselves. Their fort is falling. Before it goes dark, the commander sends out
every rider they have, each carrying the same warning: the King has ridden the
wrong way. It is a trap. Turn him back.

Most riders never arrive. The player is one of them.

Player knowledge: the player knows the gist (warn the King, it is a trap). They
do not know the full why (that the King is the linchpin, the deeper mechanics).
That stays sealed and leaks through the world.

**Three forces, one direction** (this is what makes the chase cohere):

- **The King's march = the doom.** He rides deeper into the trap; his absence is
  what kills the Heartstone. He is the moving finish line.
- **The advancing dark = the doom arriving.** As the Heartstone fails, the mist
  surges inward, consuming settlements behind you. Stakes made visible, not a
  random fog.
- **The enemy's hunters = the pursuer.** The faction that set the trap knows a
  warning got out and hunts the messengers to stop it reaching the King. THIS is
  the FTL "Rebel fleet" — an intelligent pursuer with a reason to chase you
  specifically. The mist is the terrain; the hunters are the chase.

On the message itself (the Goradel lesson): keep the message PLAIN. Its grandeur
comes from cost, dramatic irony, and total consequence, not from elaborate
content. A wounded man's simple warning can be the hinge the world turns on. Do
not inflate the words later; inflate the stakes and the cost of carrying them
(permadeath does this for free, see Section 5).

The message is a physical object. The warning has a physical form the messenger
bears and protects, ideally tied to the world's rules (a sunstone shard, or
something only the true warning could be carved on). Gives the abstract "message"
a real thing the player guards, the way FTL players guard their ship. TBD exactly
what it is.

## 1. The World

The sun is gone. A grey mist blankets the world, blocking the sky and swallowing
anything left outside the protection of light. Civilization survives only through
sunstones: golden stones that radiate warmth and push the mist away.

Every settlement exists because of its sunstone. A town's border is not a wall,
it is the edge of the light. Outside it, farms fail, roads vanish, travelers
disappear. The kingdom is slowly shrinking inward as territory is lost.

**The Mist.** Constant, not cyclical — eternal shrouded dark rather than a nightly
fog. Sunstones repel it. Unprotected areas eventually become lost, it grows
thicker over time, and safe routes can become unusable overnight.

It saps, it does not instantly kill. Exposure drains vitality and strength rather
than killing on contact (closer to Mistborn's uncanny mist than an instant-death
wall). This is deliberate: the edge of the light is a gradient you can push into
at a cost, not a hard wall. That is what creates real travel decisions — dash
through mist to save time and arrive weakened, or take the long safe road.
Mechanically this drain should share a currency with the tithe/charge economy so
everything points at one resource.

The kingdom's greatest enemy is not an army. It is the slow disappearance of the
world.

Open threads:
- What is the mist — natural, magical, or alive? Has it always existed?
- Is it growing stronger, or are the sunstones weakening? (Answer: both, see §3.)

## 2. Sunstones & The Death Economy

Light and power both run on offered years of human life.

**The tithe.** Sunstones must be fed. People touch the stone and offer a portion
of their remaining lifespan to keep it burning. Every citizen contributes,
because without it the light fails and the mist returns. The kingdom has built
its whole civilization on sacrificing the future to survive the present.

**Sunblessed.** Some who tithe emerge changed, granted supernatural power tied to
the stone (light manipulation, mist resistance, strengthening a stone, combat).
The gift consumes life. Whether the cost is paid once at blessing or continuously
through use is answered mechanically below: using a power drains Sunstone Charge,
and hard tithes cost the user years.

**Flaring (the risk ladder).** A sunblessed can flare their power, pushing past
normal limits, drawing first on the light stored in embers/sunstones, and when
that runs out, on their own life. This turns the resource meter into a "push past
the limit at a terrible price" mechanic — the whole life-for-power theme expressed
as one tense choice.

Design it as a three-rung ladder so flaring stays frequently tempting, not
hoarded (a permanent-only cost becomes the unused-elixir problem — nobody spends
it):

1. Spend stored light first (embers/Charge). Cheap, normal.
2. On empty, flaring costs recoverable stamina/health. Stings, but you bounce
   back, so players reach for it often.
3. Pushed further, it burns max health, read narratively as the sunblessed aging
   from overuse (max-health loss = aging, ties straight into "years as a
   resource"). This is the frightening deep end. Per-run, so no cross-run
   hoarding anxiety.

One button, three tiers of desperation. Named sunblessed like the Ashen Woman are
built around rung 3 — they age visibly as they flare.

**Naming glossary (locked for now):**
- **The Shroud** — the mist (or just "the mist").
- **Sunstones** — the anchor stones that hold settlements' light.
- **Heartstone** — the great original stone every other was seeded from; sits at
  the center.
- **Embers** — portable spheres of stored light. Framed as survival gear, not
  currency: they both protect a team from the Shroud and power sunblessed
  abilities. (This survival-gear framing, plus the distinct word, is what keeps
  them from reading as Stormlight spheres.)
- **Warmth / light** — the stored energy inside embers and stones.
- **Sunblessed** — the powered.
- **Capital name** — still open (candidate: "Sunstone").

Open threads:
- Is becoming sunblessed random, or can it be sought?
- Are sunblessed respected, feared, or controlled? Who runs the tithe system?
- Is there a black market in lifespan? Forced tithing?

## 3. The Central Crisis

The surface message is simple: the King rode the wrong way, redirect him.
Underneath sits the real truth, which the designer should know even though the
player does not.

**The truth (three causes, intertwined):**

1. **Sabotage.** Someone is deliberately severing the sunstone network and staged
   the feint that lured the King out. This is the antagonist's hand.
2. **The death spiral.** The kingdom was already running out of willing
   offerings. Fewer people, less light, more deaths, fewer people.
3. **An adapting mist.** The mist has grown stronger, so old tithe rates no
   longer hold the line.

**Why the trap is catastrophic (LOCKED):** The King is the linchpin of the
Heartstone. His presence at the center is what sustains it (whether as its
strongest sunblessed or the only one who can feed/anchor it, TBD). The trap's
whole purpose is to lure him far enough from the Heartstone that it fails while he
is away. Pull him out and the heart goes dark, cascading outward through every
settlement in a chain no one can stop once it starts.

This is what makes the plain message world-scale: delivering "turn the King back"
doesn't save a battle, it saves the sun. Failing doesn't lose a fortress, it ends
everything. (Chosen over the "real strike hits the capital behind him"
alternative, which was smaller in scale.)

The trap's designer is the antagonist.

## 4. The Heartstone

The original sunstone. Every other stone was seeded from it, and it sits at the
center of the kingdom. It is dimming, not dead — failing outward from the edges
first, which is why frontier forts go dark before the capital notices.

The messenger's job is not to fix this. It is to warn those who can. But the
designer should decide now: what relights it, and is saving the kingdom on these
terms even the right call? (The death-spiral angle makes that a genuine question,
and good ending fuel.)

### 4b. Enemies & The Dark Force

Current direction: a split. The mist naturally produces monsters as environmental
threat, no backstory required — these are the bread-and-butter combat encounters.
Story weight and motivation are concentrated in one antagonist faction (the hand
behind the sabotage and the King's trap) rather than spread thin across many
half-explained enemies. One well-motivated antagonist beats ten sympathetic
monster types.

Deliberately NOT tied to the tithe. The tithe stays morally neutral — a real
bargain that keeps people alive, not a secret crime. When enemy motivation does
get developed, it should come from elsewhere (competition for a shrinking lit
world, a rival survival strategy, or belief that the kingdom has it backwards) so
the tithe keeps its ambiguity.

Monster design hook: since the mist saps vitality, its creatures can feed on
strength and vitality rather than simply tearing prey apart. That gives them a
combat identity tied directly to the setting.

Parked (promote a monster into a faction later if a good idea shows up):
- The antagonist faction now has a concrete gameplay role: their hunters pursue
  the messenger across the map (see §0). Who exactly they are is still open.
- Do any monsters have hidden origins worth revealing?

## 5. The Messenger & Roguelike Structure

The player is a courier, not a chosen hero — someone who survived long enough to
carry the warning farther than the others.

Each run is a different messenger attempt during the same crisis. When one dies,
another rider continues, and the kingdom's fate advances. This is not a time loop.
It is many attempts against one worsening situation, which is why permadeath needs
no hand-wave here.

## 6. The Journey

Travel inward toward the capital through connected regions:

Frontier Fortress → Abandoned Villages → Border Keeps → Trade Roads → Inner
Kingdom → Capital

The mist reshapes the route constantly. At each step the player chooses:
- **Safe route:** longer, fewer supplies and rewards, less charge drain.
- **Mist route:** shorter, dangerous, unique encounters, heavier charge drain,
  possible permanent consequences.

**Map model: FTL bones, Highfleet soul.** Discrete nodes you hop between (FTL,
cheap and readable) rather than a continuous physical map (Highfleet, expensive).
But borrow Highfleet's feeling of being hunted: the darkness (or a pursuer)
advances across the nodes behind you on a clock. Linger too long and it catches
up. This gives the "keep moving or die" tension without fuel modeling or radar
evasion. A "lie low and let the pursuer pass" node can be added later if the core
proves fun.

Combat: turn-based tactical, grid-based (Battle Brothers direction). Full detail
in §6b.

### 6b. Combat

**Chosen direction:** turn-based grid tactics, Battle Brothers-style, at small
scale. Turn order by Speed, classic RPG stats, variable squad sizes deployed onto
a compact grid (Into-the-Breach-sized, NOT Battle-Brothers-large, to keep fights
punchy for a roguelike with many battles per run). Three roles map to
reach/position: backline (ranged), mid (skirmisher / long melee), frontline (tank
/ fighter). Limited movement per turn. Sunblessed abilities cost Charge/life to
use.

Why grid over Darkest Dungeon: the instinct kept returning to maneuver-based
combat (positioning as the pleasure) rather than defending a fixed formation.
Grid also absorbs variable squad sizes gracefully — a squad of three or seven is
just different unit counts on the same board, where a fixed rank line gets awkward
at the extremes. Rows/positions define role and reach; they must NOT become a
rank-shuffle puzzle where you fight to reform your line every turn. Position
changes slowly and by choice.

Two warnings attached to this choice (do not ignore):

1. **Protect the resource layer.** A rich grid pulls player attention toward
   maneuver and can bury the sacrifice/resource drama the whole game is built on.
   Battle Brothers itself has almost no agonizing-spend layer. So deliberately
   keep sunblessed abilities genuinely expensive and make Charge drain matter
   inside fights, so "what do I spend" stays as loud as "where do I move."
2. **Prototype early.** Grid tactics is the biggest, most engineering-heavy system
   in the game (pathfinding, movement, LoS, terrain, AI). Build a tiny playable
   version BEFORE building regions and roster on top of it. If maneuver +
   resource-spend feels good together, commit. If the grid smothers the theme,
   strip toward a tighter Darkest-Dungeon formation and keep resources in front.
   Darkest Dungeon's tighter model is the documented fallback.

Scope discipline for the first grid build (hold the fiddly systems as later
additions):
- **Movement:** limited per turn (not free across the board) — this is what makes
  position a real choice.
- **Flanking:** simple to start (attacked from two sides = penalty). Directional
  facing can come later.
- **Terrain:** minimal or none at first (clean grids). Terrain multiplies
  per-encounter design work; add it as enrichment once core combat is fun.

**Anti-boredom** (applies to whichever combat model wins): combat gets boring when
the optimal move never changes. Keep it fresh, in priority order:

1. **Enemy variety is the #1 tool.** Build 15–20 distinct enemy behaviors
   (punishes backline, scales over time, must be killed in order, shields allies,
   drains your Charge, etc.). Each new enemy is a new puzzle that recombines your
   existing abilities. Invest here BEFORE gear or levels.
2. **Resource cost as depth.** Every ability spends life/Charge, and Charge drains
   just from being in the mist. "Can I afford this?" makes the same fight play
   differently depending on run state. Free depth from systems already designed.
3. **Growth via new abilities and synergy, not bigger numbers.** Characters gain a
   few new abilities over a run (FTL/Spire-scale, not a long RPG curve), each
   opening new combos (one marks a target, another bonus-hits marked; a tank pulls
   enemies into a skirmisher's AoE). Synergy is the good version of "getting
   stronger" — it changes decisions, not just values.
4. **Gear/levels are the WEAKEST lever, lean on them lightly.** Occasional,
   situational items from towns (a rare tool that changes playstyle, not a +1
   treadmill). Most long-term growth is already handled by metaprogression
   unlocking new squads/characters (variety across runs, not power within one). No
   deep gear or leveling system needed.

## 7. Resources & The Core Meter

**Sunstone Charge** is the central meter (Sunstone's answer to FTL's hull). It
represents your group's protection from the mist and it depletes from two sources:

1. Passively while traveling, faster in heavier mist.
2. Actively when a sunblessed power is used.

When charge hits zero, the mist gets in. That is your fail-state pressure.

Refilling charge is a tithe. At settlements, a crew member or a local offers years
to recharge the stone. Every refuel carries a moral cost, not just a transaction.
This is what keeps the death economy a system the player feels, not just lore they
read.

Other resources:
- **Supplies** (food, medicine, equipment)
- **Morale** (willingness to continue)
- **Gold** (repairs, recruitment, supplies) — gold buys things, life buys light.
  Keep them separate.

Gameplay loop: Choose route → Travel → Encounter → Decision → Combat / Event →
Resources / Upgrades → Continue.

**Towns & settlements (Highfleet-style stops with tradeoffs).** Settlement nodes
are where you refuel Charge (at a tithe cost), recruit, resupply, and occasionally
pick up a situational item or a rumor. Borrow Highfleet's tension: stopping is
itself a tradeoff. Time spent in a town is ground lost — the hunters close and the
King rides further while you linger. Don't make towns identical shops; make each
one a small situation with personality:
- A town with a big sunstone offers cheap Charge, but the enemy watches it.
- A desperate town has little to give, but a rare recruit.
- A proud town won't tithe to strangers. Variety in stops is an anti-boredom tool
  for the between-combat layer, the same way enemy variety is for combat.

### 7b. Progression & Metaprogression

Philosophy: unlock-based, not power-based. What persists between runs is roster,
access, and knowledge — not permanent stat growth. Each new squad is a different
playstyle (a sidegrade), not a stronger version of the last. This fits the fiction
(a brand-new rider isn't stronger because a previous unrelated rider died) and
keeps player skill meaningful. Modeled on FTL, not Hades/Rogue Legacy.

The FTL mapping:
- FTL ship → **starting squad/company.** Each unlocked squad is a distinct
  opening. Messenger Company (fast, diplomatic, weak combat); Soldiers (combat
  strength, less speed); Cavalry (can skip encounters). No "best" squad — they are
  sidegrades with different risk profiles.
- FTL layouts (A/B/C) → **squad variant loadouts.** Play well with a squad to
  unlock variants that start with different gear or member mix. Cheap content
  multiplication: one squad becomes several distinct openings.
- FTL quest unlocks → **event-locked characters/squads.** Rare named legends met
  only by taking dangerous routes through the right region (already in §8).
- FTL progress unlocks → **reach-a-region unlocks.** Get deep enough with a squad
  and the next opens up.
- Sunblessed = **the Crystal Cruiser.** The rarest, most quest-heavy unlock — a
  whole new layer gated behind a multi-step accomplishment. Rare, and shows up
  later, not run one. (See §8.)

**Marquee squads with unique starts (the premium unlocks).** MOST squads share the
default edge-to-center run and differ only in loadout (cheap). A SMALL number get
distinct starts/directions/objectives as headline unlocks. Example: King's Guard
starts at the capital and rides OUTWARD to reach the King before the trap closes,
inverting the map's risk gradient (mist gets worse as you go, not better). Do not
give every squad a unique start — that kills the specialness and quadruples the
work. Each special-start squad needs its own one-line reason-for-being so
objectives stay coherent. These marquee squads are the bridge to the §10 alternate
campaigns.

**The Alarm meta-arc (the narrative spine, Hades-inspired but distinct).** The
meter is **Alarm** (renamed from "belief" — that word is reserved for the world's
religion; see §14). The metaprogression is diegetic: over many runs the capital
is slowly roused to credit the warning, and Alarm is what unlocks better squads.
This makes every unlock a story beat and answers "why would the capital commit
the King's Guard?" — because the warnings finally moved them.

How Alarm actually accumulates: not one hero convincing them, but volume of
corroboration. More and more messengers arrive from more and more surrounding
forts, all carrying the same warning, until the sheer weight of independent
reports breaks the capital's doubt. One fort crying wolf is ignorable; a dozen
forts all sending riders is a pattern they can't dismiss. This fits the "one of
many messengers" premise exactly — each run is another rider adding to the pile.

- Early: you're one voice among a frontier nobody heeds. Warnings get dismissed.
- Middle: reports pile up from many forts; the capital starts dispatching real
  squads (Soldiers, Knights).
- Late: the corroboration is undeniable and the capital commits the King's Guard
  itself — the payoff of the whole meta-arc.

Two rules to keep the Alarm arc healthy:
1. **Always move the needle.** Like Hades' per-run story drips, progress must be
   visible incrementally — slightly different dialogue, a more receptive council,
   a rumor — so the player always sees it before a full squad unlocks.
   "Doesn't do much early" must not mean "feels like nothing."
2. **Progress counts, not just wins.** Alarm itself advances only on delivered
   warnings (§14), but partial/failed runs must still visibly move the world via
   event/sidequest unlocks — so failure stays meaningful and fits the fiction.

Known risk: pure unlock-based meta can feel like "slightly different ships
repeating a short trip" (a real FTL criticism). The fix is NOT power creep — it's
making each squad/variant play genuinely differently, different enough that a new
one feels like a new game.

## 8. Characters

Both flavor and mechanics matter equally, and the target is a deep roster (10+).
To keep that survivable for a first build, characters come in tiers.

**Design rule:** Every named character should bend the Sunstone Charge economy in
a distinct way, not just offer flat stat bonuses. Cool-looking and mechanically
distinct is what makes a character memorable.

Example directions:
- High power, brutal charge drain — a high-risk gamble.
- Can tithe on the move, refilling charge mid-route at a life cost.
- A mist-walker who slows passive drain, opening dangerous routes.
- A non-blessed veteran who costs no charge at all — the reliable anchor.

**Tier 1 — Legends (a few, deep).** Full art, unique mechanic, dialogue, and story
ties to the trap and the King. Earned through progression (Model 2) or locked
inside specific events (Model 3). Avoid pure random recruitment for these — a
coin-flip legend feels cheap.

Starting concepts:
- **Ser Halden, the Last Rider.** King's Guard who was with the King's column and
  turned back to carry the warning himself. Knows the route the King took. Strong
  in combat but haunted (morale penalties). His presence hints at what lies ahead.
- **The Ashen Woman.** A sunblessed so drained by past tithes that she is
  physically ancient. Devastating power, but every use visibly ages her toward
  death. The tragic gamble.
- **Col, the Tithe-Boy.** A kid who keeps surviving tithes that should have
  blessed or killed him, and is neither. Cheap to keep, unsettling, and a lore
  thread: why won't the stone take from him?

**Tier 2 — Bench (wider, lighter).** "Cool archetype" characters. Mechanically
distinct via the charge economy, but lighter on writing — a line or two of flavor
rather than a full arc. This is how you reach a deep roster without drowning in
scope. Put the archetypes you simply like the look and feel of here.

**How named characters enter a run.** Recommended mix:
- **Unlockable roster (spine):** earn legends permanently through play, then they
  can appear or be chosen in later runs. Fits the "different groups answering the
  call" theme.
- **Event-locked (surprise):** a few legends live inside specific node events,
  rewarding exploration of dangerous routes.

**Sunblessed are rare, and a LATER layer.** Sunblessed are not available from run
one. Early runs are ordinary couriers and squads learning the mist; sunblessed is
the game opening up in a second act. Gate them behind an accomplishment, not a run
counter (reach a region, survive a specific event), so the first sunblessed
entering your roster feels like a threshold you crossed, not a timer that expired.
This is the "Crystal Cruiser" tier of the progression (see §7b). Holding blessed
powers back also gives the mist/vitality economy room to grow instead of spending
your best toys immediately.

## 9. Squads (base crew)

Beneath the named characters, runs are carried by squad types that change how a
run plays:

Messenger Company (fast, diplomatic, weak in combat) → Soldiers → Swordsmen →
Cavalry (bypass encounters) → Knights (powerful, expensive) → King's Guard
(late-game elite).

Progression is not one person getting stronger, it is unlocking different groups
willing to answer the kingdom's call.

## 10. Future Stories (post-launch, do not scope into first build)

Alternate campaigns and perspectives, once the first is complete:
- **Military Campaign** — a force sent after the warning arrives, holding
  territory.
- **Expedition Campaign** — a group hunting the origin of the mist.
- **Royal Campaign** — the King's Guard defending the capital.
- **Sunblessed Campaign** — powerful individuals trying to understand the stones.

## 11. Core Themes

- Survival versus sacrifice.
- Ordinary people carrying impossible burdens.
- A civilization built on borrowed time.

The question: **How much of the future are you willing to sacrifice to survive
today?**

**Tone (locked): bleak world, defiant heart.** The setting is dying and the cost
is real (permadeath), but the act of carrying the warning is the hope. Mistborn-
like — the darkness is genuine, heroism still matters. Not pure grimdark; not
cozy. See §14.

## 12. Open Questions (parking lot) — DO NOT invent answers

**Resolved** (see §14 for details):
- ~~Name for the kingdom, the capital, and the King.~~ → Solenne / the Sunlands,
  Meridia, King Aurel; frontier fort **Dawnhold**.
- ~~What exactly is the physical message object.~~ → A carved **proof-relic**.
- ~~Does the player carry a portable sunstone as the "ship"?~~ → The party carries
  **embers** (portable light); the *message* is a separate relic.
- ~~Tone target.~~ → Bleak world, defiant heart.
- ~~What counts toward the meta-meter (now **Alarm**, not "belief").~~ →
  **Delivered warnings only**; other progression comes from event/sidequest
  unlocks.

**Still open:**
- What relights the Heartstone, and is relighting it the right thing to do?
- How is the King the linchpin, specifically (strongest sunblessed, or sole anchor
  of the Heartstone)?
- How many Tier 1 legends vs Tier 2 bench for the first build?
- Which squads get marquee unique starts beyond King's Guard, and what is each
  one's one-line objective?
- One shared kingdom map with varied start/goal nodes, or bespoke maps per marquee
  squad? (Start shared/cheap.)
- ~~Relic-vs-Alarm reconciliation / delivery-vs-win.~~ → RESOLVED (§14): Alarm
  spine — deliver to Meridia to raise Alarm, reach King Aurel (gated by Alarm)
  to win; the relic authenticates, corroboration convinces.

## 13. Production & Build Plan (read this first if you are implementing)

This section is for whoever builds the game. The sections above are the design;
this is how to start.

**Engine.** Godot (2D, free/open-source, no revenue cut, fast to iterate, scales
to a content-heavy game). Unity is the fallback if its asset/tutorial ecosystem is
later wanted. Do NOT roll a custom engine — this game is content-heavy and needs
engine scaffolding so effort goes into game content, not tooling.

**Build philosophy: slice first, then grow toward the full vision.** The intended
end state is the full vision described above (deep roster, grid tactics,
meta-narrative, multiple campaigns). But it must be built slice-first: build the
smallest playable thing that proves the core loop is fun, then expand in playable
stages. Never build breadth (regions, roster, art) on top of an unproven core. The
full vision is the destination; the slice is how we avoid building for months in
the wrong direction.

**THE VERTICAL SLICE (build this first, before anything else).** The riskiest
unproven assumption is that grid combat + the ember/flare resource-sacrifice
economy is fun. Everything rests on it. So the first build is the cheapest thing
that tests it. Programmer art (rectangles/placeholder sprites), no story, no
polish:
- One squad of a few units with classic stats (attack, stamina, speed, health)
  and 3 roles (backline ranged / mid skirmisher / frontline tank).
- A compact combat grid (Into-the-Breach-sized), turn order by Speed, limited
  movement per turn, simple flanking, no terrain yet.
- The ember/Charge economy in-fight: abilities cost stored light; Charge drains
  from mist exposure.
- The flare mechanic (three-rung ladder: embers → recoverable health → max
  health/aging).
- A few enemy types (start with 3–4 distinct behaviors, not stat clones).
- A tiny run: 3–4 travel nodes with mist draining Charge, plus one town (refuel
  Charge at a tithe cost, maybe one recruit/item), and the sense of something
  advancing behind you.

Goal: play it and feel whether the core loop grips. If yes, expand. If no, fix the
core before building anything else.

**Architecture principles** (decide at build time, but hold to these):
- **Data-driven content, NOT hard-coded.** Enemies, abilities, events, towns, and
  characters must be defined as data (files/resources/tables), so authoring the
  eventual 15–20 enemies, deep roster, and many events means adding entries, not
  writing new code each time. This single choice decides whether content authoring
  is pleasant or agony.
- **A "run" is a data structure.** Represent a run's state (roster,
  embers/Charge, position on the node map, resources) as serializable data, so
  runs, permadeath, and meta-progression are clean to reason about.
- **Separate combat, map/travel, town, and meta-progression** as distinct systems
  that share the run state, rather than one tangled loop.

**Art — CHOSEN (2026-08-03).** 32×32 pixel-art sprites, 3/4 top-down,
**medieval-fantasy** subject (knights, men-at-arms, spearmen, archers, the
King's Guard, mist-beasts; mail/plate/tabards, Solenne's sun heraldry),
silhouette-first, on a fixed cold-world / warm-light palette; produced AI-assisted
then hand-cleaned. Chosen for producibility at volume (deep roster +
heavy enemy variety), per this section's original mandate. Full spec, palette,
and pipeline: `docs/ART_STYLE.md`. See §14.

**Anti-boredom priority when expanding combat (from §6b).** Enemy variety first →
resource-cost depth second → synergy-over-numbers third → gear/levels last. Do not
lean on leveling/gear to keep combat fresh; lean on enemy behaviors and the
resource economy.

**Scope warning.** This is honestly a multi-year project at full scope. That is
fine, but it makes slice-first non-negotiable. Every stage should be playable.
Scope, not idea quality, is what kills projects like this.

## 14. Canon Decisions (locked)

Design decisions resolving items from §12. Most recent first.

### 2026-08-03 — first world-decisions pass

- **Tone:** Bleak world, defiant heart. Dying setting, real cost (permadeath),
  but carrying the warning is the hope. Mistborn-like — darkness genuine,
  heroism still matters. Not grimdark, not cozy.
- **The message object:** A **carved relic** bearing the warning — proof of
  authenticity only the true warning could carry. NOT a sunstone shard; the
  message is decoupled from the light economy. The party still carries **embers**
  as portable light (this is the §12 "portable sunstone as ship"), but the
  *message* is a separate relic they guard and must keep with a living bearer.
- **Alarm** (the meta-meter — renamed from "belief"; the §7b "belief meta-arc"
  is the **Alarm** meter): the capital being roused to act as warnings mount.
  Advances **only on delivered warnings** — not distance or failure. Other
  progression comes from **FTL-style events / sidequests** that unlock new squad
  configurations, zones, and characters, so exploration and partial runs still
  yield progress (just not Alarm). Refines §7b rule 2: "progress counts" now
  lives in the event-unlock layer, not an Alarm drip.
  - **"Belief" is reserved** for the world's religion/faith flavor (there will be
    a faith of the sun in Solenne), so it must NOT be used for this meter.
- **Names (canon):**
  - Kingdom / realm: **Solenne** (formal), colloquially **the Sunlands** (the lit
    living lands).
  - Capital: **Meridia** — the center; the Heartstone sits here.
  - King: **King Aurel**.
  - The player's frontier fortress (falls in the premise): **Dawnhold**.
- **Art direction:** 32×32 pixel art, 3/4 top-down, **medieval fantasy**
  (knights/men-at-arms/tabards/heraldry, mist-beasts), silhouette-first, fixed
  cold-world / warm-light palette; AI-assisted then hand-cleaned. Full spec in
  `docs/ART_STYLE.md`. Placeholder rectangles remain until real sprites exist.

### 2026-08-05 — run-length target

- **A full winning run targets ~60–90 minutes.** Genre calibration: longer than
  Hades (~30 min, deliberately short for its meta), near Slay the Spire (~1–1.5h),
  short of FTL's ~2h. Chosen over a 1–2h aspiration because turn-based tactics +
  permadeath make the top of that range fatiguing/punishing; grow toward 2h later
  if the content and failure-reward layer prove out.
- **Implications this locks in:**
  - The journey needs roughly **12–20 encounter nodes** across its regions (today
    a run is ~5 min / one hop — that's the gap to close, later).
  - **Enemy variety is non-negotiable** (§6b): ~10–15 fights per run means near-
    identical fights would kill it.
  - Long runs + permadeath + Alarm-only-on-delivery (§14) = a failed 80-minute run
    yields zero Alarm. The **event/sidequest-unlock layer must give failed/partial
    runs real progress**, or long failures feel like pure punishment. This is the
    single most important thing to get right for long runs.

- **Campaign shape (Alarm spine):** Each run's objective is to carry a warning
  to the **capital, Meridia**. A successful delivery raises **Alarm** (the meta
  spine) and unlocks better squads. The **campaign is won** only once Alarm is
  high enough to reach **King Aurel** on his march and turn him back — the finale,
  not a per-run event. This resolves both tensions: the relic *authenticates* a
  warning (it isn't a hoax), but one fallen fort is still dismissible, so it takes
  **many corroborating deliveries** before the kingdom will act on recalling its
  King. The relic proves; the volume convinces. ("Delivery" = reach Meridia;
  "win" = reach the King, gated by Alarm.)
