class_name AbilityData
extends Resource
## Schema for a sunblessed ability. Data-driven (see res://data/abilities.json):
## new abilities are new data entries, not new code. Cost is paid through the
## flare ladder (see CombatManager._pay_cost): Charge -> Stamina -> max HP.

@export var id: String = ""
@export var display_name: String = ""
@export var charge_cost: int = 1
@export var power: int = 6      # damage dealt to each target hit
@export var range: int = 1      # in cells (Manhattan)
## "single" hits one target; "blast" hits the target plus its orthogonal
## neighbors.
@export var shape: String = "single"


static func from_dict(ability_id: String, d: Dictionary) -> AbilityData:
	var a := AbilityData.new()
	a.id = ability_id
	a.display_name = d.get("display_name", ability_id)
	a.charge_cost = int(d.get("charge_cost", 1))
	a.power = int(d.get("power", 6))
	a.range = int(d.get("range", 1))
	a.shape = d.get("shape", "single")
	return a
