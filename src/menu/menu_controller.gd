extends Node2D
## The main menu — the game's front door. Shows the persistent Alarm meter and
## its flavor, and starts a fresh run. Runs on the project's dark clear color.

var _alarm: Label
var _flavor: Label


func _ready() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var box := VBoxContainer.new()
	box.position = Vector2(90, 96)
	box.add_theme_constant_override("separation", 12)
	layer.add_child(box)

	var title := Label.new()
	title.text = "SUNSTONE"
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color(1.0, 0.69, 0.23))
	box.add_child(title)

	var sub := Label.new()
	sub.text = "The road to Meridia"
	sub.add_theme_color_override("font_color", Color(0.62, 0.64, 0.74))
	box.add_child(sub)

	box.add_child(_spacer(16))

	_alarm = Label.new()
	_alarm.add_theme_font_size_override("font_size", 22)
	_alarm.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	box.add_child(_alarm)

	_flavor = Label.new()
	_flavor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_flavor.custom_minimum_size = Vector2(520, 0)
	_flavor.add_theme_color_override("font_color", Color(0.72, 0.74, 0.82))
	box.add_child(_flavor)

	box.add_child(_spacer(20))

	var begin := Button.new()
	begin.text = "Begin a run"
	begin.pressed.connect(_begin)
	box.add_child(begin)

	_refresh()


func _spacer(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


func _refresh() -> void:
	var s := Meta.state
	_alarm.text = "Alarm   %d / %d" % [s.alarm, s.alarm_max]
	_flavor.text = Meta.alarm_flavor()


func _begin() -> void:
	Meta.note_attempt()
	Run.new_run()
	get_tree().change_scene_to_file("res://scenes/map/map.tscn")
