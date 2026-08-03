class_name CombatUnit
extends Node2D
## A unit instance on the combat board: its runtime state plus placeholder
## rendering (a colored square — programmer art per Section 13). Its definition
## lives in [UnitData]; this is the live, mutable copy for one fight.
##
## max_health is copied here (not read from the shared UnitData resource) because
## flaring can permanently lower it for the rest of the run — "aging", rung 3 of
## the flare ladder. Mutating the shared resource would corrupt every future
## unit of the same type.

var data: UnitData
var team: int          # 0 = player, 1 = enemy
var cell: Vector2i
var health: int
var max_health: int
var stamina: int       # flare buffer, rung 2 of the flare ladder
var max_stamina: int
var has_moved: bool = false
var has_acted: bool = false

const _PLAYER_COLOR := Color(0.27, 0.47, 0.72)
const _ENEMY_COLOR := Color(0.66, 0.24, 0.28)


func setup(unit_data: UnitData, unit_team: int, start_cell: Vector2i) -> void:
	data = unit_data
	team = unit_team
	cell = start_cell
	max_health = unit_data.max_health
	health = unit_data.max_health
	max_stamina = unit_data.max_stamina
	stamina = unit_data.max_stamina


func reset_turn() -> void:
	has_moved = false
	has_acted = false


func is_alive() -> bool:
	return health > 0 and max_health > 0


func take_damage(amount: int) -> void:
	health = max(0, health - amount)
	queue_redraw()


func _draw() -> void:
	var half := Grid.CELL_SIZE * 0.5 - 6.0
	var body := Rect2(-half, -half, half * 2.0, half * 2.0)
	var col := _PLAYER_COLOR if team == 0 else _ENEMY_COLOR
	draw_rect(body, col, true)
	draw_rect(body, col.darkened(0.4), false, 2.0)

	var font := ThemeDB.fallback_font
	# Role initial in the center.
	draw_string(font, Vector2(-7, 6), _role_letter(), HORIZONTAL_ALIGNMENT_LEFT,
			-1, 20, Color.WHITE)
	# Health above the unit.
	var hp := "%d/%d" % [health, max_health]
	draw_string(font, Vector2(-half, -half - 4), hp, HORIZONTAL_ALIGNMENT_LEFT,
			-1, 12, Color(0.9, 0.9, 0.9))
	# Stamina below (only for units that have any).
	if max_stamina > 0:
		draw_string(font, Vector2(-half, half + 14), "S %d/%d" % [stamina, max_stamina],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.55, 0.8, 0.65))


func _role_letter() -> String:
	match data.role:
		UnitData.ROLE_BACKLINE: return "B"
		UnitData.ROLE_MID: return "M"
		_: return "F"
