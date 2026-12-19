class_name IsoMath
extends RefCounted

## Pure static 2:1 isometric square (diamond) grid coordinate & projection helpers.

const TILE_W := 64.0
const TILE_H := 32.0
const HALF_W := 32.0
const HALF_H := 16.0

const CARDINAL_DIRS := [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]


static func grid_distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


static func cell_to_screen(cell: Vector2i, origin: Vector2 = Vector2.ZERO) -> Vector2:
	return origin + Vector2(
		(float(cell.x) - float(cell.y)) * HALF_W,
		(float(cell.x) + float(cell.y)) * HALF_H
	)


static func screen_to_cell(pos: Vector2, origin: Vector2 = Vector2.ZERO) -> Vector2i:
	var rel := pos - origin
	var fcol := (rel.x / HALF_W + rel.y / HALF_H) * 0.5
	var frow := (rel.y / HALF_H - rel.x / HALF_W) * 0.5
	return Vector2i(roundi(fcol), roundi(frow))


static func get_diamond_points(center: Vector2, inset: float = 1.0) -> PackedVector2Array:
	var hw := HALF_W - inset
	var hh := HALF_H - inset * 0.5
	return PackedVector2Array([
		center + Vector2(0.0, -hh), # 0: Top
		center + Vector2(hw, 0.0),  # 1: Right
		center + Vector2(0.0, hh),  # 2: Bottom
		center + Vector2(-hw, 0.0), # 3: Left
	])


static func get_neighbors(cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in CARDINAL_DIRS:
		out.append(cell + (d as Vector2i))
	return out
