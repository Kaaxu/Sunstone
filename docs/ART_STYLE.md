# Sunstone — Art Style Guide

Locked direction (2026-08-03). The goal is a look one person can produce at
volume for a deep roster and heavy enemy variety (Bible §13). See §14 canon.

## Direction

- **Pixel art**, **32×32** unit sprites, **3/4 top-down** perspective (Into the
  Breach / Fire Emblem map view — reads cleanly on a movement grid).
- **Medieval fantasy.** Solenne is a medieval realm: knights, men-at-arms,
  spearmen, archers, mounted couriers, the King's Guard. Mail, plate, gambeson,
  and **tabards**; **heraldry** (Solenne's sun emblem on shields/banners); swords,
  spears, bows, shields. The non-human enemies are **mist-beasts** — creatures
  the Shroud spawns. No modern/vague-cloak looks.
- **Silhouette-first.** With 15–20 enemy types plus roles, every unit must be
  recognizable by *shape* at 32px. Vary silhouette (posture, bulk, helm, weapon,
  shield) before color. If two units are hard to tell apart as black shapes,
  redesign one.
- **Bleak world, defiant heart.** Cold, desaturated world; warm golden light is
  precious and rare. The core visual is *warm light against cold dark* — lean on
  that contrast everywhere.
- **Enemies (v2).** Mist spirits wearing people: the Turned look nearly human
  but wrong; the Worn are twisted and monstrous; shades are mostly shadow with
  scraps of armor. Two peoples on the player's side: Solenne's knights and an
  eastern, samurai-like nation (Bible §1b, §4b).
- **Two lights (v2).** Day is a pale white sun behind cloud: grey, misty, and
  visible, so the overworld has things to look at. Night is true dark, seen only
  by firelight and sunstones. The palette below was built for the dark; daytime
  greys still need to be chosen.
- **Tight, shared palette** (below) across all art for cohesion.
- Touchstones for the pixel look: Fire Emblem (GBA) and Shining Force map
  sprites — clean, readable medieval units — but on our dark palette.

## Palette

Cold world:

| Hex | Name |
|---|---|
| `#14121c` | Mist black (backdrop) |
| `#241f2e` | Deep shadow |
| `#3d3c54` | Cloak / stone |
| `#5a6072` | Cold ash |
| `#9aa2b4` | Pale fog |

Warm light:

| Hex | Name |
|---|---|
| `#bf5700` | Deep ember |
| `#ffb03b` | Sunstone |
| `#ffe8b0` | Hot core |

Team accents (keep sparing — a spot of color per unit, not a coat):

| Hex | Name |
|---|---|
| `#4a78b8` | Courier blue (player) |
| `#e24b4a` | Mist-beast red (enemy) |

## Animation budget (producibility)

Keep it minimal, per unit: a 2-frame idle bob, a 1–2 frame attack/telegraph,
a hit flash (tint to `#ffe8b0` for a frame). That's enough life without
ballooning the roster's frame count. Add more only for marquee/legend units.

## Pipeline: AI-assisted → hand-cleanup

The hard part is *consistency*, so bind every generation to this spec:

1. **Generate** on the fixed palette and spec. Prompt skeleton:
   > 32×32 pixel art sprite, 3/4 top-down view, [medieval subject — e.g. "a
   > man-at-arms in mail and a blue tabard with sword and round shield"], dark
   > misty medieval fantasy, limited palette (#14121c #241f2e #3d3c54 #5a6072
   > #9aa2b4 #bf5700 #ffb03b #ffe8b0), strong readable silhouette, transparent
   > background, no text, no border.
2. **Clean up by hand**: snap colors to the palette, fix stray/anti-aliased
   pixels (pixel art must have crisp edges — no blur), sharpen the silhouette,
   sit the figure on a consistent baseline.
3. **Consistency check** against the roster: same light direction, same relative
   scale, same outline treatment, reads at 24px.

## Godot import spec

- Format: PNG, 32×32, transparent background.
- Import as texture with **filter off** (nearest-neighbor) and **mipmaps off** so
  it stays crisp when scaled up. (Set once in Godot's import defaults for the
  sprites folder.)
- Location: `assets/sprites/units/<id>.png` (matches the unit/enemy `id` in the
  data files, so the sprite pipeline can find it by convention).
- In combat, 32px sprites display centered on the 64px cell (scaled ~2×,
  nearest-neighbor). Overworld tokens can use the same or smaller.

Until real sprites exist, combat uses the placeholder colored rectangles; the
sprite pipeline will fall back to those when a unit has no sprite file.

## Starter shot list

The units currently in the game (ids match `data/units.json` / `data/enemies.json`;
save each as `assets/sprites/units/<id>.png`, 32×32). One-line medieval subject
each — feed into the prompt skeleton above:

| id | file | subject |
|---|---|---|
| `warden` | warden.png | heavy man-at-arms in plate + blue tabard, tall shield and sword — frontline tank |
| `skirmisher` | skirmisher.png | light footman in mail, no shield, falchion, quick stance — mid skirmisher |
| `ranger` | ranger.png | sunblessed archer in a hooded cloak with a longbow, faint amber glow at the hand/quiver — backline |
| `footman` | footman.png | plain levy in gambeson with spear and small round shield — cheap town recruit |
| `mist_crawler` | mist_crawler.png | low four-limbed mist-beast, hunched and skittering, faint red eyes |
| `shade_stalker` | shade_stalker.png | tall thin mist-wraith, fast and reaching, amber light-leeching wisps |
| `grasping_dark` | grasping_dark.png | big hulking mist-beast, many grasping arms, slow and heavy |

Player units read as Solenne's soldiery (mail/plate/tabards, sun heraldry on
shields); mist-beasts read as Shroud-spawn (dark silhouettes, red eyes, no armor).
