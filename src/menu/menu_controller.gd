extends Node2D
## The main menu / squad select. Shows the persistent Alarm meter and its flavor,
## and lets the player start a run with any company unlocked at the current
## Alarm (Bible §7b: Alarm unlocks better squads). Runs on the dark clear color.


func _ready() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var box := VBoxContainer.new()
	box.position = Vector2(90, 70)
	box.add_theme_constant_override("separation", 8)
	layer.add_child(box)

	var title := Label.new()
	title.text = "SUNSTONE"
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(1.0, 0.69, 0.23))
	box.add_child(title)

	var alarm := Label.new()
	alarm.add_theme_font_size_override("font_size", 20)
	alarm.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	alarm.text = "Alarm   %d / %d" % [Meta.state.alarm, Meta.state.alarm_max]
	box.add_child(alarm)

	var flavor := Label.new()
	flavor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	flavor.custom_minimum_size = Vector2(540, 0)
	flavor.add_theme_color_override("font_color", Color(0.72, 0.74, 0.82))
	flavor.text = Meta.alarm_flavor()
	box.add_child(flavor)

	box.add_child(_spacer(14))
	var pick := Label.new()
	pick.text = "Choose your company"
	pick.add_theme_color_override("font_color", Color(0.85, 0.8, 0.65))
	box.add_child(pick)

	for id: String in Database.squads:
		_add_squad_row(box, Database.squads[id])


func _add_squad_row(box: VBoxContainer, squad: SquadData) -> void:
	var unlocked := Meta.state.alarm >= squad.unlock_alarm
	var btn := Button.new()
	btn.text = squad.display_name
	btn.disabled = not unlocked
	if unlocked:
		btn.pressed.connect(_begin.bind(squad.id))
	box.add_child(btn)

	var desc := Label.new()
	desc.add_theme_font_size_override("font_size", 12)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(540, 0)
	if unlocked:
		desc.text = squad.description
		desc.add_theme_color_override("font_color", Color(0.66, 0.68, 0.76))
	else:
		desc.text = "Locked — reach Alarm %d." % squad.unlock_alarm
		desc.add_theme_color_override("font_color", Color(0.55, 0.5, 0.45))
	box.add_child(desc)
	box.add_child(_spacer(6))


func _spacer(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


func _begin(squad_id: String) -> void:
	Meta.note_attempt()
	Run.new_run(squad_id)
	get_tree().change_scene_to_file("res://scenes/map/map.tscn")
