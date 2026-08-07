extends Node2D
## The free-roam travel map (Stage 3 v2): Highfleet-flavoured continuous movement
## on FTL-cheap terms. Click to move the party across a mist-covered map; towns
## and the capital are safe light-circles, and the dark between them drains your
## embers. The hunters close in real space and, on catching you, trigger a fight
## (not a game over). Reads/writes the shared Run.state; launches combat by
## switching scenes (see CombatManager), which returns here when done.

const PARTY_SPEED := 135.0     # world units / second
const HUNTER_SPEED := 94.0     # slower than you: outrun it on straight lines
const EMBER_DRAIN := 0.55      # embers lost per second while in the mist
const CATCH_DIST := 44.0
const TOWN_ENTER := 60.0
const CAPITAL_ENTER := 80.0
const EXPOSURE_LIMIT := 6.0    # seconds at 0 embers in mist before the mist wins
const HUNTER_PUSHBACK := 420.0 # how far a won fight shoves the hunters back
const ZOOM_MIN := 0.45         # zoomed out (see more of the map)
const ZOOM_MAX := 2.0          # zoomed in

var _cam: Camera2D
var _hud: Label
var _buttons: VBoxContainer

var _target: Vector2
var _has_target: bool = false
var _paused: bool = false        # true while a town panel is open (modal)
var _user_paused: bool = true    # overworld starts paused; press space to move out
var _time_scale: float = 1.0     # 1x / 2x / 3x overworld speed
var _current_town: String = ""   # town we're currently standing in (avoid re-open)
var _exposure: float = 0.0
var _drain_accum: float = 0.0


func _ready() -> void:
	if Run.state == null:
		Run.new_run()
	_setup_ui()
	_setup_camera()
	var s := Run.state
	_target = s.party_pos
	_update_hud()
	queue_redraw()
	if s.over:
		set_process(false)
		_show_result()


func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_hud = Label.new()
	_hud.position = Vector2(16, 12)
	_hud.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	layer.add_child(_hud)
	_buttons = VBoxContainer.new()
	_buttons.position = Vector2(16, 360)
	_buttons.add_theme_constant_override("separation", 8)
	layer.add_child(_buttons)


func _setup_camera() -> void:
	_cam = Camera2D.new()
	_cam.position = Run.state.party_pos
	add_child(_cam)
	_cam.make_current()


# --- Main loop ---------------------------------------------------------------

func _process(delta: float) -> void:
	var s := Run.state
	if s.over:
		return
	# Time is frozen while a town panel is open or the player has paused.
	if not (_paused or _user_paused):
		var dt := delta * _time_scale
		_move_party(dt)
		_move_hunter(dt)
		_drain_in_mist(dt)
		_check_arrivals()
	if _cam != null:
		_cam.position = s.party_pos
	_update_hud()
	queue_redraw()


func _move_party(delta: float) -> void:
	if not _has_target:
		return
	var s := Run.state
	s.party_pos = s.party_pos.move_toward(_target, PARTY_SPEED * delta)
	if s.party_pos.distance_to(_target) < 1.0:
		_has_target = false


func _move_hunter(delta: float) -> void:
	var s := Run.state
	s.hunter_pos = s.hunter_pos.move_toward(s.party_pos, HUNTER_SPEED * delta)
	if s.hunter_pos.distance_to(s.party_pos) <= CATCH_DIST:
		_trigger_catch()


func _drain_in_mist(delta: float) -> void:
	var s := Run.state
	if _in_light(s.party_pos):
		_exposure = 0.0
		return
	_drain_accum += EMBER_DRAIN * delta
	while _drain_accum >= 1.0 and s.embers > 0:
		s.embers -= 1
		_drain_accum -= 1.0
	if s.embers <= 0:
		_exposure += delta
		if _exposure >= EXPOSURE_LIMIT:
			_lose("The embers gutter out. The mist gets in, and the squad is lost.")


func _check_arrivals() -> void:
	var s := Run.state
	if s.party_pos.distance_to(s.capital.get("pos", Vector2.ZERO)) < CAPITAL_ENTER:
		_win()
		return
	var inside := ""
	for t: Dictionary in s.towns:
		if s.party_pos.distance_to(t.get("pos", Vector2.ZERO)) < TOWN_ENTER:
			inside = t.get("id", "")
			if _current_town != inside:
				_open_town(t)
			break
	_current_town = inside


# --- Combat hand-off ---------------------------------------------------------

func _trigger_catch() -> void:
	var s := Run.state
	s.pending_enemies = ["shade_stalker", "mist_crawler"]
	if s.hunted:
		s.pending_enemies.append("grasping_dark")  # harder once you're hunted
	get_tree().change_scene_to_file("res://scenes/combat/combat.tscn")


# --- Towns -------------------------------------------------------------------

func _open_town(town: Dictionary) -> void:
	_paused = true
	_has_target = false
	_clear_buttons()
	match town.get("deal", "proud"):
		"generous":
			_add_button("Recharge at the great sunstone  (+8 embers)",
					_town_embers.bind(8))
		"desperate":
			_add_button("Take what they can spare  (+2 embers)", _town_embers.bind(2))
			if not town.get("recruited", false):
				_add_button("A survivor joins you  (recruit)", _town_recruit.bind(town))
		_:  # proud
			_add_button("Buy a little light  (+3 embers)", _town_embers.bind(3))
	_add_button("Leave", _town_leave)
	_update_hud()
	queue_redraw()


func _town_embers(amount: int) -> void:
	var s := Run.state
	s.embers = min(s.max_embers, s.embers + amount)
	_town_leave()


func _town_recruit(town: Dictionary) -> void:
	var s := Run.state
	var d := Database.get_unit("footman")
	if d != null:
		s.roster.append({"id": "footman", "max_health": d.max_health})
	town["recruited"] = true
	_town_leave()


func _town_leave() -> void:
	_paused = false
	_clear_buttons()
	_update_hud()
	queue_redraw()


# --- End states --------------------------------------------------------------

func _win() -> void:
	var s := Run.state
	Meta.add_delivery()  # a warning reached Meridia — raise the Alarm
	s.over = true
	s.won = true
	s.message = "The warning reaches Meridia.\n%s\n\nAlarm %d/%d" % [
		Meta.alarm_flavor(), Meta.state.alarm, Meta.state.alarm_max]
	set_process(false)
	_show_result()


func _lose(msg: String) -> void:
	var s := Run.state
	s.over = true
	s.won = false
	s.message = msg
	set_process(false)
	_show_result()


func _show_result() -> void:
	_paused = true
	_clear_buttons()
	_add_button("Return to Meridia", func() -> void:
		get_tree().change_scene_to_file("res://scenes/menu/menu.tscn"))
	_update_hud()
	queue_redraw()


# --- Input -------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if Run.state.over:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				_user_paused = not _user_paused
				_update_hud()
			KEY_1:
				_time_scale = 1.0
			KEY_2:
				_time_scale = 2.0
			KEY_3:
				_time_scale = 3.0
			KEY_EQUAL, KEY_KP_ADD:
				_zoom_by(1.15)
			KEY_MINUS, KEY_KP_SUBTRACT:
				_zoom_by(1.0 / 1.15)
		return
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				_zoom_by(1.1)
			MOUSE_BUTTON_WHEEL_DOWN:
				_zoom_by(1.0 / 1.1)
			MOUSE_BUTTON_LEFT:
				# A course can be plotted while manually paused, but not while a
				# town panel is open.
				if not _paused:
					_target = get_global_mouse_position()
					_has_target = true


func _zoom_by(factor: float) -> void:
	if _cam == null:
		return
	var z: float = clampf(_cam.zoom.x * factor, ZOOM_MIN, ZOOM_MAX)
	_cam.zoom = Vector2(z, z)


# --- HUD & buttons -----------------------------------------------------------

func _update_hud() -> void:
	if _hud == null:
		return
	var s := Run.state
	var text := "SUNSTONE — the road to the capital\n"
	text += "Embers %d/%d      %s (%d)" % [s.embers, s.max_embers, s.squad_name, s.roster.size()]
	if s.hunted:
		text += "      [HUNTED]"
	text += "\n"
	if s.over:
		text += "\n%s" % s.message
		_hud.text = text
		return
	var dist := int(s.party_pos.distance_to(s.hunter_pos))
	if _paused and _current_town != "":
		text += "At %s. " % _town_label(_current_town)
	elif _in_light(s.party_pos):
		text += "In the light — safe. "
	else:
		text += "In the mist — embers draining. "
	var spd: String = "PAUSED" if _user_paused else "%dx" % int(_time_scale)
	text += "Hunters %dpx behind.   [ %s ]\n" % [dist, spd]
	text += "[click] set course   [space] pause   [1/2/3] speed   [wheel / +-] zoom"
	_hud.text = text


func _town_label(id: String) -> String:
	for t: Dictionary in Run.state.towns:
		if t.get("id", "") == id:
			return t.get("label", id)
	return id


func _add_button(text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.pressed.connect(cb)
	_buttons.add_child(b)


func _clear_buttons() -> void:
	for c in _buttons.get_children():
		c.queue_free()


# --- Helpers & drawing -------------------------------------------------------

func _in_light(pos: Vector2) -> bool:
	var s := Run.state
	if pos.distance_to(s.capital.get("pos", Vector2.ZERO)) < float(s.capital.get("light", 0.0)):
		return true
	for t: Dictionary in s.towns:
		if pos.distance_to(t.get("pos", Vector2.ZERO)) < float(t.get("light", 0.0)):
			return true
	return false


func _draw() -> void:
	var s := Run.state
	var font := ThemeDB.fallback_font

	# Mist covers everything; the light-circles carve out safe ground.
	draw_rect(Rect2(Vector2.ZERO, s.world_size), Color(0.06, 0.05, 0.09), true)
	for t: Dictionary in s.towns:
		draw_circle(t.get("pos"), float(t.get("light")), Color(0.20, 0.17, 0.13))
	draw_circle(s.capital.get("pos"), float(s.capital.get("light", 0.0)),
			Color(0.28, 0.22, 0.12))

	# Capital.
	var cap: Vector2 = s.capital.get("pos", Vector2.ZERO)
	draw_circle(cap, 20.0, Color(0.9, 0.7, 0.25))
	draw_string(font, cap + Vector2(-70, 40), s.capital.get("label", "Capital"),
			HORIZONTAL_ALIGNMENT_CENTER, 140, 16, Color(0.95, 0.85, 0.5))

	# Towns.
	for t: Dictionary in s.towns:
		var p: Vector2 = t.get("pos")
		draw_circle(p, 14.0, Color(0.6, 0.55, 0.3))
		draw_string(font, p + Vector2(-80, 32), t.get("label", "Town"),
				HORIZONTAL_ALIGNMENT_CENTER, 160, 14, Color(0.85, 0.82, 0.6))

	# Course line.
	if _has_target and not s.over:
		draw_line(s.party_pos, _target, Color(0.5, 0.6, 0.8, 0.5), 2.0)

	# Hunters.
	if not s.over:
		draw_circle(s.hunter_pos, 13.0, Color(0.75, 0.2, 0.22))
		draw_string(font, s.hunter_pos + Vector2(-30, -20), "hunters",
				HORIZONTAL_ALIGNMENT_CENTER, 60, 13, Color(0.85, 0.35, 0.35))

	# Party.
	draw_circle(s.party_pos, 15.0, Color(0.3, 0.55, 0.85))
	draw_arc(s.party_pos, 22.0, 0.0, TAU, 24, Color(1.0, 0.69, 0.23), 2.0)
