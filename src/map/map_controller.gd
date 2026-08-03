extends Node2D
## The travel map: the between-combat layer that strings encounters into a run.
## Reads/writes the shared Run.state. Launches combat by switching scenes;
## combat writes its result back and returns here (see CombatManager).
##
## Route choice (Bible §6): Mist route burns Charge but keeps you ahead; Safe
## route spares Charge but lets the hunters gain ground. Linger and they catch
## you — the Highfleet "keep moving or die" clock, on FTL-style nodes.

const MIST_TRAVEL_DRAIN := 3   # Charge lost taking the fast mist route
const TITHE_CHARGE := 5        # Charge gained from a town tithe

const NODE_SPACING := 180.0
const NODE_Y := 210.0
const NODE_X0 := 90.0

var _hud: Label
var _buttons: VBoxContainer


func _ready() -> void:
	if Run.state == null:
		Run.new_run()
	_setup_ui()
	_setup_camera()
	_render()


func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_hud = Label.new()
	_hud.position = Vector2(16, 12)
	_hud.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	layer.add_child(_hud)
	_buttons = VBoxContainer.new()
	_buttons.position = Vector2(16, 320)
	_buttons.add_theme_constant_override("separation", 8)
	layer.add_child(_buttons)


func _setup_camera() -> void:
	var cam := Camera2D.new()
	var span: int = max(1, Run.state.nodes.size() - 1)
	cam.position = Vector2(NODE_X0 + span * NODE_SPACING / 2.0, NODE_Y)
	add_child(cam)
	cam.make_current()


# --- Flow --------------------------------------------------------------------

func _render() -> void:
	var s := Run.state
	_update_hud()
	_clear_buttons()
	queue_redraw()
	if s.over:
		_show_result()
		return
	var node: Dictionary = s.nodes[s.current_index]
	if node.get("type", "") == "capital":
		s.over = true
		s.won = true
		s.message = "The warning reaches the King. He turns back from the trap."
		_render()
		return
	# An unresolved node needs to be handled before we can move on.
	if s.resolved_index < s.current_index:
		_resolve_node(node)
		return
	# Resolved: offer travel to the next node.
	if s.current_index + 1 < s.nodes.size():
		var nxt: Dictionary = s.nodes[s.current_index + 1]
		_add_button("Mist route  →  %s   (−%d Charge, stay ahead)"
				% [nxt.get("label", "?"), MIST_TRAVEL_DRAIN], _travel.bind(true))
		_add_button("Safe route  →  %s   (hunters gain ground)"
				% nxt.get("label", "?"), _travel.bind(false))


func _resolve_node(node: Dictionary) -> void:
	match node.get("type", ""):
		"combat":
			get_tree().change_scene_to_file("res://scenes/combat/combat.tscn")
		"town":
			_open_town()
		_:
			Run.state.resolved_index = Run.state.current_index
			_render()


func _travel(mist: bool) -> void:
	var s := Run.state
	s.current_index += 1
	if mist:
		s.charge = max(0, s.charge - MIST_TRAVEL_DRAIN)
		s.pursuer_index += 1
	else:
		s.pursuer_index += 2
	if s.pursuer_index >= s.current_index:
		s.over = true
		s.won = false
		s.message = "The hunters run you down in the mist. The warning is lost."
	_render()


func _open_town() -> void:
	_clear_buttons()
	_update_hud()
	queue_redraw()
	var s := Run.state
	_add_button("Tithe: a local offers years  (+%d Charge, hunters gain ground)"
			% TITHE_CHARGE, _town_tithe)
	_add_button("Move on  (spend nothing)", _town_leave)


func _town_tithe() -> void:
	var s := Run.state
	s.charge = min(s.max_charge, s.charge + TITHE_CHARGE)
	s.pursuer_index += 1  # lingering costs ground
	s.resolved_index = s.current_index
	if s.pursuer_index >= s.current_index:
		s.over = true
		s.won = false
		s.message = "You lingered too long. The hunters close in."
	_render()


func _town_leave() -> void:
	Run.state.resolved_index = Run.state.current_index
	_render()


func _show_result() -> void:
	_clear_buttons()
	_add_button("New run", func() -> void:
		Run.new_run()
		get_tree().reload_current_scene())


# --- HUD & buttons -----------------------------------------------------------

func _update_hud() -> void:
	var s := Run.state
	var here: String = s.nodes[s.current_index].get("label", "?") if not s.over else "—"
	var roster_bits := PackedStringArray()
	for m: Dictionary in s.roster:
		roster_bits.append("%s(%d)" % [m.get("id", "?"), m.get("max_health", 0)])
	var lead: int = s.current_index - s.pursuer_index
	var text := "SUNSTONE — the road to the capital\n"
	text += "Charge %d/%d      Squad: %s\n" % [s.charge, s.max_charge, ", ".join(roster_bits)]
	if s.over:
		text += "\n%s" % s.message
	else:
		text += "At: %s      Hunters: %d node(s) behind" % [here, max(0, lead)]
	_hud.text = text


func _add_button(text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.pressed.connect(cb)
	_buttons.add_child(b)


func _clear_buttons() -> void:
	for c in _buttons.get_children():
		c.queue_free()


# --- Map drawing -------------------------------------------------------------

func _node_pos(i: int) -> Vector2:
	return Vector2(NODE_X0 + i * NODE_SPACING, NODE_Y)


func _draw() -> void:
	var s := Run.state
	# Edges.
	for i in range(s.nodes.size() - 1):
		draw_line(_node_pos(i), _node_pos(i + 1), Color(0.3, 0.28, 0.36), 2.0)

	var font := ThemeDB.fallback_font
	for i in s.nodes.size():
		var p := _node_pos(i)
		var node: Dictionary = s.nodes[i]
		draw_circle(p, 22.0, _node_color(node.get("type", "")))
		if i == s.current_index and not s.over:
			draw_arc(p, 30.0, 0.0, TAU, 32, Color(1.0, 0.69, 0.23), 3.0)
		draw_string(font, p + Vector2(-70, 46), node.get("label", "?"),
				HORIZONTAL_ALIGNMENT_CENTER, 140, 14, Color(0.85, 0.82, 0.9))

	# Pursuer marker (clamped onto the visible line).
	if not s.over:
		var pi: int = clampi(s.pursuer_index, 0, s.nodes.size() - 1)
		var pp := _node_pos(pi) + Vector2(0, -40)
		draw_string(font, pp + Vector2(-30, 0), "hunters", HORIZONTAL_ALIGNMENT_CENTER,
				60, 13, Color(0.85, 0.3, 0.3))
		draw_line(pp + Vector2(0, 6), _node_pos(pi) + Vector2(0, -22),
				Color(0.7, 0.25, 0.25), 2.0)


func _node_color(type: String) -> Color:
	match type:
		"start": return Color(0.4, 0.55, 0.7)
		"combat": return Color(0.6, 0.3, 0.32)
		"town": return Color(0.55, 0.5, 0.3)
		"capital": return Color(0.85, 0.65, 0.25)
		_: return Color(0.4, 0.4, 0.45)
