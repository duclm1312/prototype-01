class_name IsoBoard
extends Node2D

## Renders the 28x22 WonMart neighborhood on a 2.5D Isometric Square (Diamond) grid,
## tracks sector unlocks & debris, draws the active unit, and emits tile signals.

signal tile_clicked(cell: Vector2i)
signal tile_hovered(cell: Vector2i)

const IMath := preload("res://scripts/board/iso_math.gd")
const MapData := preload("res://scripts/data/wonmart_map_data.gd")

const SLAB_DEPTH := 9.0
const ELEV_STEP_HEIGHT := 11.0
const WONMART_ROOF_HEIGHT := 24.0
const STORAGE_ROOF_HEIGHT := 22.0
const DEBRIS_HEIGHT := 5.0

var grid_origin := Vector2.ZERO
var tiles: Dictionary = {}
var unlocked_sectors: Dictionary = {}

var hovered_cell := Vector2i(-1, -1)
var unit_cell := MapData.DEFAULT_START_CELL
var interaction_mode := "move"

var unit_move_range := 4
var unit_accent_color := Color("#38bdf8")

var landmark_entries: Array[Dictionary] = []


func _ready() -> void:
	reset_map()
	_setup_world_labels()
	_update_landmark_visibility()
	queue_redraw()


func reset_map() -> void:
	tiles = MapData.build_tiles()
	unlocked_sectors.clear()
	for sector_id in MapData.SECTORS:
		var meta: Dictionary = MapData.SECTORS[sector_id]
		unlocked_sectors[sector_id] = bool(meta.get("default_unlocked", false))
	unit_cell = MapData.DEFAULT_START_CELL
	interaction_mode = "move"
	_update_landmark_visibility()
	queue_redraw()


func cell_to_screen(cell: Vector2i) -> Vector2:
	return IMath.cell_to_screen(cell, grid_origin)


func screen_to_cell(pos: Vector2) -> Vector2i:
	return IMath.screen_to_cell(pos, grid_origin)


func cell_distance(a: Vector2i, b: Vector2i) -> int:
	return IMath.grid_distance(a, b)


func _setup_world_labels() -> void:
	for entry in landmark_entries:
		var old_lbl: Label = entry["label"]
		if is_instance_valid(old_lbl):
			old_lbl.queue_free()
	landmark_entries.clear()

	for lm in MapData.LANDMARKS:
		var lbl := Label.new()
		lbl.text = String(lm["label"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.size = Vector2(130.0, 24.0)
		var cell: Vector2i = lm["cell"]
		var lift := float(lm["lift"])
		lbl.position = cell_to_screen(cell) + Vector2(-65.0, -lift - 13.0)
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color("#ecfeff"))
		lbl.add_theme_color_override("font_outline_color", Color("#082f49"))
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.z_index = 10
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lbl)
		landmark_entries.append({
			"label": lbl,
			"sector_id": int(lm["sector_id"]),
		})


func _update_landmark_visibility() -> void:
	for lm in landmark_entries:
		var lbl: Label = lm["label"]
		var is_on := is_sector_unlocked(int(lm["sector_id"]))
		lbl.modulate = Color(1.0, 1.0, 1.0, 0.95) if is_on else Color(0.6, 0.7, 0.85, 0.28)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := screen_to_cell(get_local_mouse_position())
		tile_clicked.emit(cell)
	elif event is InputEventMouseMotion:
		var cell := screen_to_cell(get_local_mouse_position())
		if cell != hovered_cell:
			hovered_cell = cell
			tile_hovered.emit(cell)
			queue_redraw()


func is_sector_unlocked(sector_id: int) -> bool:
	return bool(unlocked_sectors.get(sector_id, false))


func is_walkable_cell(cell: Vector2i) -> bool:
	if not tiles.has(cell):
		return false
	var t: Dictionary = tiles[cell]
	if not is_sector_unlocked(int(t["sector_id"])):
		return false
	if bool(t["impassable"]) or bool(t["has_debris"]):
		return false
	return true


func get_tile(cell: Vector2i) -> Dictionary:
	if not tiles.has(cell):
		return {}
	return tiles[cell]


func toggle_sector(sector_id: int) -> String:
	unlocked_sectors[sector_id] = not is_sector_unlocked(sector_id)
	if not is_walkable_cell(unit_cell):
		unit_cell = _find_nearest_unlocked_walkable()
	_update_landmark_visibility()
	queue_redraw()
	var meta: Dictionary = MapData.SECTORS[sector_id]
	var state_str := "Unlocked" if unlocked_sectors[sector_id] else "Locked"
	return "%s %s (%s)." % [state_str, String(meta["name"]), String(meta["unlock_method"])]


func apply_sector_preset(ids: Array) -> String:
	for sector_id in MapData.SECTORS:
		unlocked_sectors[sector_id] = ids.has(sector_id)
	if not is_walkable_cell(unit_cell):
		unit_cell = _find_nearest_unlocked_walkable()
	_update_landmark_visibility()
	queue_redraw()
	return "Active preset: %d / %d sectors unlocked." % [ids.size(), MapData.SECTORS.size()]


func clear_debris_at(cell: Vector2i) -> Dictionary:
	if not tiles.has(cell):
		return {"cleared": false, "message": "No tile at (%d, %d)." % [cell.x, cell.y]}
	var tile: Dictionary = tiles[cell]
	var sid := int(tile["sector_id"])
	if bool(tile["has_debris"]):
		tile["has_debris"] = false
		queue_redraw()
		return {
			"cleared": true,
			"message": "Cleared debris at (%d, %d) in %s!" % [
				cell.x,
				cell.y,
				String(MapData.SECTORS[sid]["short"]),
			],
		}
	return {
		"cleared": false,
		"message": "No debris at (%d, %d). Click an orange X tile to clear." % [cell.x, cell.y],
	}


func clear_unlocked_debris() -> int:
	var cleared := 0
	for cell in tiles.keys():
		var tile: Dictionary = tiles[cell]
		if is_sector_unlocked(int(tile["sector_id"])) and bool(tile["has_debris"]):
			tile["has_debris"] = false
			cleared += 1
	queue_redraw()
	return cleared


func set_interaction_mode(mode: String) -> void:
	interaction_mode = mode
	queue_redraw()


func set_active_unit_visual(move_range: int, accent_color: Color) -> void:
	unit_move_range = move_range
	unit_accent_color = accent_color
	queue_redraw()


func move_unit_to(cell: Vector2i) -> bool:
	if not is_walkable_cell(cell):
		return false
	unit_cell = cell
	queue_redraw()
	return true


func get_full_screen_bounds() -> Rect2:
	var corners := [
		Vector2i(0, 0),
		Vector2i(MapData.COLS - 1, 0),
		Vector2i(0, MapData.ROWS - 1),
		Vector2i(MapData.COLS - 1, MapData.ROWS - 1),
	]
	var min_x := INF
	var max_x := -INF
	var min_y := INF
	var max_y := -INF
	for c in corners:
		var p := cell_to_screen(c)
		min_x = minf(min_x, p.x)
		max_x = maxf(max_x, p.x)
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	return Rect2(Vector2(min_x, min_y), Vector2(max_x - min_x, max_y - min_y))


func get_unlocked_screen_bounds() -> Rect2:
	var min_x := INF
	var max_x := -INF
	var min_y := INF
	var max_y := -INF
	var found := false

	for cell in tiles.keys():
		var tile: Dictionary = tiles[cell]
		if is_sector_unlocked(int(tile["sector_id"])):
			var p := cell_to_screen(cell)
			min_x = minf(min_x, p.x)
			max_x = maxf(max_x, p.x)
			min_y = minf(min_y, p.y)
			max_y = maxf(max_y, p.y)
			found = true

	if not found:
		return get_full_screen_bounds()
	return Rect2(Vector2(min_x, min_y), Vector2(max_x - min_x, max_y - min_y))


func get_map_stats() -> Dictionary:
	var unlocked_sectors_count := 0
	for sector_id in MapData.SECTORS:
		if is_sector_unlocked(sector_id):
			unlocked_sectors_count += 1

	var walkable_count := 0
	var debris_count := 0
	for cell in tiles.keys():
		var tile: Dictionary = tiles[cell]
		if is_sector_unlocked(int(tile["sector_id"])):
			if is_walkable_cell(cell):
				walkable_count += 1
			if bool(tile["has_debris"]):
				debris_count += 1

	return {
		"cols": MapData.COLS,
		"rows": MapData.ROWS,
		"total_tiles": MapData.COLS * MapData.ROWS,
		"total_sectors": MapData.SECTORS.size(),
		"unlocked_sectors_count": unlocked_sectors_count,
		"walkable_count": walkable_count,
		"debris_count": debris_count,
	}


func _find_nearest_unlocked_walkable() -> Vector2i:
	if is_walkable_cell(MapData.DEFAULT_START_CELL):
		return MapData.DEFAULT_START_CELL
	for cell in tiles.keys():
		if is_walkable_cell(cell):
			return cell
	return MapData.DEFAULT_START_CELL


func _get_tile_lift(tile: Dictionary) -> float:
	if tile.is_empty():
		return 0.0
	var sid := int(tile["sector_id"])
	var elev := int(tile["elevation"])
	if sid == 3:
		return WONMART_ROOF_HEIGHT
	if elev >= 2:
		return STORAGE_ROOF_HEIGHT
	if bool(tile["has_debris"]):
		return DEBRIS_HEIGHT
	return float(elev) * ELEV_STEP_HEIGHT


func _compute_tile_style(cell: Vector2i, tile: Dictionary) -> Dictionary:
	var sector_id := int(tile["sector_id"])
	var terrain := String(tile["terrain"])
	var unlocked := is_sector_unlocked(sector_id)
	var has_debris := bool(tile["has_debris"])

	var top_color: Color
	var border_color: Color

	if not unlocked:
		top_color = Color("#0e1526") if int(tile["elevation"]) == 0 else Color("#162338")
		if sector_id == 3:
			top_color = Color("#132a3a")
		border_color = Color("#1b263b")
	else:
		var sector_accent: Color = MapData.SECTORS[sector_id]["accent"]
		top_color = Color("#1e293b") if (cell.x + cell.y) % 2 == 0 else Color("#243247")
		top_color = top_color.lerp(sector_accent, 0.12)
		border_color = Color("#334155")

		match terrain:
			",":
				top_color = Color("#334155").lerp(sector_accent, 0.10)
			"=":
				top_color = Color("#131c2e")
				border_color = Color("#293548")
			"^":
				top_color = Color("#57534e").lerp(Color("#d97706"), 0.28)
				border_color = Color("#f59e0b")
			"K":
				top_color = Color("#334e52")
				border_color = Color("#5eead4")
			"L":
				top_color = Color("#0f766e").lerp(Color("#fbbf24"), 0.30)
				border_color = Color("#fbbf24")
			"R":
				if sector_id == 3:
					top_color = Color("#0891b2")
					border_color = Color("#22d3ee")
				else:
					top_color = Color("#1d4ed8")
					border_color = Color("#60a5fa")
			"M":
				top_color = Color("#0c4a6e")
				border_color = Color("#0284c7")
			"#":
				top_color = Color("#3f3f46")
				border_color = Color("#71717a")
			"E":
				top_color = Color("#7f1d1d")
				border_color = Color("#ef4444")

		if has_debris:
			top_color = Color("#7c2d12")
			border_color = Color("#fb923c")

		if interaction_mode == "move" and is_walkable_cell(cell):
			var dist := cell_distance(unit_cell, cell)
			if dist > 0 and dist <= unit_move_range:
				top_color = top_color.lerp(unit_accent_color, 0.26)

	var is_hovered := (cell == hovered_cell)
	if is_hovered and interaction_mode == "clear_debris" and unlocked and has_debris:
		border_color = Color("#fb923c")

	return {
		"top_color": top_color,
		"border_color": border_color,
		"lift": _get_tile_lift(tile),
		"is_hovered": is_hovered,
		"draw_debris_mark": unlocked and has_debris,
	}


func _draw() -> void:
	if tiles.is_empty():
		return

	# Painter's order for isometric diamonds: sort strictly by col + row
	var max_sum := MapData.COLS + MapData.ROWS - 1
	for s in range(max_sum):
		for row in range(MapData.ROWS):
			var col := s - row
			if col < 0 or col >= MapData.COLS:
				continue
			var cell := Vector2i(col, row)
			var tile: Dictionary = tiles[cell]
			var center := IMath.cell_to_screen(cell, grid_origin)
			var st := _compute_tile_style(cell, tile)
			_draw_iso_tile(
				center,
				st["top_color"],
				float(st["lift"]),
				st["border_color"],
				bool(st["is_hovered"]),
				bool(st["draw_debris_mark"])
			)
			if cell == unit_cell:
				_draw_unit(center - Vector2(0.0, float(st["lift"])), unit_accent_color)


func _draw_iso_tile(
	center: Vector2,
	top_color: Color,
	lift: float,
	base_border: Color,
	is_hovered: bool,
	draw_debris_mark: bool
) -> void:
	var top_center := center - Vector2(0.0, lift)
	var top := IMath.get_diamond_points(top_center, 0.8)
	var depth := Vector2(0.0, SLAB_DEPTH + lift)

	var left_side := PackedVector2Array([top[3], top[2], top[2] + depth, top[3] + depth])
	var right_side := PackedVector2Array([top[2], top[1], top[1] + depth, top[2] + depth])
	draw_colored_polygon(left_side, top_color.darkened(0.28))
	draw_colored_polygon(right_side, top_color.darkened(0.46))

	draw_colored_polygon(top, top_color)

	if draw_debris_mark:
		draw_line(top_center + Vector2(-9.0, -5.0), top_center + Vector2(9.0, 5.0), Color("#fed7aa"), 2.0)
		draw_line(top_center + Vector2(9.0, -5.0), top_center + Vector2(-9.0, 5.0), Color("#fed7aa"), 2.0)

	var outline := top.duplicate()
	outline.append(top[0])
	var border_col := Color("#fbbf24") if is_hovered else base_border
	var border_w := 2.4 if is_hovered else 1.0
	draw_polyline(outline, border_col, border_w, false)


func _draw_unit(center: Vector2, unit_color: Color) -> void:
	var shadow := IMath.get_diamond_points(center + Vector2(0.0, 2.0), 14.0)
	draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.45))

	var body := Rect2(center + Vector2(-12.0, -32.0), Vector2(24.0, 34.0))
	draw_rect(body, unit_color, true)
	draw_rect(Rect2(center + Vector2(-8.0, -26.0), Vector2(16.0, 7.0)), unit_color.lightened(0.65), true)
	draw_rect(body, Color("#f0f9ff"), false, 2.0)
