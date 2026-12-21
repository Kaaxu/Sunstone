# Sunstone — Game Bible (v2)

> Canonical design document for **version 2**, forked 2026-12-19. Version 1
> (free-roam map, turn-based grid combat) is preserved on the `v1` branch.
> **The code here is still the v1 game**; only the design has moved.

A roguelike of light, sacrifice, and a kingdom dying from the edges in. You are
one of many messengers racing to warn the King before he rides into a trap.
Structure inspired by FTL, combat by FTL and RimWorld, tone by Mistborn.

**The game in one paragraph.** Cross a dying, grey land by day and dread the
night. Choose your routes, your load, and when to rest while shades hunt you.
Fight short, pausable battles where your people act for themselves and you decide
what to sacrifice.

**How to read this document.** New v2 material is tagged:
- **[Decided]**: agreed direction. Build to it.
- **[Proposed]**: a suggested way to do it that has not been confirmed. Every
  number in v2 material is a placeholder to tune, even under a Decided heading.

Untagged text is carried over from v1 and still stands. Do not invent answers to
the Section 12 open questions; flag them.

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
- **The shades = the pursuer.** **[Decided]** Ancient mist spirits (§4b) that
  hunt the messengers across the map. This is the FTL "Rebel fleet". Whether the
  faction that set the trap commands them is open (§12). The mist is the
  terrain; the shades are the chase.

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

**[Decided]** The sun is dying, not gone. By day it is a pale white disc behind
endless cloud, in a grey sky over a misty land. You can see the world: ruins,
forests, roads, far-off towns. Night is true dark.

Civilization survives through sunstones: golden stones that radiate warmth and
push the mist and the dark away. Daylight is enough to travel by, but it is too
weak to keep anyone safe for long. A sunstone is what gets a town through the
night.

Every settlement exists because of its sunstone. A town's border is not a wall,
it is the edge of the light. Outside it, farms fail, roads vanish, travelers
disappear. The kingdom is slowly shrinking inward as territory is lost.

**Day and night.** **[Decided]** Day is grey but visible; night is true dark.
**[Proposed]** This cycle is the clock the whole journey runs on (§6). Days get
shorter as the Heartstone fails, so later regions have less daylight. That is the
difficulty curve and the story told through the same thing.

**The Mist.** Always present, thin in places and thick in others. Sunstones repel
it. It thickens over time, and safe routes can become unusable overnight.

It saps, it does not instantly kill. Exposure drains vitality and strength rather
than killing on contact. The edge of the light is a gradient you can push into at
a cost, not a hard wall, and that is what creates real travel decisions. The
drain shares a currency with the tithe/ember economy so everything points at one
resource.

The kingdom's greatest enemy is not an army. It is the slow disappearance of the
world.

**Things live in the mist.** **[Decided]** Old, hungry spirits with no bodies of
their own. A person's inner light keeps them out; when it fails, one gets in and
wears them. See §4b.

Open threads:
- Where do the spirits come from, and has the mist always held them?
- Is it growing stronger, or are the sunstones weakening? (Answer: both, see §3.)

### 1b. The Two Nations

**[Decided]** Two peoples, forced to live and fight side by side.

- **Solenne** (the Sunlands): a medieval kingdom of knights, men-at-arms,
  heraldry, sunstones, the tithe, the King, and the faith of the sun.
- **The eastern nation** (name open): a samurai-like people. **Their sun went out
  generations ago.** Their Heartstone failed, their homeland was lost to the mist,
  and the survivors fled west. Solenne took them in, but as sworn swords and
  second-class subjects rather than equals. Knights and eastern swordsmen fight
  together and do not fully trust each other.

They have watched this happen before. Solenne's crisis is the eastern nation's
history repeating, and they know it.

### 1c. History

**[Decided]** History matters and should be developed. **[Proposed]** Outline:

1. **The first sun:** both nations have Heartstones and live as rivals.
2. **The eastern fall:** their stone fails, their land is lost to the mist, and
   refugees flee to Solenne.
3. **Now:** Solenne's Heartstone is failing the same way, while the King rides out
   into a trap.

Open: why the eastern stone failed, and whether it was the same cause now
threatening Solenne.

### 1d. Naming Conventions

**[Decided]**
- **Solenne:** French and Latin roots, with sun and dawn themes (Solenne, Meridia,
  Aurel, Dawnhold). Common folk get plainer English-style names.
- **The eastern nation:** Japanese-inspired sounds, but no real Japanese words, so
  it reads as its own place. **[Proposed]** Long names that carry ancestors in
  them, against Solenne's short ones.

## 2. Sunstones & The Death Economy

Light and power both run on offered years of human life.

**The tithe.** Sunstones must be fed. People touch the stone and offer a portion
of their remaining lifespan to keep it burning. Every citizen contributes,
because without it the light fails and the mist returns. The kingdom has built
its whole civilization on sacrificing the future to survive the present.

**Sunblessed.** Some who tithe emerge changed, granted supernatural power tied to
the stone (light manipulation, mist resistance, strengthening a stone, combat).
The gift consumes life. Whether the cost is paid once at blessing or continuously
through use is answered mechanically below: using a power drains embers,
and hard tithes cost the user years.

**Flaring (the risk ladder).** A sunblessed can flare their power, pushing past
normal limits, drawing first on the light stored in embers/sunstones, and when
that runs out, on their own life. This turns the resource meter into a "push past
the limit at a terrible price" mechanic — the whole life-for-power theme expressed
as one tense choice.

Design it as a three-rung ladder so flaring stays frequently tempting, not
hoarded (a permanent-only cost becomes the unused-elixir problem — nobody spends
it):

1. Spend stored light first (embers). Cheap, normal.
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

**The faith of the sun.** **[Decided]** Solenne's religion ("belief" is its word,
§14). It treats the tithe as holy and the sunblessed as chosen. It also keeps the
**Last Light**: a rite for someone who has turned or is turning. A priest, or a
friend, speaks the person's name one last time and ends them, so the spirit does
not keep their body.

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

**[Decided]** The monsters are **spirits from the mist that take people over.**
They are enemies, plainly: scary, monstrous, evil-spirit horror. No sympathetic
reveal planned.

**How it happens.** Everyone's inner light keeps the spirits out. When it fails,
from exposure, exhaustion, grief, or no reason at all, a spirit gets in and wears
the person. What comes out is not them; it only uses them.

**Random turnings.** **[Decided]** Anyone can be taken at any time, even inside a
town in full light. It happens more often as the Heartstone fails, so the world
visibly gets worse. This is the core tragedy: a baker at dawn, a child at a
wedding. **[Proposed]**
- In towns, someone sometimes turns while you are there, and that is the fight.
- In your squad it is rare and usually comes with a warning (someone going quiet,
  staring into the mist), with a chance to act or give the Last Light yourself.
- If the Heartstone fails completely, everyone turns.

**What makes them scary.**
- **They look right at first:** too still, a head turned too far.
- **They use the person's voice:** calling names, crying for help, repeating the
  last thing the person said.
- **They break the body:** the longer a spirit wears someone, the less human they
  look.
- **They hate light:** embers flicker near them, and they go for your light first.

**Enemy stages.**
1. **The Turned:** just taken, still nearly human. The most unsettling to fight.
2. **The Worn:** worn for a long time; twisted, fast, clearly monstrous. The
   everyday enemies.
3. **Shades:** ancient spirits that have worn and discarded many bodies; mostly
   shadow, with scraps of old armor and old voices. The elites that hunt you.

What someone was shapes what they become: a turned knight keeps the armor, a
turned archer still shoots, wrongly. **[Proposed]** Spirits can also wear
animals; those are the mist-beasts.

**The antagonist faction.** Someone still set the trap and is sabotaging the
sunstones (§3). Who they are is open, and so is whether they command the spirits.
**Dropped ideas** (do not use): the villains being people left behind in the
eastern homeland; the mist erasing memory.

**The tithe stays morally neutral:** a real bargain that keeps people alive, not a
secret crime. Enemy motivation must come from elsewhere.

**[Proposed] Shades as hunters.** A small set of distinct, named shades rather
than a faceless pack, each breaking a normal combat rule (ignores the front line,
snuffs out embers). They barely move by day and gain ground fast at night. Being
caught means an elite fight, not an instant loss.

**Pass bosses.** **[Decided]** Something holds the pass at the end of certain
regions (§6a). **[Proposed]** These can be named shades: one hunts you through
the region, then makes its stand at the pass, wounded if you already hurt it on
the road.

Naming note: v1 has an ordinary enemy called the Shade Stalker. Rename it when
shades are built, so "shade" always means an elite.

## 5. The Messenger & Roguelike Structure

The player is a courier, not a chosen hero — someone who survived long enough to
carry the warning farther than the others.

Each run is a different messenger attempt during the same crisis. When one dies,
another rider continues, and the kingdom's fate advances. This is not a time loop.
It is many attempts against one worsening situation, which is why permadeath needs
no hand-wave here.

**The fallen.** **[Decided]** At certain points, such as a pass held by a boss,
you find the corpses of others who tried to get through. This shows "many riders,
one crisis" in the world itself. See §6 for how it plays.

**Named characters and death.** **[Decided]** A named character who dies in one
run can appear in a later one. The game does not explain this.

## 6. The Journey

Travel inward toward the capital through connected regions:

Frontier Fortress → Abandoned Villages → Border Keeps → Trade Roads → Inner
Kingdom → Capital

**Map model.** **[Decided]** FTL-style nodes: branching paths with different
routes to the end, and dark zones that need light to cross. Replaces v1's
free-roam map.

**[Proposed] Structure.**
- Four playable regions (Abandoned Villages to Inner Kingdom), each a small,
  randomly generated branching map. You visit about 4-5 nodes in each.
- All nodes and roads are visible from the start. What is *at* a node is visible
  in the light and hidden in the dark.
- Node types: fight, town, event, ruin to scavenge, and the region's exit.
- Backtracking is allowed and costs a hop.

**[Proposed] Roads: embers buy time.**

| Road | Ember cost by day | Trade-off |
|---|---|---|
| Open | 0 | Safe, but the long way round |
| Mist | 1 | More direct; you can't see what is at the far end |
| Deep dark | 3 | Skips ahead; rare events and recruits, worst fights |

With no embers you can still take a dark road, but someone pays in max HP. You
are never stuck, and there is no sudden exposure death.

**[Proposed] Day and night.** Each day holds a limited number of hops, set by the
squad's load (§7). At night every road is dark and costs embers. Each dusk asks:
- **Camp:** recover stamina and burn a few embers; the shades close in.
- **Push on:** keep your lead; spend more embers and get more tired.
- **Reach a town:** rest safely, if the day was planned well enough.

**[Decided]** Night travel is a gamble, for when a shade is close or the goal is
near. Camping is the normal way to end a day, and people need rest (§6c).

### 6a. The Passes

**[Decided]** Certain sections end at a pass with a boss or similar threat
blocking it, and the corpses of those who failed lie in front of it.

**[Proposed] What the corpses do.**
- **They warn.** The way they died hints at the threat: scorched bodies mean fire,
  bodies all facing away mean something came from behind.
- **Some are yours.** A squad that died there in an earlier run is found by name:
  "Tomas, spearman. Reckless."
- **They leave something.** Recover one item from your fallen squad, or a note
  that permanently reveals one of the boss's attacks.
- Each pass draws from two or three possible bosses so runs vary.

This gives failed runs a benefit made of knowledge and one item, not permanent
stat growth (§7b).

### 6b. Combat

**[Decided]** Pausable, real-time auto-combat with light commands. Characters act
for themselves; you tell them what to do or target when it matters. RimWorld's
control, FTL's pausing. Replaces v1's turn-based grid tactics.

**[Proposed] Flow.**
1. **Before:** place the squad on the grid.
2. **During:** everyone moves and attacks on their own. Pause at any time.
3. **You:** give a few commands and decide what light to spend.

**[Proposed] Commands**, all usable while paused:
- **Move here:** go there, hold it, and fight from it.
- **Target this:** focus one enemy until it is dead.
- **Use skill:** a class skill, paid in stamina (§8b).
- **Use light:** an ember action or sunblessed power, paid in embers, then stamina,
  then max HP (the §2 flare ladder).
- **Fall back:** one person or the whole squad.

Without an order, each person follows their role: frontliners hold the line,
skirmishers chase weak targets, ranged units keep their distance.

**Skills cost stamina; light costs embers.** **[Decided]** Ordinary people have
normal class skills, and anyone can use embers in simple ways:
- **Flare:** light an area, weakening shades and revealing what is hidden.
- **Kindle:** coat a weapon in light for a few seconds of extra damage.
- **Rekindle:** get a downed teammate back on their feet.

Sunblessed do far more with the same embers. **[Decided]** Each skill has an auto
switch: on, the character uses it when it makes sense; off, the player triggers it.
Embers are never spent without the player's order.

**The test.** An easy fight should need almost no commands; a shade fight should
need many. If the player is constantly correcting people, the AI is bad. If they
never step in, the fight is boring.

**[Proposed] Scope.**
- A player squad of 3-5 people, and fights of about 1-2 minutes.
- Simple cover and doorways, so "move here" matters.
- Not included: RimWorld's detailed injuries and long-range shootouts.
- People go **down** at 0 HP before they die, and can be carried out at the cost
  of slowing the rescuer.

**Protect the resource layer.** Carried over from v1 and now more important: in
combat that runs itself, deciding what to spend is the player's main job. Keep
powers expensive and the choice loud.

**Anti-boredom**, in priority order:
1. **Enemy variety is the #1 tool.** Distinct behaviors, not stat clones. With
   fewer inputs per fight, this matters even more than it did in v1.
2. **Resource cost as depth.** "Can I afford this?" makes the same fight play
   differently depending on the state of the run.
3. **Squad makeup:** classes, traits, and skills that change behavior.
4. **Gear as a trade-off** (§7), never a +1 treadmill.

### 6c. Camping

**[Decided]** Camping is part of the game: characters need to rest.

**[Proposed]** Two choices each night:

| Fire | Embers | Rest | Risk |
|---|---|---|---|
| None | 0 | Poor | Hard to find, but you are in true dark |
| Small | 1 | Decent | Some |
| Large | 3 | Full | Keeps mist-beasts off; shades see it for miles |

Each person then gets one job: **sleep** (recover the most), **keep watch**
(prevents an ambush), **tend** someone's wounds, or **train** (pick a skill). With
3-5 people not everything gets covered. Camp is also the place for small moments
between characters.

### 6d. Animals (parked)

Liked, but not settled. Don't build on these yet.

- **No insects anywhere in the game.** **[Decided]** Birds, mammals, crustaceans,
  and reptiles are fine; fish are a maybe.
- **Horses:** nearly gone. The grass is dying, so horses starve; the few left
  belong to the Crown and most rode out with the King. This would explain why
  messengers go on foot and why no one can catch him. A dead horse on the road
  means someone important came this way.
  - Knock-on if adopted: "riders" becomes "runners" or "messengers", and Cavalry
    becomes a very late, prestigious unlock.
- **Drakes, the pack animal:** cold-blooded land reptiles. Worse than horses (slow,
  sluggish in the cold, near-torpid at night) but survived because they barely
  need to eat. Unique to this world, and not a copy of Stormlight's chull.
  - **The basker:** a cart-sized lizard with a back sail it turns toward the pale
    sun. Hauls heavy gear (4 hops a day, never 5); an ember gives it a short burst;
    keeping it awake at night costs an extra ember per hop; it needs the campfire;
    with an ember tied to it, it can be sent off as a decoy for the shades.
  - Family: small two-legged **runners**; wild drakes that lie still as rocks
    until warmth wakes them; "dragon" kept for one huge sleeper in a mountain
    pass, a possible boss.
- **Other candidates** from the animal list: mist ray (manta gliding in thick
  mist), giant mole or badger, giant sloth.

## 7. Resources & The Core Meters

**Embers** are the central resource: the light you carry. They pay for dark roads,
nights, ember actions in combat, and sunblessed powers. v1's separate "Sunstone Charge" name is retired.

Refilling is a tithe. At settlements, a crew member or a local offers years to
recharge your light. Every refuel carries a moral cost, not just a transaction.

**Stamina and tiredness.** **[Decided]** People get tired. **[Proposed]** There is
one stamina pool per person, used everywhere: travel drains it, rest restores it,
class skills spend it, and light draws on it when embers run out. A tired squad
fights slower and can use fewer skills. No separate fatigue meter.

**Weight and speed.** **[Decided]** Gear has weight, and equipment affects speed.
**[Proposed]** Keep it coarse: the squad has a load level, not a kilo count.

| Load | Hops per day |
|---|---|
| Light | 5 |
| Medium | 4 |
| Heavy | 3 |

Armor, supplies, and spare embers add load. Heavy gear also slows that person's
movement and attacks in combat.

**Other resources.**
- **Gold** buys things; life buys light. Keep them separate.
- **Supplies** **[Proposed]** matter only when you camp.
- **Morale** **[Proposed]** is not a journey meter. It exists only inside fights,
  as how steady people are against fear.

Watch the total: embers, stamina, load, daylight, and shade distance are already a
lot to track. Anything new should replace something.

Gameplay loop: Choose route → Travel → Encounter → Decision → Combat / Event →
Rest or push on → Continue.

**Towns & settlements.** Where you refuel embers (at a tithe cost), rest safely,
recruit, and resupply. Stopping is itself a tradeoff: the shades close in while
you linger. Make each town a small situation with personality, not an identical
shop:
- A town with a big sunstone offers cheap light, but the enemy watches it.
- A desperate town has little to give, but a rare recruit.
- A proud town won't tithe to strangers.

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
   **[Proposed]** The fallen at the passes (§6a) are the main way v2 does this.

**[Proposed] Campaign length.** v1 needs 10 deliveries to fill Alarm. At 40-60
minutes a run that is 7-10 hours of successful runs alone; try about 5.

Known risk: pure unlock-based meta can feel like "slightly different ships
repeating a short trip" (a real FTL criticism). The fix is NOT power creep — it's
making each squad/variant play genuinely differently, different enough that a new
one feels like a new game.

## 8. Characters

**[Decided]** Most of the squad are ordinary, random people with a class. Rarer
finds and fixed named characters stand out against them.

1. **Common folk:** spearman, swordsman, archer, and similar. Random name, random
   trait.
2. **Specialists:** unusual classes found along the way, such as a greatsword
   fighter. **[Proposed]** Own skill tree; name and trait are still random.
3. **Named characters:** special people who are always the same, with nothing
   randomized. **[Proposed]** Met through specific events, often on dangerous
   routes.

**[Proposed] First build:** four common classes, two specialists, about eight
traits, one named character.

### 8a. Traits

**[Decided]** Each person has a trait that affects how they act, with upsides and
downsides. **[Proposed]** The rule: every trait gives something, costs something,
and changes behavior you can see.

| Trait | Gives | Costs |
|---|---|---|
| **Reckless** | More damage | More likely to be hit; chases fleeing enemies |
| **Loyal** | Steadies nearby allies | Won't retreat while a teammate is down |
| **Cautious** | Harder to hit | Slow to engage; backs off when hurt |
| **Greedy** | Finds extra loot | Adds load |
| **Night-born** | No penalties in the dark | Tires faster by day |

Reckless and Loyal are Decided; the others are Proposed. When a trait blocks an
order, the button must say why: "Won't leave Tomas."

### 8b. Class Skills & Skill Trees

**[Decided]** Ordinary classes have their own skills, such as a shieldbearer's
taunt or a greatsword's area combo. **[Proposed]** Each class starts with one
signature skill, designed to set up or pay off someone else's:

| Class | Signature skill |
|---|---|
| Shieldbearer | **Taunt:** nearby enemies must attack them |
| Spearman | **Brace:** stops a charge and knocks the attacker back |
| Swordsman | **Riposte:** blocks the next hit and strikes back |
| Archer | **Pin:** holds one enemy in place |
| Greatsword (specialist) | **Reaping combo:** three wide swings, each hitting harder |

**[Decided]** Characters have basic skill trees. **[Proposed]** Details:
- One branch can upgrade the signature skill, the other can change behavior.
- Two branches of three skills per class; about 3-4 picks per person per run.
- Skills change how someone behaves, not just their numbers. Example, for a
  frontliner: *Guardian* (steps in front of hurt allies, taunts, can't be moved)
  or *Breaker* (charges the biggest enemy, knocks back, stronger when wounded).
- Skills are picked when resting, which gives stopping another reward.
- Skills die with the character. Later recruits arrive with a skill or two, so a
  late death is not a death spiral.

### 8c. Named Character Concepts (parked)

Kept as placeholders. **Not confirmed as characters we want**; don't build on them
yet.

- **Ser Halden, the Last Rider.** King's Guard who was with the King's column and
  turned back to carry the warning himself. Knows the route the King took. Strong
  in combat but haunted. His presence hints at what lies ahead.
- **The Ashen Woman.** A sunblessed so drained by past tithes that she is
  physically ancient. Devastating power, but every use visibly ages her toward
  death. The tragic gamble.
- **Col, the Tithe-Boy.** A kid who keeps surviving tithes that should have
  blessed or killed him, and is neither. Cheap to keep, unsettling, and a lore
  thread: why won't the stone take from him?

**Design rule for any named character:** they should bend the ember economy in a
distinct way, not just offer flat stat bonuses.

### 8d. Sunblessed

Sunblessed are rare, and a later layer. They are not available from run one. Gate
them behind an accomplishment, not a run counter, so the first one to join feels
like a threshold you crossed (the "Crystal Cruiser" tier, §7b).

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

**New in v2:**
- Horses and drakes (§6d): adopt, rework, or drop?
- The eastern nation's name, and why its sun went out (§1b, §1c).
- Does the eastern nation have its own powers, and what powers them?
- Who is the antagonist faction, and do they command the spirits (§4b)?
- Do roads go dark during a run as the shades advance?
- Can you spend an ember to scout a dark node?
- Is the first pass boss one of the named shades, or its own thing?
- Do we want the three parked named characters (§8c) at all?
- How many deliveries should fill Alarm? (Leaning: about 5.)

**Carried over:**
- What relights the Heartstone, and is relighting it the right thing to do?
- How is the King the linchpin, specifically (strongest sunblessed, or sole anchor
  of the Heartstone)?
- Which squads get marquee unique starts beyond King's Guard, and what is each
  one's one-line objective?
- One shared kingdom map with varied start/goal nodes, or bespoke maps per marquee
  squad? (Start shared/cheap.)

## 13. Production & Build Plan (read this first if you are implementing)

This section is for whoever builds the game. The sections above are the design;
this is how to start.

**Engine.** Godot (2D, free/open-source, no revenue cut, fast to iterate, scales
to a content-heavy game). Unity is the fallback if its asset/tutorial ecosystem is
later wanted. Do NOT roll a custom engine — this game is content-heavy and needs
engine scaffolding so effort goes into game content, not tooling.

**Build philosophy: slice first, then grow toward the full vision.** The intended
end state is the full vision described above (deep roster, auto-combat,
meta-narrative, multiple campaigns). But it must be built slice-first: build the
smallest playable thing that proves the core loop is fun, then expand in playable
stages. Never build breadth (regions, roster, art) on top of an unproven core. The
full vision is the destination; the slice is how we avoid building for months in
the wrong direction.

**THE V2 SLICE.** **[Proposed]** Two things are unproven, and each can be tested
on its own with placeholder art:
- **Combat:** one squad against a few enemy behaviors in pausable auto-combat,
  with the basic commands, class skills, and ember spending. Question: is stepping in fun?
- **Map:** one region of about 15 nodes with the three road types, day and night,
  and shades in pursuit. Question: is trading light for time fun?

Skill trees, weight, specialists, and bosses come after both are fun.
See [ROADMAP.md](ROADMAP.md).

**Architecture principles** (decide at build time, but hold to these):
- **Data-driven content, NOT hard-coded.** Enemies, abilities, events, towns, and
  characters must be defined as data (files/resources/tables), so authoring the
  eventual 15–20 enemies, deep roster, and many events means adding entries, not
  writing new code each time. This single choice decides whether content authoring
  is pleasant or agony.
- **A "run" is a data structure.** Represent a run's state (roster,
  embers, position on the node map, resources) as serializable data, so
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

**Scope warning.** This is honestly a multi-year project at full scope. That is
fine, but it makes slice-first non-negotiable. Every stage should be playable.
Scope, not idea quality, is what kills projects like this.

## 14. Canon Decisions (locked)

Most recent first. Where entries conflict, the newer one wins.

### 2026-12-21 — the world: spirits and two nations

- **Enemies** are mist spirits that take people over: the Turned, the Worn, and
  Shades. Plainly enemies, horror in tone (§4b).
- **Random turnings:** anyone can be taken, more often as the Heartstone fails.
- **Two nations:** Solenne's knights and an eastern samurai-like people whose sun
  went out generations ago (§1b). History matters (§1c).
- **Faith of the sun** with the Last Light rite (§2). **Naming** conventions (§1d).
- **Dropped:** memory loss; the villains being people left behind.

### 2026-12-21 — nights and animals

- **Nights:** travel after dark is a gamble; camping and rest are part of the game
  (§6, §6c).
- **No insects** anywhere in the game (§6d).

### 2026-12-19 — version 2 fork

- **World:** pale white sun behind cloud and mist, grey visible days, true dark
  nights. Replaces "the sun is gone" (§1).
- **Map:** FTL-style branching nodes with dark zones. Replaces free-roam (§6).
- **Pursuer:** shades, as elite enemies. Replaces hunters (§4b).
- **Combat:** pausable auto-combat with light commands. Replaces turn-based grid
  tactics (§6b).
- **New systems:** tiredness, weight, equipment-based speed (§7); basic skill
  trees and two-sided traits (§8).
- **Costs:** class skills use stamina, light uses embers; anyone can flare, kindle,
  or rekindle (§6b).
- **Cast:** mostly random ordinary people with classes, plus rare specialists and
  fixed named characters (§8). Named characters can return after death,
  unexplained (§5).
- **Passes:** some sections end at a boss-held pass marked by the corpses of those
  who failed (§6a).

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

> v2 note: shorter fights probably bring this down to about 40-60 minutes
> **[Proposed]**. The reasoning below was written for turn-based combat.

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
