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
├── project.godot           # Godot project config (window, renderer, main scene)
├── main.tscn               # Entry scene
├── main.gd                 # Entry script (placeholder game loop)
├── icon.svg                # App / window icon
└── assets/                 # Images, sounds, fonts
```

## Steam

Godot exports native Windows/macOS/Linux builds out of the box. Steamworks
integration (achievements, cloud saves, overlay, Workshop) is planned via the
[GodotSteam](https://godotsteam.com/) addon.

## Status

Early scaffold: opens a 960×540 window and renders a placeholder pulsing
sunstone. Gameplay to come.
