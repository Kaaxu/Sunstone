extends Node
## Autoload singleton "Run" that owns the current RunState and starts new runs.
## Registered after Database in project.godot so Database is ready first.

const WORLD_PATH := "res://data/world.json"

var state: RunState = null


func new_run(squad_id: String = "messenger_company") -> void:
	state = RunState.new()
	state.squad_id = squad_id
	var squad := Database.get_squad(squad_id)
	if squad != null:
		state.squad_name = squad.display_name
		state.roster = []
		for uid: String in squad.roster:
			state.roster.append(_member(uid))
	else:
		state.roster = [_member("warden"), _member("skirmisher"), _member("ranger")]
	state.embers = 10
	state.max_embers = 12
	state.hunted = false
	state.pending_enemies = []
	state.over = false
	state.won = false
	state.message = ""
	_load_world(state)


func _member(id: String) -> Dictionary:
	var d := Database.get_unit(id)
	var mh: int = d.max_health if d != null else 10
	return {"id": id, "max_health": mh}


func _load_world(s: RunState) -> void:
	if not FileAccess.file_exists(WORLD_PATH):
		push_error("Run: missing world file '%s'" % WORLD_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(WORLD_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Run: '%s' is not a world object" % WORLD_PATH)
		return
	s.world_size = _v2(parsed.get("world_size", [2400, 1400]))
	s.party_pos = _v2(parsed.get("party_start", [200, 700]))
	s.hunter_pos = _v2(parsed.get("hunter_start", [60, 700]))
	var cap: Dictionary = parsed.get("capital", {})
	s.capital = {
		"pos": _v2(cap.get("pos", [2200, 700])),
		"label": cap.get("label", "The Capital"),
		"light": float(cap.get("light", 180)),
	}
	s.towns = []
	for t: Dictionary in parsed.get("towns", []):
		s.towns.append({
			"id": t.get("id", "town"),
			"label": t.get("label", "Town"),
			"pos": _v2(t.get("pos", [0, 0])),
			"light": float(t.get("light", 140)),
			"deal": t.get("deal", "proud"),
			"desc": t.get("desc", ""),
			"recruited": false,
		})


func _v2(arr: Variant) -> Vector2:
	if typeof(arr) == TYPE_ARRAY and arr.size() >= 2:
		return Vector2(float(arr[0]), float(arr[1]))
	return Vector2.ZERO
