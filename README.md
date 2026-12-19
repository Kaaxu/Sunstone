# Sunstone

A 2D desktop game built with the [Godot Engine](https://godotengine.org/) (4.x),
targeting a Steam release.

> **Version 2 is in design.** The design has moved to a node map and pausable
> auto-combat (see [docs/GAME_BIBLE.md](docs/GAME_BIBLE.md)), but no v2 code
> exists yet: everything below describes the v1 game, which is still what runs.
> Version 1 is preserved on the `v1` branch.

## Requirements

- Godot Engine 4.x (standard / GDScript build — the non-.NET download)

## Getting started

1. Install Godot 4.x (see below).
2. Launch Godot, click **Import**, and select this folder's `project.godot`.
3. Press **F5** (or the ▶ Play button) to run. Press **Esc** to quit.

### Installing Godot on Windows

Godot ships as a single portable executable — no admin installer required.

```powershell
winget install GodotEngine.GodotEngine
```

Or download the ZIP directly from <https://godotengine.org/download/windows/>,
extract it anywhere, and run the `.exe`.

## Project layout

```
Sunstone/
├── project.godot           # Godot config (window, renderer, main scene, autoloads)
├── icon.svg                # App / window icon
├── data/                   # Data-driven content (units.json, enemies.json, ...)
├── docs/ROADMAP.md         # Build stages + open design questions
├── scenes/                 # .tscn scenes (scenes/combat/combat.tscn is the entry)
├── src/
│   ├── core/               # Shared: Database autoload, run state (later)
│   ├── data/               # Content schemas (UnitData)
│   └── combat/             # Grid tactics (Grid, CombatUnit, CombatManager)
└── assets/                 # Images, sounds, fonts (placeholder art for now)
```

New combat content is authored by editing `data/*.json`, not by writing code.

## How to play the current build (full slice, Stages 1–3)

Run the project (F5). It opens on the **free-roam map** — the road to the capital.
**Click anywhere to set a course**; your party glides there and the camera
follows. Towns and the capital are safe **pools of light**; everything else is
**mist**, and crossing it drains your rare **Embers**. Reach a town to resupply
(each offers a different deal), and reach the **Capital** to deliver the warning
and win.

The **hunters** (red) chase you across the map. If they catch you it starts a
**fight** — survive and you shove them back, but you're now *hunted* and their
fights get harder. Let your Embers run out in the mist, or lose a squad, and the
run ends. Embers, roster, and **aging carry across fights** — death is permanent.

### In a fight

You control a squad (left) against mist creatures (right). On your turn:

- **Click** a blue cell to move; **click** a red-highlighted enemy to basic-attack
  (free, must be in range).
- Press **Q** to arm your unit's **ability**, then click an amber-highlighted
  target. The label previews the exact cost first. **Q**/**Esc** cancels.
- Press **Space** to end the turn. Wipe out the enemies to win; **R** restarts.

**The sacrifice economy** (top of screen): **Embers** are your shared light and
pay for abilities. Only the sunblessed Ranger has one this build; the rest fight
for free. When Embers run short, firing an ability *flares* down the ladder:
**Stamina** (recoverable, per unit), then **max HP** (permanent *aging* —
over-flare and a unit burns out). Enter a fight with 0 Embers and the mist chips
your squad each round.

Squares are placeholder art: **F**rontline / **M**id / **B**ackline, blue = you,
red = enemy, top number = HP, green **S** = Stamina.

## Steam

Godot exports native Windows/macOS/Linux builds out of the box. Steamworks
integration (achievements, cloud saves, overlay, Workshop) is planned via the
[GodotSteam](https://godotsteam.com/) addon.

## Status

The **vertical slice is complete** (Stages 1–3): grid combat, the Sunstone
Charge / flare sacrifice economy, and the run wrapper (travel map, route choice,
pursuer, town tithe, persistent roster + aging + permadeath). See
[docs/ROADMAP.md](docs/ROADMAP.md) for the build plan and the open design
questions still to be answered.
