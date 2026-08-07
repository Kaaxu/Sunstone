class_name SquadData
extends Resource
## A starting company — the roguelike's "ship" (Bible §7b/§9). Data-driven; each
## squad is a distinct opening roster, unlocked at an Alarm threshold as Meridia
## commits more to the warning.

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var unlock_alarm: int = 0   # available once Meta Alarm reaches this
@export var roster: Array = []      # unit ids (see data/units.json)


static func from_dict(squad_id: String, d: Dictionary) -> SquadData:
	var s := SquadData.new()
	s.id = squad_id
	s.display_name = d.get("display_name", squad_id)
	s.description = d.get("description", "")
	s.unlock_alarm = int(d.get("unlock_alarm", 0))
	s.roster = d.get("roster", [])
	return s
