class_name CombatManager
extends Node2D
## Orchestrates one battle: builds the board, runs the speed-ordered turn loop,
## handles player input and enemy AI, and resolves win/lose.
##
## Stage 1 of the vertical slice (Section 13): move + attack on a grid with
## distinct enemy behaviors. Charge/flare economy and the run wrapper come in
## later stages; this file is intentionally the seam they plug into.

enum State { PLAYER_TURN, ENEMY_TURN, GAME_OVER }

const GRID_W := 8
const GRID_H := 6

var grid: Grid
var units: Array[CombatUnit] = []
var turn_queue: Array[CombatUnit] = []
var turn_index: int = 0
var round_number: int = 1
var active: CombatUnit = null
var reachable_cells: Dictionary = {}
var state: State = State.PLAYER_TURN

var _info_label: Label


func _ready() -> void:
	grid = Grid.new(GRID_W, GRID_H)
	_spawn_units()
	_setup_camera()
	_setup_ui()
	_rebuild_queue()
	_start_turn()


# --- Setup -------------------------------------------------------------------

func _spawn_units() -> void:
	# Player squad on the left, one of each role.
	_add_unit(Database.get_unit("ranger"), 0, Vector2i(0, 2))
	_add_unit(Database.get_unit("skirmisher"), 0, Vector2i(1, 3))
	_add_unit(Database.get_unit("warden"), 0, Vector2i(1, 1))
	# Enemy trio on the right, three distinct behaviors.
	_add_unit(Database.get_enemy("mist_crawler"), 1, Vector2i(6, 1))
	_add_unit(Database.get_enemy("grasping_dark"), 1, Vector2i(7, 3))
	_add_unit(Database.get_enemy("shade_stalker"), 1, Vector2i(6, 4))


func _add_unit(unit_data: UnitData, team: int, cell: Vector2i) -> void:
	if unit_data == null:
		return
	var u := CombatUnit.new()
	u.setup(unit_data, team, cell)
	u.position = grid.cell_to_world(cell)
	add_child(u)
	grid.set_occupant(cell, u)
	units.append(u)


func _setup_camera() -> void:
	var cam := Camera2D.new()
	cam.position = Vector2(GRID_W * Grid.CELL_SIZE / 2.0, GRID_H * Grid.CELL_SIZE / 2.0)
	add_child(cam)
	cam.make_current()


func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_info_label = Label.new()
	_info_label.position = Vector2(16, 12)
	_info_label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	layer.add_child(_info_label)


# --- Turn loop ---------------------------------------------------------------

func _rebuild_queue() -> void:
	turn_queue = units.duplicate()
	turn_queue.sort_custom(func(a: CombatUnit, b: CombatUnit) -> bool:
		return a.data.speed > b.data.speed)
	turn_index = 0


func _start_turn() -> void:
	if _check_end():
		return
	if turn_index >= turn_queue.size():
		round_number += 1
		_rebuild_queue()
		if _check_end():
			return
	active = turn_queue[turn_index]
	active.reset_turn()
	_recompute_reachable()
	_update_label()
	queue_redraw()

	if active.team == 1:
		state = State.ENEMY_TURN
		await get_tree().create_timer(0.35).timeout
		if state == State.GAME_OVER:
			return
		_run_ai(active)
		await get_tree().create_timer(0.15).timeout
		_advance()
	else:
		state = State.PLAYER_TURN


func _advance() -> void:
	turn_index += 1
	_start_turn()


func _end_active_turn() -> void:
	if active != null:
		active.has_moved = true
		active.has_acted = true
	reachable_cells = {}
	_advance()


func _recompute_reachable() -> void:
	if active != null and active.team == 0 and not active.has_moved:
		reachable_cells = grid.reachable(active.cell, active.data.move_range)
	else:
		reachable_cells = {}


# --- Player input ------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if state == State.GAME_OVER:
		if event is InputEventKey and event.pressed and event.keycode == KEY_R:
			get_tree().reload_current_scene()
		return
	if state != State.PLAYER_TURN:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		_end_active_turn()
	elif event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_click(grid.world_to_cell(get_global_mouse_position()))


func _handle_click(cell: Vector2i) -> void:
	if not grid.in_bounds(cell) or active == null:
		return
	var target := grid.occupant(cell)
	if target != null and target.team == 1:
		if not active.has_acted and _in_attack_range(active, target):
			_attack(active, target)
	elif reachable_cells.has(cell) and not active.has_moved:
		_move_unit(active, cell)
		_recompute_reachable()
	if _check_end():
		return
	_update_label()
	queue_redraw()


# --- Actions -----------------------------------------------------------------

func _move_unit(u: CombatUnit, cell: Vector2i) -> void:
	grid.clear_cell(u.cell)
	u.cell = cell
	grid.set_occupant(cell, u)
	u.position = grid.cell_to_world(cell)
	u.has_moved = true


func _attack(attacker: CombatUnit, target: CombatUnit) -> void:
	target.take_damage(attacker.data.attack)
	attacker.has_acted = true
	if not target.is_alive():
		_kill(target)


func _kill(u: CombatUnit) -> void:
	grid.clear_cell(u.cell)
	units.erase(u)
	var qi := turn_queue.find(u)
	if qi != -1:
		turn_queue.erase(u)
		if qi <= turn_index:
			turn_index -= 1
	u.queue_free()


func _in_attack_range(a: CombatUnit, b: CombatUnit) -> bool:
	return Grid.distance(a.cell, b.cell) <= a.data.attack_range


# --- Enemy AI ----------------------------------------------------------------

func _run_ai(u: CombatUnit) -> void:
	var target := _choose_target(u)
	if target == null:
		return
	if not _in_attack_range(u, target):
		_move_toward(u, target)
	if _in_attack_range(u, target):
		_attack(u, target)


## Behavior branches: "stalker" hunts the backline; others take the nearest.
func _choose_target(u: CombatUnit) -> CombatUnit:
	var players := units.filter(func(x: CombatUnit) -> bool: return x.team == 0)
	if players.is_empty():
		return null
	if u.data.behavior == "stalker":
		var backs := players.filter(func(x: CombatUnit) -> bool:
			return x.data.role == UnitData.ROLE_BACKLINE)
		if not backs.is_empty():
			players = backs
	var best: CombatUnit = null
	var best_d := 1 << 30
	for p: CombatUnit in players:
		var d := Grid.distance(u.cell, p.cell)
		if d < best_d:
			best_d = d
			best = p
	return best


func _move_toward(u: CombatUnit, target: CombatUnit) -> void:
	var options := grid.reachable(u.cell, u.data.move_range)
	var best_cell := u.cell
	var best_d := Grid.distance(u.cell, target.cell)
	for c: Vector2i in options.keys():
		var d := Grid.distance(c, target.cell)
		if d < best_d:
			best_d = d
			best_cell = c
	if best_cell != u.cell:
		_move_unit(u, best_cell)


# --- End state ---------------------------------------------------------------

func _check_end() -> bool:
	var players_left := units.any(func(x: CombatUnit) -> bool: return x.team == 0)
	var enemies_left := units.any(func(x: CombatUnit) -> bool: return x.team == 1)
	if not enemies_left:
		_game_over("VICTORY - the dark is driven back.")
		return true
	if not players_left:
		_game_over("DEFEAT - the mist takes them.")
		return true
	return false


func _game_over(message: String) -> void:
	state = State.GAME_OVER
	active = null
	reachable_cells = {}
	if _info_label != null:
		_info_label.text = "%s\n\n[R] try again" % message
	queue_redraw()


func _update_label() -> void:
	if _info_label == null or active == null:
		return
	var who := "Your turn" if active.team == 0 else "Enemy turn"
	_info_label.text = "Round %d - %s: %s (HP %d/%d)\n[click] move / attack in range   [space] end turn" % [
		round_number, who, active.data.display_name, active.health, active.data.max_health]


# --- Rendering (board + highlights; units draw themselves) -------------------

func _draw() -> void:
	var cs := Grid.CELL_SIZE
	for x in GRID_W:
		for y in GRID_H:
			var r := Rect2(x * cs, y * cs, cs, cs)
			draw_rect(r, Color(0.12, 0.11, 0.16), true)
			draw_rect(r, Color(0.22, 0.20, 0.27), false, 1.0)

	# Reachable movement cells for the active player unit.
	for c: Vector2i in reachable_cells.keys():
		draw_rect(Rect2(c.x * cs, c.y * cs, cs, cs), Color(0.30, 0.50, 0.80, 0.22), true)

	# Active unit highlight + its attackable enemies.
	if active != null:
		var a := active.cell
		draw_rect(Rect2(a.x * cs, a.y * cs, cs, cs), Color(1.0, 0.69, 0.23), false, 3.0)
		if active.team == 0 and not active.has_acted:
			for u: CombatUnit in units:
				if u.team == 1 and _in_attack_range(active, u):
					draw_rect(Rect2(u.cell.x * cs, u.cell.y * cs, cs, cs),
							Color(0.85, 0.25, 0.25, 0.35), true)
