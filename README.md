# Sunstone

A 2D desktop game built with the [Godot Engine](https://godotengine.org/) (4.x),
targeting a Steam release.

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

Run the project (F5). It opens on the **travel map** — the road to the capital.
Pick **Mist** (faster, burns Charge) or **Safe** (spares Charge, but the hunters
gain ground) to move node to node. Combat nodes drop you into a fight; the Border
Keep lets you **tithe** for Charge; reach the **Capital** to deliver the warning
and win. Let the hunters catch you, or lose your whole squad, and the run ends.
Charge, roster, and **aging carry across fights** — and death is permanent.

### In a fight

You control a squad (left) against mist creatures (right). On your turn:

- **Click** a blue cell to move; **click** a red-highlighted enemy to basic-attack
  (free, must be in range).
- Press **Q** to arm your unit's **ability**, then click an amber-highlighted
  target. The label previews the exact cost first. **Q**/**Esc** cancels.
- Press **Space** to end the turn. Wipe out the enemies to win; **R** restarts.

**The sacrifice economy** (top of screen): **Charge** is your shared light — it
drains to the mist each round and pays for abilities. When Charge runs short,
firing an ability *flares* down the ladder: **Stamina** (recoverable, per unit),
then **max HP** (permanent *aging* — over-flare and a unit burns out). Let Charge
hit 0 and the mist starts chipping your squad every round.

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
