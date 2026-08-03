extends Node
## Autoload singleton "Run" that owns the current RunState and starts new runs.
## Registered after Database in project.godot so Database is ready first.

const MAP_PATH := "res://data/map.json"

var state: RunState = null


func new_run() -> void:
	state = RunState.new()
	state.roster = [_member("warden"), _member("skirmisher"), _member("ranger")]
	state.charge = 8
	state.max_charge = 12
	state.nodes = _load_map()
	state.current_index = 0
	state.resolved_index = 0
	state.pursuer_index = -2
	state.over = false
	state.won = false
	state.message = ""


func _member(id: String) -> Dictionary:
	var d := Database.get_unit(id)
	var mh: int = d.max_health if d != null else 10
	return {"id": id, "max_health": mh}


func _load_map() -> Array:
	if not FileAccess.file_exists(MAP_PATH):
		push_error("Run: missing map file '%s'" % MAP_PATH)
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MAP_PATH))
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("nodes"):
		push_error("Run: '%s' is not a map object with a 'nodes' array" % MAP_PATH)
		return []
	return parsed["nodes"]
