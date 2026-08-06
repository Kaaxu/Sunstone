class_name CombatManager
extends Node2D
## Orchestrates one battle: builds the board, runs the speed-ordered turn loop,
## handles player input and enemy AI, and resolves win/lose.
##
## Vertical-slice stages (Section 13):
##   Stage 1 - grid tactics: move + attack, turn order, enemy behaviors.
##   Stage 2 - the sacrifice economy: Embers as a shared meter that abilities
##             spend, plus the three-rung flare ladder (Embers -> Stamina ->
##             max HP/aging).
##   Stage 3 - launched from the free-roam map when the hunters catch you; reads
##             the roster + Embers in, writes survivors + Embers out, shoves the
##             hunters back on a win.

enum State { PLAYER_TURN, ENEMY_TURN, GAME_OVER }

const GRID_W := 12
const GRID_H := 8

const START_EMBERS := 8
const MAX_EMBERS := 12
const EMBERS_ZERO_CHIP := 2  # damage per player unit per round when Embers is 0

const _DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const _PLAYER_CELLS := [Vector2i(1, 3), Vector2i(0, 4), Vector2i(1, 2),
		Vector2i(0, 5), Vector2i(0, 2), Vector2i(1, 5)]
const _ENEMY_CELLS := [Vector2i(10, 2), Vector2i(11, 4), Vector2i(10, 5),
		Vector2i(11, 2), Vector2i(10, 3)]

var grid: Grid
var units: Array[CombatUnit] = []
var turn_queue: Array[CombatUnit] = []
var turn_index: int = 0
var round_number: int = 1
var active: CombatUnit = null
var reachable_cells: Dictionary = {}  # cells the active unit can move to (blue)
var attack_cells: Dictionary = {}     # cells it could attack from move range (red)
var visible_cells: Dictionary = {}    # cells any living player unit can see (fog)
var state: State = State.PLAYER_TURN

var embers: int = START_EMBERS  # the group's shared light, spent by abilities
var ability_armed: bool = false
var _run_mode: bool = false

var _info_label: Label
var _ember_box: HBoxContainer
var _ember_pips: Array[ColorRect] = []
var _dmg_labels: Array[Label] = []  # live damage forecast over targetable enemies


func _ready() -> void:
	grid = Grid.new(GRID_W, GRID_H)
	if _is_run_combat():
		_run_mode = true
		_init_from_run()
	else:
		embers = START_EMBERS
		_spawn_demo()
	_setup_camera()
	_setup_ui()
	_rebuild_queue()
	_start_turn()


# --- Setup -------------------------------------------------------------------

## True when the map launched us into a fight (Run.state has pending enemies).
func _is_run_combat() -> bool:
	return Run.state != null and not Run.state.over \
			and not Run.state.pending_enemies.is_empty()


func _init_from_run() -> void:
	var s := Run.state
	embers = s.embers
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
	var j := 0
	for eid: String in s.pending_enemies:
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

	var cap := Label.new()
	cap.text = "Embers"
	cap.position = Vector2(560, 2)
	cap.add_theme_font_size_override("font_size", 12)
	cap.add_theme_color_override("font_color", Color(0.8, 0.75, 0.6))
	layer.add_child(cap)
	_ember_box = HBoxContainer.new()
	_ember_box.position = Vector2(560, 20)
	_ember_box.add_theme_constant_override("separation", 3)
	layer.add_child(_ember_box)
	for i in MAX_EMBERS:
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(14, 18)
		_ember_box.add_child(pip)
		_ember_pips.append(pip)
	_update_embers_ui()


## Recolor the ember pips: amber = available, orange = will be spent by the armed
## ability, dark = empty. Makes charge cost visible before you commit.
func _update_embers_ui() -> void:
	if _ember_pips.is_empty():
		return
	var armed_cost := 0
	if ability_armed and active != null and active.data.ability_id != "":
		var ab := Database.get_ability(active.data.ability_id)
		if ab != null:
			armed_cost = min(embers, ab.charge_cost)
	for i in _ember_pips.size():
		var pip: ColorRect = _ember_pips[i]
		if i >= embers:
			pip.color = Color(0.18, 0.17, 0.22)
		elif armed_cost > 0 and i >= embers - armed_cost:
			pip.color = Color(0.95, 0.45, 0.20)
		else:
			pip.color = Color(1.0, 0.69, 0.23)


## Live forecast: the damage the active unit's current action (basic attack, or
## the armed ability) would deal, shown over each enemy it can reach. Recreated
## whenever targeting changes so it never renders behind a unit.
func _update_dmg_preview() -> void:
	for l in _dmg_labels:
		l.queue_free()
	_dmg_labels.clear()
	if active == null or active.team != 0 or active.has_acted:
		return
	if ability_armed and active.data.ability_id != "":
		var ab := Database.get_ability(active.data.ability_id)
		if ab == null:
			return
		for u: CombatUnit in units:
			if u.team == 1 and visible_cells.has(u.cell) \
					and Grid.distance(active.cell, u.cell) <= ab.range:
				_make_dmg_label(u.cell, ab.power, Color(1.0, 0.86, 0.45))
	else:
		for u: CombatUnit in units:
			if u.team == 1 and visible_cells.has(u.cell) and _in_attack_range(active, u):
				_make_dmg_label(u.cell, active.data.attack, Color(1.0, 0.78, 0.78))


func _make_dmg_label(cell: Vector2i, amount: int, color: Color) -> void:
	var lbl := Label.new()
	lbl.text = str(amount)
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	lbl.z_index = 150
	lbl.position = grid.cell_to_world(cell) + Vector2(-8.0, -8.0)
	add_child(lbl)
	_dmg_labels.append(lbl)


## A floating "-N" that rises and fades where damage lands.
func _spawn_damage(cell: Vector2i, amount: int, color: Color = Color(1, 1, 1)) -> void:
	var lbl := Label.new()
	lbl.text = "-%d" % amount
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", color)
	lbl.z_index = 200
	lbl.position = grid.cell_to_world(cell) + Vector2(-8, -22)
	add_child(lbl)
	var tw := create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 26.0, 0.7)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.7)
	tw.tween_callback(lbl.queue_free)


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
	_update_visibility()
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


## Embers fade slowly, so there is no passive per-round drain in a fight; but if
## you arrived with your light already spent, the mist gnaws at the squad.
func _apply_mist() -> void:
	if embers > 0:
		return
	for u in units.duplicate():
		if u.team == 0:
			u.take_damage(EMBERS_ZERO_CHIP)
			_spawn_damage(u.cell, EMBERS_ZERO_CHIP, Color(0.7, 0.8, 1.0))
			if not u.is_alive():
				_kill(u)


## Fog of war: the visible set is the union of every living player unit's sight
## radius (Chebyshev). Enemies outside it are hidden.
func _update_visibility() -> void:
	visible_cells = {}
	for u: CombatUnit in units:
		if u.team == 0 and u.is_alive():
			var v: int = u.data.vision
			for dx in range(-v, v + 1):
				for dy in range(-v, v + 1):
					var c := Vector2i(u.cell.x + dx, u.cell.y + dy)
					if grid.in_bounds(c):
						visible_cells[c] = true
	for u: CombatUnit in units:
		if u.team == 1:
			u.visible = visible_cells.has(u.cell)


func _is_seen(u: CombatUnit) -> bool:
	return u.team == 0 or visible_cells.has(u.cell)


func _recompute_reachable() -> void:
	reachable_cells = {}
	attack_cells = {}
	if active == null or active.team != 0:
		return
	if not active.has_moved:
		reachable_cells = grid.reachable(active.cell, active.data.move_range)
	# Fire-Emblem-style threat range: every cell attackable from where the unit
	# stands now or could move to.
	var rng: int = active.data.attack_range
	var origins: Array[Vector2i] = [active.cell]
	origins.append_array(reachable_cells.keys())
	for o: Vector2i in origins:
		for dx in range(-rng, rng + 1):
			for dy in range(-rng, rng + 1):
				if abs(dx) + abs(dy) > rng:
					continue
				var t := Vector2i(o.x + dx, o.y + dy)
				if grid.in_bounds(t) and t != active.cell and not reachable_cells.has(t):
					attack_cells[t] = true


# --- Player input ------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if state == State.GAME_OVER:
		if not _run_mode and event is InputEventKey and event.pressed \
				and event.keycode == KEY_R:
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
				and visible_cells.has(target.cell) \
				and Grid.distance(active.cell, target.cell) <= ab.range:
			_use_ability(active, target, ab)
			ability_armed = false
	elif target != null and target.team == 1 and visible_cells.has(target.cell):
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
	_update_visibility()
	queue_redraw()


func _attack(attacker: CombatUnit, target: CombatUnit) -> void:
	target.take_damage(attacker.data.attack)
	_spawn_damage(target.cell, attacker.data.attack)
	if attacker.team == 1 and target.team == 0 and attacker.data.charge_drain > 0:
		embers = max(0, embers - attacker.data.charge_drain)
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
		_spawn_damage(v.cell, ab.power, Color(1.0, 0.85, 0.4))
	caster.has_acted = true
	for v in victims:
		if not v.is_alive():
			_kill(v)
	if not caster.is_alive():  # flared so hard the caster aged to dust
		_kill(caster)


## Pays [param cost] down the flare ladder and returns the breakdown:
## rung 1 Embers (group light), rung 2 Stamina (recoverable), rung 3 max HP
## (permanent aging). Set [param commit] false to preview without mutating.
func _pay_cost(u: CombatUnit, cost: int, commit: bool = true) -> Dictionary:
	var from_embers: int = min(embers, cost)
	var rem: int = cost - from_embers
	var from_stamina: int = min(u.stamina, rem)
	rem -= from_stamina
	var aging: int = rem  # whatever's left burns max HP
	if commit:
		embers -= from_embers
		u.stamina -= from_stamina
		if aging > 0:
			u.max_health -= aging
			u.health = min(u.health, u.max_health)
		u.queue_redraw()
	return {"embers": from_embers, "stamina": from_stamina, "aging": aging}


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
	_update_visibility()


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
## aging) and remaining Embers on a win, then shove the hunters back and mark the
## run "hunted". On a loss the run ends (permadeath: dead units aren't written).
func _write_run_result(victory: bool) -> void:
	var s := Run.state
	if victory:
		s.embers = embers
		var survivors: Array = []
		for u: CombatUnit in units:
			if u.team == 0:
				survivors.append({"id": u.data.id, "max_health": u.max_health})
		s.roster = survivors
		s.pending_enemies = []
		s.hunted = true
		var dir := (s.hunter_pos - s.party_pos)
		dir = dir.normalized() if dir.length() > 0.01 else Vector2.LEFT
		s.hunter_pos = s.party_pos + dir * map_pushback()
	else:
		s.over = true
		s.won = false
		s.message = "The squad falls in the mist. The warning dies with them."


func map_pushback() -> float:
	return 420.0  # keep in sync with MapController.HUNTER_PUSHBACK


func _return_to_map() -> void:
	await get_tree().create_timer(1.2).timeout
	get_tree().change_scene_to_file("res://scenes/map/map.tscn")


func _update_label() -> void:
	_update_embers_ui()
	_update_dmg_preview()
	if _info_label == null or active == null:
		return
	var text := "Embers %d/%d      Round %d\n" % [embers, MAX_EMBERS, round_number]
	if active.team != 0:
		var who: String = active.data.display_name if visible_cells.has(active.cell) \
				else "something in the mist"
		_info_label.text = text + "Enemy turn: %s" % who
		return
	text += "Your turn: %s   HP %d/%d   Stamina %d/%d\n" % [
		active.data.display_name, active.health, active.max_health,
		active.stamina, active.max_stamina]
	if active.data.ability_id != "":
		var ab := Database.get_ability(active.data.ability_id)
		if ab != null and ability_armed:
			var bd := _pay_cost(active, ab.charge_cost, false)
			var cost_str := "%d embers" % bd["embers"]
			if bd["stamina"] > 0:
				cost_str += " +%d stamina" % bd["stamina"]
			if bd["aging"] > 0:
				cost_str += " +%d AGING" % bd["aging"]
			text += "ARMED: %s (range %d) - costs %s   [Q/Esc] cancel\n" % [
				ab.display_name, ab.range, cost_str]
		elif ab != null:
			text += "[Q] %s (cost %d embers)\n" % [ab.display_name, ab.charge_cost]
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
			if not visible_cells.has(Vector2i(x, y)):
				draw_rect(r, Color(0.05, 0.05, 0.09, 0.82), true)  # mist / fog

	# Threat range (red) under movement range (blue); they never overlap.
	for c: Vector2i in attack_cells.keys():
		draw_rect(Rect2(c.x * cs, c.y * cs, cs, cs), Color(0.80, 0.26, 0.26, 0.16), true)
	for c: Vector2i in reachable_cells.keys():
		draw_rect(Rect2(c.x * cs, c.y * cs, cs, cs), Color(0.30, 0.52, 0.82, 0.24), true)

	if active == null:
		return
	# Clear selection: bright double ring + a cursor chevron above the unit.
	# Skipped for an enemy hidden in the mist, so it never gives away its cell.
	if active.team == 0 or visible_cells.has(active.cell):
		var a := active.cell
		var ar := Rect2(a.x * cs, a.y * cs, cs, cs)
		draw_rect(ar, Color(1.0, 0.75, 0.28), false, 3.0)
		draw_rect(ar.grow(-4.0), Color(1.0, 0.9, 0.6, 0.5), false, 1.0)
		var tip := Vector2(a.x * cs + cs / 2.0, a.y * cs - 4.0)
		draw_colored_polygon(PackedVector2Array([
				tip + Vector2(-7, -10), tip + Vector2(7, -10), tip]),
				Color(1.0, 0.75, 0.28))

	if active.team != 0 or active.has_acted:
		return
	if ability_armed and active.data.ability_id != "":
		var ab := Database.get_ability(active.data.ability_id)
		if ab != null:
			for u: CombatUnit in units:
				if u.team == 1 and visible_cells.has(u.cell) \
						and Grid.distance(active.cell, u.cell) <= ab.range:
					draw_rect(Rect2(u.cell.x * cs, u.cell.y * cs, cs, cs),
							Color(1.0, 0.72, 0.20, 0.42), true)
	else:
		for u: CombatUnit in units:
			if u.team == 1 and visible_cells.has(u.cell) and _in_attack_range(active, u):
				draw_rect(Rect2(u.cell.x * cs, u.cell.y * cs, cs, cs),
						Color(0.90, 0.22, 0.22), false, 2.5)
