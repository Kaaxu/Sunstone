class_name CombatUnit
extends Node2D
## A unit instance on the combat board: its runtime state plus rendering. If a
## 32x32 sprite exists at res://assets/sprites/units/<id>.png it is drawn;
## otherwise it falls back to the placeholder colored square (programmer art).
## See docs/ART_STYLE.md.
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

var _texture: Texture2D = null

const _PLAYER_COLOR := Color(0.27, 0.47, 0.72)
const _ENEMY_COLOR := Color(0.66, 0.24, 0.28)
const _SPRITE_DISPLAY := 64.0  # 32px art shown at 2x (integer scale = crisp)


func setup(unit_data: UnitData, unit_team: int, start_cell: Vector2i) -> void:
	data = unit_data
	team = unit_team
	cell = start_cell
	max_health = unit_data.max_health
	health = unit_data.max_health
	max_stamina = unit_data.max_stamina
	stamina = unit_data.max_stamina
	texture_filter = TEXTURE_FILTER_NEAREST  # keep pixel art crisp when scaled
	_load_sprite()


func _load_sprite() -> void:
	if data == null or data.id == "":
		return
	var path := "res://assets/sprites/units/%s.png" % data.id
	if ResourceLoader.exists(path):
		var t := load(path)
		if t is Texture2D:
			_texture = t


func reset_turn() -> void:
	has_moved = false
	has_acted = false


func is_alive() -> bool:
	return health > 0 and max_health > 0


func take_damage(amount: int) -> void:
	health = max(0, health - amount)
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var half := Grid.CELL_SIZE * 0.5 - 6.0

	if _texture != null:
		var d := _SPRITE_DISPLAY
		draw_texture_rect(_texture, Rect2(-d / 2.0, -d / 2.0, d, d), false)
	else:
		var body := Rect2(-half, -half, half * 2.0, half * 2.0)
		var col := _PLAYER_COLOR if team == 0 else _ENEMY_COLOR
		draw_rect(body, col, true)
		draw_rect(body, col.darkened(0.4), false, 2.0)
		draw_string(font, Vector2(-7, 6), _role_letter(), HORIZONTAL_ALIGNMENT_LEFT,
				-1, 20, Color.WHITE)

	# Health, top. Backed by a dark strip when drawn over a sprite.
	if _texture != null:
		draw_rect(Rect2(-half - 2.0, -half - 13.0, half * 2.0 + 4.0, 14.0), Color(0, 0, 0, 0.5))
	draw_string(font, Vector2(-half, -half - 3.0), "%d/%d" % [health, max_health],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.9, 0.9, 0.9))

	# Stamina, bottom (only for units that have any).
	if max_stamina > 0:
		if _texture != null:
			draw_rect(Rect2(-half - 2.0, half + 1.0, half * 2.0 + 4.0, 14.0), Color(0, 0, 0, 0.5))
		draw_string(font, Vector2(-half, half + 12.0), "S %d/%d" % [stamina, max_stamina],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.55, 0.8, 0.65))


func _role_letter() -> String:
	match data.role:
		UnitData.ROLE_BACKLINE: return "B"
		UnitData.ROLE_MID: return "M"
		_: return "F"
