class_name Grid
extends RefCounted
## Pure logic for the combat board: bounds, occupancy, cell<->world mapping, and
## breadth-first movement range. Holds no rendering — CombatManager draws it.

const CELL_SIZE := 64

var width: int
var height: int
var _occupant: Dictionary = {}  # Vector2i -> CombatUnit

# Orthogonal movement only (clean tactics; no diagonal shuffling).
const _DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


func _init(w: int, h: int) -> void:
	width = w
	height = h


func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.x < width and c.y >= 0 and c.y < height


func is_occupied(c: Vector2i) -> bool:
	return _occupant.has(c)


func occupant(c: Vector2i) -> CombatUnit:
	return _occupant.get(c)


func set_occupant(c: Vector2i, u: CombatUnit) -> void:
	_occupant[c] = u


func clear_cell(c: Vector2i) -> void:
	_occupant.erase(c)


func cell_to_world(c: Vector2i) -> Vector2:
	return Vector2(c.x * CELL_SIZE + CELL_SIZE / 2.0, c.y * CELL_SIZE + CELL_SIZE / 2.0)


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(int(floor(p.x / CELL_SIZE)), int(floor(p.y / CELL_SIZE)))


static func distance(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)  # Manhattan


## Cells reachable from [param start] within [param max_steps], blocked by any
## occupied cell. Returns { Vector2i cell: int steps }, excluding start.
func reachable(start: Vector2i, max_steps: int) -> Dictionary:
	var result: Dictionary = {}
	var dist: Dictionary = {start: 0}
	var frontier: Array[Vector2i] = [start]
	while not frontier.is_empty():
		var cur: Vector2i = frontier.pop_front()
		var d: int = dist[cur]
		if d >= max_steps:
			continue
		for dir in _DIRS:
			var n: Vector2i = cur + dir
			if dist.has(n) or not in_bounds(n) or _occupant.has(n):
				continue
			dist[n] = d + 1
			result[n] = d + 1
			frontier.append(n)
	return result
