extends Node2D
## Root node of the entry scene.
##
## Draws a gently pulsing "sunstone" so you can see the game loop is alive.
## Replace this with real gameplay as the project grows.

var elapsed := 0.0  # seconds since start, for simple animation

# Warm "sunstone" accent palette.
const SUN_AMBER := Color("ffb03b")
const SUN_DEEP := Color("bf5700")


func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()  # ask the engine to call _draw() again this frame


func _draw() -> void:
	var center := get_viewport_rect().size / 2.0
	var pulse := (sin(elapsed * 2.0) + 1.0) / 2.0  # 0..1
	var radius := 60.0 + pulse * 20.0
	draw_circle(center, radius + 12.0, SUN_DEEP)
	draw_circle(center, radius, SUN_AMBER)


func _unhandled_input(event: InputEvent) -> void:
	# Esc quits (ui_cancel is a built-in Godot action).
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
