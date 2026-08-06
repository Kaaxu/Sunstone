class_name UnitData
extends Resource
## Schema for a combat unit definition (player or enemy).
##
## Instances are built from data tables (see res://data/*.json) via [method
## from_dict], so authoring new units/enemies means adding data entries, not
## code. This is the data-driven content spine called for in the design's
## Section 13.

## Roles map to reach/position. Kept as strings for data simplicity.
const ROLE_BACKLINE := "backline"    # ranged
const ROLE_MID := "mid"              # skirmisher / long melee
const ROLE_FRONTLINE := "frontline"  # tank / fighter

@export var id: String = ""
@export var display_name: String = ""
@export var role: String = ROLE_FRONTLINE
@export var max_health: int = 10
@export var max_stamina: int = 0   # flare buffer (rung 2 of the flare ladder)
@export var attack: int = 4
@export var attack_range: int = 1  # in cells (Manhattan)
@export var move_range: int = 3    # cells per turn
@export var speed: int = 5         # higher acts first
@export var vision: int = 3        # fog-of-war sight radius (Chebyshev); players
## Id of this unit's signature ability (see AbilityData), or "" for none.
@export var ability_id: String = ""
## Sunstone Charge this unit drains from the player group on a hit (enemies).
@export var charge_drain: int = 0
## Empty for player-controlled units; an AI behavior id for enemies
## (e.g. "chase", "stalker", "brute"). See CombatManager._choose_target.
@export var behavior: String = ""


static func from_dict(unit_id: String, d: Dictionary) -> UnitData:
	var u := UnitData.new()
	u.id = unit_id
	u.display_name = d.get("display_name", unit_id)
	u.role = d.get("role", ROLE_FRONTLINE)
	u.max_health = int(d.get("max_health", 10))
	u.max_stamina = int(d.get("max_stamina", 0))
	u.attack = int(d.get("attack", 4))
	u.attack_range = int(d.get("attack_range", 1))
	u.move_range = int(d.get("move_range", 3))
	u.speed = int(d.get("speed", 5))
	u.vision = int(d.get("vision", 3))
	u.ability_id = d.get("ability", "")
	u.charge_drain = int(d.get("charge_drain", 0))
	u.behavior = d.get("behavior", "")
	return u
