class_name IsoBoard
extends Node2D

## Renders the 44x34 WonMart neighborhood on a 2.5D Isometric Square (Diamond) grid,
## tracks sector unlocks, debris, placed defenses (including rotatable 2x1 Cart
## Barricades and 3D crate/pallet tiles), all 3 crew, active Shutter, and
## toggleable Day 1 enemy wave using crisp 30x30 pixel sprites.

signal tile_clicked(cell: Vector2i)
signal tile_hovered(cell: Vector2i)
signal placement_rotation_changed(rotation: int)

const IMath := preload("res://scripts/board/iso_math.gd")
const MapData := preload("res://scripts/data/wonmart_map_data.gd")
const DefenseRes := preload("res://scripts/data/defense_data.gd")
const UnitRes := preload("res://scripts/data/unit_data.gd")
const Enemies := preload("res://scripts/data/enemy_catalog.gd")

const SLAB_DEPTH := 9.0
const ELEV_STEP_HEIGHT := 13.0
const WONMART_ROOF_HEIGHT := 28.0
const STORAGE_ROOF_HEIGHT := 26.0
const DEBRIS_HEIGHT := 5.0

const DEFAULT_ALLY_CELLS := [
	Vector2i(19, 18), # Manager
	Vector2i(23, 18), # Sparks
	Vector2i(18, 20), # Pip
]

var grid_origin := Vector2.ZERO
var tiles: Dictionary = {}
var unlocked_sectors: Dictionary = {}

var hovered_cell := Vector2i(-1, -1)
var interaction_mode := "move" # "move", "clear_debris", "place_<defense_id>"

var squad_refs: Array = []
var ally_positions: Dictionary = {} # { int index: Vector2i }
var selected_ally_idx := 0

var enemy_entries: Array[Dictionary] = [] # { "unit": UnitRes, "cell": Vector2i }
var placed_defense_entries: Array[Dictionary] = [] # { "def": DefenseRes, "anchor": Vector2i, "cells": Array[Vector2i], "rotation": int }
var cell_to_defense: Dictionary = {} # { Vector2i: Dictionary }
var placement_rotation := 0 # 0 = SE (+X), 1 = SW (+Y)

var texture_cache: Dictionary = {}
var flipped_texture_cache: Dictionary = {}
var landmark_entries: Array[Dictionary] = []

var unit_move_range := 4
var unit_accent_color := Color("#38bdf8")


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

	placed_defense_entries.clear()
	cell_to_defense.clear()
	placement_rotation = 0
	enemy_entries.clear()
	interaction_mode = "move"
	_reset_ally_positions()
	_update_landmark_visibility()
	queue_redraw()


func _reset_ally_positions() -> void:
	ally_positions.clear()
	var count := maxi(1, squad_refs.size())
	for i in range(count):
		var target: Vector2i = DEFAULT_ALLY_CELLS[i] if i < DEFAULT_ALLY_CELLS.size() else MapData.DEFAULT_START_CELL
		ally_positions[i] = target


func set_squad(squad: Array, active_idx: int) -> void:
	squad_refs = squad
	selected_ally_idx = clampi(active_idx, 0, maxi(0, squad.size() - 1))
	if ally_positions.size() != squad.size():
		_reset_ally_positions()
	queue_redraw()


func set_selected_ally(active_idx: int, move_range: int, accent_color: Color) -> void:
	selected_ally_idx = clampi(active_idx, 0, maxi(0, squad_refs.size() - 1))
	unit_move_range = move_range
	unit_accent_color = accent_color
	queue_redraw()


func set_active_unit_visual(move_range: int, accent_color: Color) -> void:
	unit_move_range = move_range
	unit_accent_color = accent_color
	queue_redraw()


func get_selected_ally_cell() -> Vector2i:
	return ally_positions.get(selected_ally_idx, MapData.DEFAULT_START_CELL)


func get_ally_index_at(cell: Vector2i) -> int:
	for idx in ally_positions.keys():
		if ally_positions[idx] == cell:
			return int(idx)
	return -1


func get_enemy_at(cell: Vector2i) -> UnitRes:
	for entry in enemy_entries:
		if entry["cell"] == cell:
			return entry["unit"]
	return null


func get_unit_at(cell: Vector2i) -> UnitRes:
	var ally_idx := get_ally_index_at(cell)
	if ally_idx >= 0 and ally_idx < squad_refs.size():
		return squad_refs[ally_idx]
	return get_enemy_at(cell)


func get_defense_entry_at(cell: Vector2i) -> Dictionary:
	return cell_to_defense.get(cell, {})


func get_defense_at(cell: Vector2i) -> DefenseRes:
	if cell_to_defense.has(cell):
		var entry: Dictionary = cell_to_defense[cell]
		return entry["def"]
	return null


func rotate_placement() -> int:
	placement_rotation = (placement_rotation + 1) % 2
	queue_redraw()
	placement_rotation_changed.emit(placement_rotation)
	return placement_rotation


func get_rotation_label() -> String:
	return "SE (+X)" if placement_rotation == 0 else "SW (+Y)"


func get_defense_footprint(anchor: Vector2i, def_obj: DefenseRes, rotation: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = [anchor]
	if def_obj != null and def_obj.footprint_size == Vector2i(2, 1):
		var offset := Vector2i(1, 0) if (rotation % 2 == 0) else Vector2i(0, 1)
		cells.append(anchor + offset)
	return cells


func can_place_defense(anchor: Vector2i, def_obj: DefenseRes, rotation: int) -> Dictionary:
	var cells := get_defense_footprint(anchor, def_obj, rotation)
	for c in cells:
		if not tiles.has(c):
			return {"ok": false, "reason": "Footprint extends out of bounds at (%d, %d)." % [c.x, c.y], "cells": cells}
		var t: Dictionary = tiles[c]
		if not is_sector_unlocked(int(t["sector_id"])):
			return {"ok": false, "reason": "Cannot build in a locked sector (%d, %d)." % [c.x, c.y], "cells": cells}
		if bool(t["impassable"]) or bool(t["has_debris"]):
			return {"ok": false, "reason": "Tile (%d, %d) is blocked (clear debris or avoid walls)." % [c.x, c.y], "cells": cells}
		if bool(t["is_spawn"]):
			return {"ok": false, "reason": "Cannot build directly on an enemy spawn tile (%d, %d)." % [c.x, c.y], "cells": cells}
		if int(t["elevation"]) >= 2:
			return {"ok": false, "reason": "Cannot place ground defenses on high rooftops.", "cells": cells}
		if cell_to_defense.has(c):
			return {"ok": false, "reason": "Overlaps an existing defense at (%d, %d)." % [c.x, c.y], "cells": cells}
		if def_obj.blocks_movement and is_tile_occupied_by_unit(c):
			return {"ok": false, "reason": "Cannot place blocking %s on an occupied tile (%d, %d)." % [def_obj.short_name, c.x, c.y], "cells": cells}
	return {"ok": true, "reason": "", "cells": cells}


func is_tile_occupied_by_unit(cell: Vector2i) -> bool:
	return get_ally_index_at(cell) >= 0 or get_enemy_at(cell) != null


func is_shutter_cell(cell: Vector2i) -> bool:
	return MapData.SHUTTER_CELLS.has(cell)


func cell_to_screen(cell: Vector2i) -> Vector2:
	return IMath.cell_to_screen(cell, grid_origin)


func screen_to_cell(pos: Vector2) -> Vector2i:
	return IMath.screen_to_cell(pos, grid_origin)


func cell_distance(a: Vector2i, b: Vector2i) -> int:
	return IMath.grid_distance(a, b)


func _get_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if texture_cache.has(path):
		return texture_cache[path]
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		texture_cache[path] = tex
		return tex
	return null


func _get_flipped_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if flipped_texture_cache.has(path):
		return flipped_texture_cache[path]
	var tex := _get_texture(path)
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return null
	var flipped_img := img.duplicate() as Image
	flipped_img.flip_x()
	var flipped_tex := ImageTexture.create_from_image(flipped_img)
	flipped_texture_cache[path] = flipped_tex
	return flipped_tex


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
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		if interaction_mode.begins_with("place_"):
			rotate_placement()
		return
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


func get_effective_elevation(cell: Vector2i) -> int:
	if not tiles.has(cell):
		return 0
	var elev := int(tiles[cell]["elevation"])
	var def_obj := get_defense_at(cell)
	if def_obj != null:
		elev += def_obj.elevation_bonus
	return elev


func is_walkable_cell(cell: Vector2i) -> bool:
	if not tiles.has(cell):
		return false
	var t: Dictionary = tiles[cell]
	if not is_sector_unlocked(int(t["sector_id"])):
		return false
	if bool(t["impassable"]) or bool(t["has_debris"]):
		return false
	var def_obj := get_defense_at(cell)
	if def_obj != null and def_obj.blocks_movement:
		return false
	return true


func get_tile(cell: Vector2i) -> Dictionary:
	if not tiles.has(cell):
		return {}
	return tiles[cell]


func toggle_sector(sector_id: int) -> String:
	unlocked_sectors[sector_id] = not is_sector_unlocked(sector_id)
	_relocate_locked_allies()
	_update_landmark_visibility()
	queue_redraw()
	var meta: Dictionary = MapData.SECTORS[sector_id]
	var state_str := "Unlocked" if unlocked_sectors[sector_id] else "Locked"
	return "%s %s (%s)." % [state_str, String(meta["name"]), String(meta["unlock_method"])]


func apply_sector_preset(ids: Array) -> String:
	for sector_id in MapData.SECTORS:
		unlocked_sectors[sector_id] = ids.has(sector_id)
	_relocate_locked_allies()
	_update_landmark_visibility()
	queue_redraw()
	return "Active preset: %d / %d sectors unlocked." % [ids.size(), MapData.SECTORS.size()]


func _relocate_locked_allies() -> void:
	for idx in ally_positions.keys():
		var pos: Vector2i = ally_positions[idx]
		if not is_walkable_cell(pos):
			ally_positions[idx] = _find_nearest_unlocked_walkable()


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


func place_or_remove_defense(cell: Vector2i, defense_id: String) -> String:
	if not tiles.has(cell):
		return "No tile at (%d, %d)." % [cell.x, cell.y]
	if cell_to_defense.has(cell):
		var entry: Dictionary = cell_to_defense[cell]
		var old_def: DefenseRes = entry["def"]
		var old_cells: Array = entry["cells"]
		for c in old_cells:
			cell_to_defense.erase(c)
		placed_defense_entries.erase(entry)
		queue_redraw()
		if old_cells.size() > 1:
			var a: Vector2i = old_cells[0]
			var b: Vector2i = old_cells[1]
			return "Removed %s from (%d, %d)–(%d, %d)." % [old_def.display_name, a.x, a.y, b.x, b.y]
		return "Removed %s from (%d, %d)." % [old_def.display_name, cell.x, cell.y]

	var new_def := DefenseRes.create_defense(defense_id)
	var check := can_place_defense(cell, new_def, placement_rotation)
	if not bool(check["ok"]):
		return String(check["reason"])

	var cells: Array[Vector2i] = check["cells"]
	var new_entry := {
		"def": new_def,
		"anchor": cell,
		"cells": cells,
		"rotation": placement_rotation,
	}
	placed_defense_entries.append(new_entry)
	for c in cells:
		cell_to_defense[c] = new_entry
	queue_redraw()
	if cells.size() > 1:
		var b: Vector2i = cells[1]
		return "Placed %s (%s) at (%d, %d)–(%d, %d)." % [new_def.display_name, get_rotation_label(), cell.x, cell.y, b.x, b.y]
	return "Placed %s at (%d, %d)." % [new_def.display_name, cell.x, cell.y]


func is_wave_active() -> bool:
	return not enemy_entries.is_empty()


func toggle_test_wave() -> String:
	if is_wave_active():
		enemy_entries.clear()
		queue_redraw()
		return "Cleared Day 1 test wave."

	enemy_entries = Enemies.create_day1_test_wave()
	queue_redraw()
	return "Spawned %d Act 1 enemies on Front Street! Hover them to inspect stats." % enemy_entries.size()


func set_interaction_mode(mode: String) -> void:
	interaction_mode = mode
	queue_redraw()


func move_unit_to(cell: Vector2i) -> bool:
	if not is_walkable_cell(cell) or is_tile_occupied_by_unit(cell):
		return false
	ally_positions[selected_ally_idx] = cell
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
		"defense_count": placed_defense_entries.size(),
		"enemy_count": enemy_entries.size(),
	}


func _find_nearest_unlocked_walkable() -> Vector2i:
	if is_walkable_cell(MapData.DEFAULT_START_CELL) and not is_tile_occupied_by_unit(MapData.DEFAULT_START_CELL):
		return MapData.DEFAULT_START_CELL
	for cell in tiles.keys():
		if is_walkable_cell(cell) and not is_tile_occupied_by_unit(cell):
			return cell
	return MapData.DEFAULT_START_CELL


func _get_base_tile_lift(tile: Dictionary) -> float:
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


func _get_tile_lift(cell: Vector2i, tile: Dictionary) -> float:
	if tile.is_empty():
		return 0.0
	var base := _get_base_tile_lift(tile)
	var def_obj := get_defense_at(cell)
	if def_obj != null and def_obj.elevation_bonus > 0:
		var sid := int(tile["sector_id"])
		if sid != 3 and int(tile["elevation"]) < 2 and not bool(tile["has_debris"]):
			return base + float(def_obj.elevation_bonus) * ELEV_STEP_HEIGHT
	return base


func _compute_tile_style(cell: Vector2i, tile: Dictionary) -> Dictionary:
	var sector_id := int(tile["sector_id"])
	var terrain := String(tile["terrain"])
	var unlocked := is_sector_unlocked(sector_id)
	var has_debris := bool(tile["has_debris"])
	var active_cell := get_selected_ally_cell()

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

		if is_shutter_cell(cell):
			border_color = Color("#38bdf8")

		if has_debris:
			top_color = Color("#7c2d12")
			border_color = Color("#fb923c")

		if interaction_mode == "move" and is_walkable_cell(cell):
			var dist := cell_distance(active_cell, cell)
			if dist > 0 and dist <= unit_move_range:
				top_color = top_color.lerp(unit_accent_color, 0.24)

	var is_hovered := (cell == hovered_cell)
	if is_hovered and interaction_mode == "clear_debris" and unlocked and has_debris:
		border_color = Color("#fb923c")
	elif is_hovered and interaction_mode.begins_with("place_") and unlocked:
		border_color = Color("#4ade80")

	return {
		"top_color": top_color,
		"border_color": border_color,
		"lift": _get_tile_lift(cell, tile),
		"base_lift": _get_base_tile_lift(tile),
		"is_hovered": is_hovered,
		"draw_debris_mark": unlocked and has_debris,
		"draw_shutter": unlocked and is_shutter_cell(cell),
	}


func _draw() -> void:
	if tiles.is_empty():
		return

	# Precompute defense placement ghost preview state
	var preview_def: DefenseRes = null
	var preview_cells: Array[Vector2i] = []
	var preview_valid := false
	var preview_is_remove := false
	if interaction_mode.begins_with("place_") and tiles.has(hovered_cell):
		if cell_to_defense.has(hovered_cell):
			preview_is_remove = true
			var existing_entry: Dictionary = cell_to_defense[hovered_cell]
			for c in existing_entry["cells"]:
				preview_cells.append(c)
		else:
			var def_id := interaction_mode.trim_prefix("place_")
			preview_def = DefenseRes.create_defense(def_id)
			var check := can_place_defense(hovered_cell, preview_def, placement_rotation)
			preview_valid = bool(check["ok"])
			preview_cells = check["cells"]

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
			var lift := float(st["lift"])
			var base_lift := float(st["base_lift"])
			var top_center := center - Vector2(0.0, lift)
			var unlocked := is_sector_unlocked(int(tile["sector_id"]))
			var def_entry := get_defense_entry_at(cell)
			var def_obj: DefenseRes = def_entry["def"] if not def_entry.is_empty() else null

			var in_preview := preview_cells.has(cell)
			var is_tile_hovered := bool(st["is_hovered"]) or in_preview
			var border_col: Color = st["border_color"]
			if in_preview:
				if preview_is_remove:
					border_col = Color("#fb923c")
				else:
					border_col = Color("#4ade80") if preview_valid else Color("#f87171")

			var has_pallets := (unlocked and def_obj != null and def_obj.id == "stacked_pallets")
			var is_natural_crate := (unlocked and String(tile["terrain"]) == "^" and not bool(tile["has_debris"]))

			if is_natural_crate or has_pallets:
				# Draw continuous ground slab beneath the 3D crate/pallet block
				var ground_lift := 0.0 if is_natural_crate else base_lift
				var sector_accent: Color = MapData.SECTORS[int(tile["sector_id"])]["accent"]
				var ground_col := Color("#1e293b") if (cell.x + cell.y) % 2 == 0 else Color("#243247")
				ground_col = ground_col.lerp(sector_accent, 0.12)
				if String(tile["terrain"]) == ",":
					ground_col = Color("#334155").lerp(sector_accent, 0.10)
				_draw_iso_tile(
					center,
					ground_col,
					ground_lift,
					Color("#334155"),
					false,
					false,
					bool(st["draw_shutter"])
				)
				var move_tint := 0.0
				if interaction_mode == "move" and is_walkable_cell(cell):
					var dist := cell_distance(get_selected_ally_cell(), cell)
					if dist > 0 and dist <= unit_move_range:
						move_tint = 0.24
				if is_natural_crate:
					_draw_crate_block(
						center,
						0.0,
						ELEV_STEP_HEIGHT,
						false,
						is_tile_hovered,
						border_col if in_preview else Color("#fbbf24"),
						move_tint,
						1.0
					)
				if has_pallets:
					_draw_crate_block(
						center,
						base_lift,
						lift,
						true,
						is_tile_hovered,
						border_col if in_preview else Color("#fbbf24"),
						move_tint,
						1.0
					)
			else:
				_draw_iso_tile(
					center,
					st["top_color"],
					lift,
					border_col,
					is_tile_hovered and not in_preview,
					bool(st["draw_debris_mark"]),
					bool(st["draw_shutter"]),
					in_preview
				)

			# Draw placed defenses (stacked_pallets is already rendered as the raised crate tile!)
			if def_obj != null and unlocked and def_obj.id != "stacked_pallets":
				if def_obj.id == "cart_barricade":
					var cells: Array = def_entry["cells"]
					# Draw 2x1 barricade strictly on the front-most cell in painter's order
					if cells.size() >= 2 and cell == cells[cells.size() - 1]:
						var c_a: Vector2i = cells[0]
						var c_b: Vector2i = cells[1]
						var p_a := IMath.cell_to_screen(c_a, grid_origin) - Vector2(0.0, _get_tile_lift(c_a, tiles[c_a]))
						var p_b := IMath.cell_to_screen(c_b, grid_origin) - Vector2(0.0, _get_tile_lift(c_b, tiles[c_b]))
						_draw_cart_barricade(p_a, p_b, int(def_entry["rotation"]), Color.WHITE)
				else:
					_draw_defense(top_center, def_obj, Color.WHITE)

			# Draw ghost preview for placement tool on the front-most footprint cell
			if not preview_is_remove and preview_def != null and not preview_cells.is_empty() and cell == preview_cells[preview_cells.size() - 1]:
				var ghost_col := Color(0.55, 1.0, 0.65, 0.60) if preview_valid else Color(1.0, 0.45, 0.45, 0.55)
				if preview_def.id == "cart_barricade" and preview_cells.size() >= 2:
					var c_a: Vector2i = preview_cells[0]
					var c_b: Vector2i = preview_cells[1]
					var lift_a := _get_tile_lift(c_a, tiles[c_a]) if tiles.has(c_a) else 0.0
					var lift_b := _get_tile_lift(c_b, tiles[c_b]) if tiles.has(c_b) else 0.0
					var p_a := IMath.cell_to_screen(c_a, grid_origin) - Vector2(0.0, lift_a)
					var p_b := IMath.cell_to_screen(c_b, grid_origin) - Vector2(0.0, lift_b)
					_draw_cart_barricade(p_a, p_b, placement_rotation, ghost_col)
				elif preview_def.id == "stacked_pallets":
					var preview_border := Color("#4ade80") if preview_valid else Color("#f87171")
					_draw_crate_block(
						center,
						base_lift,
						base_lift + ELEV_STEP_HEIGHT,
						true,
						true,
						preview_border,
						0.0,
						0.58,
						Color(0.55, 1.0, 0.65) if preview_valid else Color(1.0, 0.45, 0.45)
					)
				else:
					_draw_defense(top_center, preview_def, ghost_col)

			var ally_idx := get_ally_index_at(cell)
			if ally_idx >= 0 and ally_idx < squad_refs.size():
				var ally: UnitRes = squad_refs[ally_idx]
				_draw_unit(top_center, ally, ally_idx == selected_ally_idx)
			else:
				var enemy := get_enemy_at(cell)
				if enemy != null:
					_draw_unit(top_center, enemy, false)


func _draw_iso_tile(
	center: Vector2,
	top_color: Color,
	lift: float,
	base_border: Color,
	is_hovered: bool,
	draw_debris_mark: bool,
	draw_shutter: bool,
	force_thick_border: bool = false
) -> void:
	var top_center := center - Vector2(0.0, lift)
	var top := IMath.get_diamond_points(top_center, 0.8)
	var depth := Vector2(0.0, SLAB_DEPTH + lift)

	var left_side := PackedVector2Array([top[3], top[2], top[2] + depth, top[3] + depth])
	var right_side := PackedVector2Array([top[2], top[1], top[1] + depth, top[2] + depth])
	draw_colored_polygon(left_side, top_color.darkened(0.28))
	draw_colored_polygon(right_side, top_color.darkened(0.46))

	draw_colored_polygon(top, top_color)

	if draw_shutter:
		# Highlight the WonMart Main Entrance shutter along the NW edge (Left -> Top)
		draw_line(top[3], top[0], Color("#38bdf8"), 4.0)
		draw_line(top[3] + Vector2(3.0, 2.0), top[0] + Vector2(3.0, 2.0), Color("#e0f2fe"), 1.5)

	if draw_debris_mark:
		draw_line(top_center + Vector2(-9.0, -5.0), top_center + Vector2(9.0, 5.0), Color("#fed7aa"), 2.0)
		draw_line(top_center + Vector2(9.0, -5.0), top_center + Vector2(-9.0, 5.0), Color("#fed7aa"), 2.0)

	var outline := top.duplicate()
	outline.append(top[0])
	var border_col := Color("#fbbf24") if is_hovered else base_border
	var border_w := 2.4 if (is_hovered or force_thick_border) else 1.0
	draw_polyline(outline, border_col, border_w, false)


func _draw_crate_block(
	center: Vector2,
	base_lift: float,
	top_lift: float,
	is_pallet_stack: bool,
	highlight_border: bool,
	border_color: Color,
	move_tint: float = 0.0,
	alpha: float = 1.0,
	tint: Color = Color.WHITE
) -> void:
	var h := maxf(4.0, top_lift - base_lift)
	var top_center := center - Vector2(0.0, top_lift)
	var inset := 2.2
	var top := IMath.get_diamond_points(top_center, inset)
	var drop := Vector2(0.0, h)
	var b0 := top[0] + drop
	var b1 := top[1] + drop
	var b2 := top[2] + drop
	var b3 := top[3] + drop

	var top_col: Color
	var left_col: Color
	var right_col: Color
	var seam_col: Color
	var dark_col := Color("#2a1506")

	if is_pallet_stack:
		# Warm oak/amber stacked wooden pallets
		top_col = Color("#d98a2b")
		left_col = Color("#a8621c")
		right_col = Color("#7a4312")
		seam_col = Color("#592e0a")
	else:
		# Industrial wooden/slate supply crate for natural map '^' tiles
		top_col = Color("#9b744c")
		left_col = Color("#735334")
		right_col = Color("#523a23")
		seam_col = Color("#3a2716")

	if move_tint > 0.0:
		top_col = top_col.lerp(unit_accent_color, move_tint)

	top_col = Color(top_col.r * tint.r, top_col.g * tint.g, top_col.b * tint.b, alpha)
	left_col = Color(left_col.r * tint.r, left_col.g * tint.g, left_col.b * tint.b, alpha)
	right_col = Color(right_col.r * tint.r, right_col.g * tint.g, right_col.b * tint.b, alpha)
	seam_col = Color(seam_col.r, seam_col.g, seam_col.b, alpha)
	dark_col = Color(dark_col.r, dark_col.g, dark_col.b, alpha)

	var left_face := PackedVector2Array([top[3], top[2], b2, b3])
	var right_face := PackedVector2Array([top[2], top[1], b1, b2])
	draw_colored_polygon(left_face, left_col)
	draw_colored_polygon(right_face, right_col)
	draw_colored_polygon(top, top_col)

	# Top plank seams (parallel along the NW->SE diagonal)
	for i in range(1, 4):
		var t := float(i) / 4.0
		var p_start := top[0].lerp(top[3], t)
		var p_end := top[1].lerp(top[2], t)
		draw_line(p_start, p_end, seam_col, 1.0)
	# Subtle light bevel highlight along upper-left & upper-right top edges
	var hl := Color(1.0, 0.93, 0.72, 0.35 * alpha)
	draw_line(top[3], top[0], hl, 1.2)
	draw_line(top[0], top[1], hl, 1.2)

	if is_pallet_stack:
		# Horizontal mid-seam separating the 2 stacked wooden pallets
		var mid_l := top[3].lerp(b3, 0.5)
		var mid_c := top[2].lerp(b2, 0.5)
		var mid_r := top[1].lerp(b1, 0.5)
		draw_line(mid_l, mid_c, dark_col, 1.5)
		draw_line(mid_c, mid_r, dark_col, 1.5)

		# Dark recessed forklift slot cutouts on BOTH pallet tiers (left & right faces)
		for tier in range(2):
			var y0 := 0.18 + float(tier) * 0.50
			var y1 := 0.42 + float(tier) * 0.50
			for s_pair in [[0.14, 0.40], [0.58, 0.84]]:
				var s0 := float(s_pair[0])
				var s1 := float(s_pair[1])
				var lt0 := top[3].lerp(top[2], s0)
				var lt1 := top[3].lerp(top[2], s1)
				var slot_l := PackedVector2Array([
					lt0 + drop * y0,
					lt1 + drop * y0,
					lt1 + drop * y1,
					lt0 + drop * y1,
				])
				draw_colored_polygon(slot_l, dark_col)

				var rt0 := top[2].lerp(top[1], s0)
				var rt1 := top[2].lerp(top[1], s1)
				var slot_r := PackedVector2Array([
					rt0 + drop * y0,
					rt1 + drop * y0,
					rt1 + drop * y1,
					rt0 + drop * y1,
				])
				draw_colored_polygon(slot_r, dark_col)
	else:
		# Diagonal X cross-brace framing on both vertical sides of natural crate
		draw_line(top[3], b2, seam_col, 1.2)
		draw_line(top[2], b3, seam_col, 1.2)
		draw_line(top[2], b1, seam_col, 1.2)
		draw_line(top[1], b2, seam_col, 1.2)
		# Inner top border frame
		var inner_top := IMath.get_diamond_points(top_center, inset + 5.0)
		var inner_loop := inner_top.duplicate()
		inner_loop.append(inner_top[0])
		draw_polyline(inner_loop, seam_col, 1.0, false)

	# Crisp vertical & bottom edges
	draw_line(top[3], b3, dark_col, 1.2)
	draw_line(top[2], b2, dark_col, 1.2)
	draw_line(top[1], b1, dark_col, 1.2)
	draw_line(b3, b2, dark_col, 1.2)
	draw_line(b2, b1, dark_col, 1.2)

	var outline := top.duplicate()
	outline.append(top[0])
	var outline_col := border_color if highlight_border else dark_col
	outline_col = Color(outline_col.r, outline_col.g, outline_col.b, alpha if not highlight_border else maxf(alpha, 0.9))
	draw_polyline(outline, outline_col, 2.2 if highlight_border else 1.2, false)


func _draw_cart_barricade(p_a: Vector2, p_b: Vector2, rotation: int, modulate_col: Color) -> void:
	var mid := (p_a + p_b) * 0.5
	# Grounded contact shadow bar connecting both tiles
	var perp := Vector2(-(p_b.y - p_a.y), p_b.x - p_a.x).normalized() * 11.0
	var dir := (p_b - p_a).normalized() * 14.0
	var shadow := PackedVector2Array([
		p_a - dir + perp,
		p_b + dir + perp,
		p_b + dir - perp,
		p_a - dir - perp,
	])
	draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.38 * modulate_col.a))

	var path := "res://assets/sprites/def_barricade.png"
	var tex := _get_texture(path) if (rotation % 2 == 0) else _get_flipped_texture(path)
	if tex != null:
		# 60x42 art at 1.6x scale = 96x67.2; midpoint pixel (30, 30) maps to (48, 48)
		var rect := Rect2(mid + Vector2(-48.0, -48.0), Vector2(96.0, 67.2))
		draw_texture_rect(tex, rect, false, modulate_col)
	else:
		draw_line(p_a, p_b, Color("#94a3b8", modulate_col.a), 14.0)


func _draw_defense(top_center: Vector2, def_obj: DefenseRes, modulate_col: Color = Color.WHITE) -> void:
	var tex := _get_texture(def_obj.sprite_path)
	if tex != null:
		if def_obj.id == "oil_slick":
			# 30x30 flat iso puddle drawn at 1:1 square pixels (1.6x scale = 48x48)
			var rect := Rect2(top_center + Vector2(-24.0, -24.0), Vector2(48.0, 48.0))
			draw_texture_rect(tex, rect, false, modulate_col)
		else:
			var rect := Rect2(top_center + Vector2(-24.0, -40.0), Vector2(48.0, 48.0))
			draw_texture_rect(tex, rect, false, modulate_col)
	else:
		var fallback := Rect2(top_center + Vector2(-12.0, -18.0), Vector2(24.0, 20.0))
		draw_rect(fallback, def_obj.accent_color, true)


func _draw_unit(top_center: Vector2, unit: UnitRes, is_selected: bool) -> void:
	var shadow := IMath.get_diamond_points(top_center + Vector2(0.0, 2.0), 13.0)
	draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.45))

	if is_selected:
		var ring := IMath.get_diamond_points(top_center, 6.0)
		var ring_outline := ring.duplicate()
		ring_outline.append(ring[0])
		draw_polyline(ring_outline, Color("#fde047"), 2.4, false)

	var tex := _get_texture(unit.sprite_path)
	if tex != null:
		# 30x30 crisp pixel art at 1.6x scale = 48x48 (feet grounded at top_center)
		var sprite_rect := Rect2(top_center + Vector2(-24.0, -44.0), Vector2(48.0, 48.0))
		draw_texture_rect(tex, sprite_rect, false)
	else:
		var body := Rect2(top_center + Vector2(-12.0, -32.0), Vector2(24.0, 34.0))
		draw_rect(body, unit.accent_color, true)

	# Micro team HP bar above sprite
	var bar_w := 28.0
	var bar_pos := top_center + Vector2(-bar_w * 0.5, -49.0)
	draw_rect(Rect2(bar_pos, Vector2(bar_w, 4.0)), Color("#0f172a"), true)
	var bar_col := Color("#38bdf8") if unit.faction == "ally" else Color("#ef4444")
	draw_rect(Rect2(bar_pos + Vector2(1.0, 1.0), Vector2(bar_w - 2.0, 2.0)), bar_col, true)
