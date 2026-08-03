class_name RunState
extends RefCounted
## The whole state of one messenger's attempt, as a single data structure
## (Section 13: "a run is a data structure"). Combat, map, and town systems all
## read and write this shared object via the Run autoload, rather than tangling
## into one loop. Fields are plain data so this can be serialized for saves and
## meta-progression later.

## Roster members persist across fights: [{ id: String, max_health: int }].
## max_health carries aging between battles; a dead member is simply removed
## (permadeath).
var roster: Array = []

var charge: int = 8
var max_charge: int = 12

## Linear list of node dictionaries: { id, type, label, (enemies) }.
## type is one of: "start", "combat", "town", "capital".
var nodes: Array = []
var current_index: int = 0    # where the player is
var resolved_index: int = 0   # highest node whose encounter is done
var pursuer_index: int = -2   # the hunters' position on the same line

var over: bool = false
var won: bool = false
var message: String = ""


func current_node() -> Dictionary:
	if current_index >= 0 and current_index < nodes.size():
		return nodes[current_index]
	return {}
