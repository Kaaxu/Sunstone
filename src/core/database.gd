extends Node
## Loads data-driven content tables into typed objects at startup.
##
## Registered as an autoload singleton named "Database" (see project.godot), so
## any system can ask for content by id: Database.get_unit("ranger"). Adding
## content = editing JSON, never touching this file.

var units: Dictionary = {}      # id -> UnitData
var enemies: Dictionary = {}    # id -> UnitData
var abilities: Dictionary = {}  # id -> AbilityData
var squads: Dictionary = {}     # id -> SquadData (insertion order preserved)


func _ready() -> void:
	units = _load_units("res://data/units.json")
	enemies = _load_units("res://data/enemies.json")
	abilities = _load_abilities("res://data/abilities.json")
	squads = _load_squads("res://data/squads.json")


func get_unit(id: String) -> UnitData:
	if not units.has(id):
		push_error("Database: unknown unit id '%s'" % id)
		return null
	return units[id]


func get_enemy(id: String) -> UnitData:
	if not enemies.has(id):
		push_error("Database: unknown enemy id '%s'" % id)
		return null
	return enemies[id]


func get_ability(id: String) -> AbilityData:
	if not abilities.has(id):
		push_error("Database: unknown ability id '%s'" % id)
		return null
	return abilities[id]


func get_squad(id: String) -> SquadData:
	if not squads.has(id):
		push_error("Database: unknown squad id '%s'" % id)
		return null
	return squads[id]


func _load_units(path: String) -> Dictionary:
	var out: Dictionary = {}
	if not FileAccess.file_exists(path):
		push_error("Database: missing data file '%s'" % path)
		return out
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Database: could not parse '%s' as a JSON object" % path)
		return out
	for id: String in parsed.keys():
		out[id] = UnitData.from_dict(id, parsed[id])
	return out


func _load_abilities(path: String) -> Dictionary:
	var out: Dictionary = {}
	if not FileAccess.file_exists(path):
		push_error("Database: missing data file '%s'" % path)
		return out
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Database: could not parse '%s' as a JSON object" % path)
		return out
	for id: String in parsed.keys():
		out[id] = AbilityData.from_dict(id, parsed[id])
	return out


func _load_squads(path: String) -> Dictionary:
	var out: Dictionary = {}
	if not FileAccess.file_exists(path):
		push_error("Database: missing data file '%s'" % path)
		return out
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Database: could not parse '%s' as a JSON object" % path)
		return out
	for id: String in parsed.keys():
		out[id] = SquadData.from_dict(id, parsed[id])
	return out
