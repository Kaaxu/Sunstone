class_name CombatManager
extends Node2D
## Orchestrates one battle: builds the board, runs the speed-ordered turn loop,
## handles player input and enemy AI, and resolves win/lose.
##
## Vertical-slice stages (Section 13):
##   Stage 1 - grid tactics: move + attack, turn order, enemy behaviors.
##   Stage 2 - the sacrifice economy: Sunstone Charge as a shared meter that
##             abilities spend and the mist drains; the three-rung flare ladder
##             (Charge -> Stamina -> max HP/aging); a Charge-draining enemy.
## Stage 3 (run wrapper) will drive this scene from a shared RunState.

enum State { PLAYER_TURN, ENEMY_TURN, GAME_OVER }

const GRID_W := 8
const GRID_H := 6

const START_CHARGE := 8
const MAX_CHARGE := 12
const MIST_DRAIN := 1        # Charge lost to the mist each round
const CHARGE_ZERO_CHIP := 2  # damage per player unit per round when Charge is 0

const _DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var grid: Grid
var units: Array[CombatUnit] = []
var turn_queue: Array[CombatUnit] = []
var turn_index: int = 0
var round_number: int = 1
var active: CombatUnit = null
var reachable_cells: Dictionary = {}
var state: State = State.PLAYER_TURN

# Stage 2: the group's shared light. Abilities spend it; the mist drains it.
var charge: int = START_CHARGE
var ability_armed: bool = false

var _info_label: Label
var _run_mode: bool = false  # true when this fight is part of a Run (Stage 3)

const _PLAYER_CELLS := [Vector2i(0, 2), Vector2i(1, 3), Vector2i(1, 1),
		Vector2i(0, 4), Vector2i(0, 0)]
const _ENEMY_CELLS := [Vector2i(6, 1), Vector2i(7, 3), Vector2i(6, 4),
		Vector2i(7, 1), Vector2i(6, 2)]


func _ready() -> void:
	grid = Grid.new(GRID_W, GRID_H)
	if _is_run_combat():
		_run_mode = true
		_init_from_run()
	else:
		charge = START_CHARGE
		_spawn_demo()
	_setup_camera()
	_setup_ui()
	_rebuild_queue()
	_start_turn()


# --- Setup -------------------------------------------------------------------

## True when the map sent us here to fight (Run.state points at an unresolved
## combat node). Otherwise combat.tscn runs standalone with a demo squad.
func _is_run_combat() -> bool:
	if Run.state == null or Run.state.over:
		return false
	if Run.state.current_index >= Run.state.nodes.size():
		return false
	var node: Dictionary = Run.state.nodes[Run.state.current_index]
	return node.get("type", "") == "combat" \
			and Run.state.resolved_index < Run.state.current_index


func _init_from_run() -> void:
	var s := Run.state
	charge = s.charge
	var i := 0
	for member: Dictionary in s.roster:
		var data := Database.get_unit(member.get("id", ""))
		var cell: Vector2i = _PLAYER_CELLS[i % _PLAYER_CELLS.size()]
		var u := _add_unit(data, 0, cell)
		if u != null:  # carry aging (persisted max_health) across the run
			u.max_health = int(member.get("max_health", u.max_health))
			u.health = u.max_health
			u.queue_redraw()
		i += 1
	var node: Dictionary = s.nodes[s.current_index]
	var j := 0
	for eid: String in node.get("enemies", []):
		_add_unit(Database.get_enemy(eid), 1, _ENEMY_CELLS[j % _ENEMY_CELLS.size()])
		j += 1


func _spawn_demo() -> void:
	# Standalone squad + enemies for testing combat.tscn on its own.
	_add_unit(Database.get_unit("ranger"), 0, Vector2i(0, 2))
	_add_unit(Database.get_unit("skirmisher"), 0, Vector2i(1, 3))
	_add_unit(Database.get_unit("warden"), 0, Vector2i(1, 1))
	_add_unit(Database.get_enemy("mist_crawler"), 1, Vector2i(6, 1))
	_add_unit(Database.get_enemy("grasping_dark"), 1, Vector2i(7, 3))
	_add_unit(Database.get_enemy("shade_stalker"), 1, Vector2i(6, 4))


func _add_unit(unit_data: UnitData, team: int, cell: Vector2i) -> CombatUnit:
	if unit_data == null:
		return null
	var u := CombatUnit.new()
	u.setup(unit_data, team, cell)
	u.position = grid.cell_to_world(cell)
	add_child(u)
	grid.set_occupant(cell, u)
	units.append(u)
	return u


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
		_apply_mist()
		_rebuild_queue()
		if _check_end():
			return
	ability_armed = false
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
	ability_armed = false
	_advance()


## The mist gets in a little more each round; if the light has failed entirely,
## it starts eating the squad.
func _apply_mist() -> void:
	charge = max(0, charge - MIST_DRAIN)
	if charge == 0:
		for u in units.duplicate():
			if u.team == 0:
				u.take_damage(CHARGE_ZERO_CHIP)
				if not u.is_alive():
					_kill(u)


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
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_SPACE:
				_end_active_turn()
			KEY_Q:
				_toggle_arm()
			KEY_ESCAPE:
				if ability_armed:
					ability_armed = false
					_update_label()
					queue_redraw()
	elif event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_click(grid.world_to_cell(get_global_mouse_position()))


func _toggle_arm() -> void:
	if active != null and active.team == 0 and active.data.ability_id != "" \
			and not active.has_acted:
		ability_armed = not ability_armed
		_update_label()
		queue_redraw()


func _handle_click(cell: Vector2i) -> void:
	if not grid.in_bounds(cell) or active == null:
		return
	var target := grid.occupant(cell)
	if ability_armed:
		var ab := Database.get_ability(active.data.ability_id)
		if ab != null and target != null and target.team == 1 \
				and Grid.distance(active.cell, target.cell) <= ab.range:
			_use_ability(active, target, ab)
			ability_armed = false
	elif target != null and target.team == 1:
		if not active.has_acted and _in_attack_range(active, target):
			_attack(active, target)
	elif reachable_cells.has(cell) and not active.has_moved:
		_move_unit(active, cell)
		_recompute_reachable()
	if _check_end():
		return
	if active == null:  # active burned out to aging while flaring
		_advance()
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
	if attacker.team == 1 and target.team == 0 and attacker.data.charge_drain > 0:
		charge = max(0, charge - attacker.data.charge_drain)
	attacker.has_acted = true
	if not target.is_alive():
		_kill(target)


func _use_ability(caster: CombatUnit, target: CombatUnit, ab: AbilityData) -> void:
	_pay_cost(caster, ab.charge_cost)
	var victims: Array[CombatUnit] = [target]
	if ab.shape == "blast":
		for dir in _DIRS:
			var occ := grid.occupant(target.cell + dir)
			if occ != null and occ.team == 1:
				victims.append(occ)
	for v in victims:
		v.take_damage(ab.power)
	caster.has_acted = true
	for v in victims:
		if not v.is_alive():
			_kill(v)
	if not caster.is_alive():  # flared so hard the caster aged to dust
		_kill(caster)


## Pays [param cost] down the flare ladder and returns the breakdown:
## rung 1 Charge (group light), rung 2 Stamina (recoverable), rung 3 max HP
## (permanent aging). Set [param commit] false to preview without mutating.
func _pay_cost(u: CombatUnit, cost: int, commit: bool = true) -> Dictionary:
	var from_charge: int = min(charge, cost)
	var rem: int = cost - from_charge
	var from_stamina: int = min(u.stamina, rem)
	rem -= from_stamina
	var aging: int = rem  # whatever's left burns max HP
	if commit:
		charge -= from_charge
		u.stamina -= from_stamina
		if aging > 0:
			u.max_health -= aging
			u.health = min(u.health, u.max_health)
		u.queue_redraw()
	return {"charge": from_charge, "stamina": from_stamina, "aging": aging}


func _kill(u: CombatUnit) -> void:
	grid.clear_cell(u.cell)
	units.erase(u)
	var qi := turn_queue.find(u)
	if qi != -1:
		turn_queue.erase(u)
		if qi <= turn_index:
			turn_index -= 1
	if u == active:
		active = null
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
		_end_battle(true)
		return true
	if not players_left:
		_end_battle(false)
		return true
	return false


func _end_battle(victory: bool) -> void:
	state = State.GAME_OVER
	active = null
	reachable_cells = {}
	ability_armed = false
	var msg := "VICTORY - the dark is driven back." if victory \
			else "DEFEAT - the mist takes them."
	if _run_mode:
		if _info_label != null:
			_info_label.text = "%s\nreturning to the road..." % msg
		_write_run_result(victory)
		_return_to_map()
	elif _info_label != null:
		_info_label.text = "%s\n\n[R] try again" % msg
	queue_redraw()


## Persist the fight's outcome into the shared run state: surviving roster (with
## aging) and remaining Charge on a win; run over on a loss (permadeath handles
## itself — dead units simply aren't written back).
func _write_run_result(victory: bool) -> void:
	var s := Run.state
	if victory:
		s.charge = charge
		var survivors: Array = []
		for u: CombatUnit in units:
			if u.team == 0:
				survivors.append({"id": u.data.id, "max_health": u.max_health})
		s.roster = survivors
		s.resolved_index = s.current_index
	else:
		s.over = true
		s.won = false
		s.message = "The squad falls in the mist. The warning dies with them."


func _return_to_map() -> void:
	await get_tree().create_timer(1.2).timeout
	get_tree().change_scene_to_file("res://scenes/map/map.tscn")


func _update_label() -> void:
	if _info_label == null or active == null:
		return
	var text := "Charge %d/%d      Round %d\n" % [charge, MAX_CHARGE, round_number]
	if active.team != 0:
		_info_label.text = text + "Enemy turn: %s" % active.data.display_name
		return
	text += "Your turn: %s   HP %d/%d   Stamina %d/%d\n" % [
		active.data.display_name, active.health, active.max_health,
		active.stamina, active.max_stamina]
	if active.data.ability_id != "":
		var ab := Database.get_ability(active.data.ability_id)
		if ab != null and ability_armed:
			var bd := _pay_cost(active, ab.charge_cost, false)
			var cost_str := "%d charge" % bd["charge"]
			if bd["stamina"] > 0:
				cost_str += " +%d stamina" % bd["stamina"]
			if bd["aging"] > 0:
				cost_str += " +%d AGING" % bd["aging"]
			text += "ARMED: %s (range %d) - costs %s   [Q/Esc] cancel\n" % [
				ab.display_name, ab.range, cost_str]
		elif ab != null:
			text += "[Q] %s (cost %d charge)\n" % [ab.display_name, ab.charge_cost]
	text += "[click] move / attack in range      [space] end turn"
	_info_label.text = text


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

	if active == null:
		return
	var a := active.cell
	draw_rect(Rect2(a.x * cs, a.y * cs, cs, cs), Color(1.0, 0.69, 0.23), false, 3.0)
	if active.team != 0 or active.has_acted:
		return

	if ability_armed and active.data.ability_id != "":
		# Amber = valid ability targets.
		var ab := Database.get_ability(active.data.ability_id)
		if ab != null:
			for u: CombatUnit in units:
				if u.team == 1 and Grid.distance(active.cell, u.cell) <= ab.range:
					draw_rect(Rect2(u.cell.x * cs, u.cell.y * cs, cs, cs),
							Color(1.0, 0.72, 0.20, 0.38), true)
	else:
		# Red = basic-attack targets.
		for u: CombatUnit in units:
			if u.team == 1 and _in_attack_range(active, u):
				draw_rect(Rect2(u.cell.x * cs, u.cell.y * cs, cs, cs),
						Color(0.85, 0.25, 0.25, 0.35), true)
