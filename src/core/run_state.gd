class_name RunState
extends RefCounted
## The whole state of one messenger's attempt, as a single data structure
## (Section 13: "a run is a data structure"). Map, combat, and town systems all
## read/write this shared object via the Run autoload. Fields are plain data so
## it can be serialized for saves and meta-progression later.
##
## Stage 3 v2 model: a continuous free-roam map. The party and the hunters are
## points in world space; the mist is the dark between town light-circles.

## Roster members persist across fights: [{ id: String, max_health: int }].
## max_health carries aging between battles; a dead member is removed (permadeath).
var roster: Array = []
var squad_id: String = ""
var squad_name: String = ""

var embers: int = 10       # rare light; spent on powers and braving the mist
var max_embers: int = 12

# Free-roam positions (world space).
var party_pos: Vector2 = Vector2.ZERO
var hunter_pos: Vector2 = Vector2.ZERO
var world_size: Vector2 = Vector2(2400, 1400)
var capital: Dictionary = {}   # { pos: Vector2, label, light }
var towns: Array = []          # [{ id, label, pos: Vector2, light, deal, desc, recruited }]

var hunted: bool = false          # true after the hunters first catch you
var pending_enemies: Array = []   # enemy ids for the fight the map is launching

var over: bool = false
var won: bool = false
var message: String = ""
