class_name MapInspector
extends VBoxContainer

## Right-panel tab for toggling WonMart's 6 unlockable sectors,
## switching into Clear Debris cleanup mode, and inspecting hovered tiles.

signal preset_selected(ids: Array)
signal sector_toggled(sector_id: int)
signal mode_toggled
signal clear_debris_requested
signal reset_map_requested
signal frame_camera_requested

const MapData := preload("res://scripts/data/wonmart_map_data.gd")

var mode_btn: Button
var sector_buttons: Dictionary = {}
var map_info_label: Label
var map_log_label: Label


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 8)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_controls()


func _build_controls() -> void:
	var preset_row := HBoxContainer.new()
	preset_row.add_theme_constant_override("separation", 6)
	add_child(preset_row)

	var p_day1 := _make_button("Day 1 (S1)")
	p_day1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_day1.pressed.connect(func() -> void: preset_selected.emit([1]))
	preset_row.add_child(p_day1)

	var p_mid := _make_button("Mid (S1-3)")
	p_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_mid.pressed.connect(func() -> void: preset_selected.emit([1, 2, 3]))
	preset_row.add_child(p_mid)

	var p_all := _make_button("All 6")
	p_all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_all.pressed.connect(func() -> void: preset_selected.emit([1, 2, 3, 4, 5, 6]))
	preset_row.add_child(p_all)

	var tool_row := HBoxContainer.new()
	tool_row.add_theme_constant_override("separation", 6)
	add_child(tool_row)

	mode_btn = _make_button("Mode: Move Unit")
	mode_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_btn.pressed.connect(func() -> void: mode_toggled.emit())
	tool_row.add_child(mode_btn)

	var clear_all_btn := _make_button("Clear Debris")
	clear_all_btn.pressed.connect(func() -> void: clear_debris_requested.emit())
	tool_row.add_child(clear_all_btn)

	var reset_map_btn := _make_button("Reset")
	reset_map_btn.pressed.connect(func() -> void: reset_map_requested.emit())
	tool_row.add_child(reset_map_btn)

	var sector_grid := GridContainer.new()
	sector_grid.columns = 2
	sector_grid.add_theme_constant_override("h_separation", 6)
	sector_grid.add_theme_constant_override("v_separation", 5)
	add_child(sector_grid)

	sector_buttons.clear()
	for sector_id in range(1, MapData.SECTORS.size() + 1):
		var meta: Dictionary = MapData.SECTORS[sector_id]
		var btn := _make_button(String(meta["short"]))
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func() -> void: sector_toggled.emit(sector_id))
		sector_grid.add_child(btn)
		sector_buttons[sector_id] = btn

	add_child(HSeparator.new())

	map_info_label = _make_info_label(12, Color("#cbd5e1"))
	add_child(map_info_label)

	var map_spacer := Control.new()
	map_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(map_spacer)

	map_log_label = _make_info_label(12, Color("#4ade80"))
	add_child(map_log_label)

	var cam_btn := _make_button("Frame Unlocked Compound (Space)")
	cam_btn.pressed.connect(func() -> void: frame_camera_requested.emit())
	add_child(cam_btn)


func refresh(
	stats: Dictionary,
	unlocked_sectors: Dictionary,
	interaction_mode: String,
	hovered_tile: Dictionary,
	log_msg: String
) -> void:
	for sector_id in range(1, MapData.SECTORS.size() + 1):
		var is_on := bool(unlocked_sectors.get(sector_id, false))
		if sector_buttons.has(sector_id):
			var btn: Button = sector_buttons[sector_id]
			var short_name := String(MapData.SECTORS[sector_id]["short"])
			btn.text = "%s %s" % ["[ON]" if is_on else "[  ]", short_name]

	if mode_btn != null:
		mode_btn.text = "Mode: Clear Debris" if interaction_mode == "clear_debris" else "Mode: Move Unit"

	var hover_info := "Hover any tile to inspect sector, elevation, and unlock mission."
	if not hovered_tile.is_empty():
		var cell: Vector2i = hovered_tile["cell"]
		var sid := int(hovered_tile["sector_id"])
		var meta: Dictionary = MapData.SECTORS[sid]
		var status_tag := "UNLOCKED" if bool(unlocked_sectors.get(sid, false)) else "LOCKED"
		var debris_tag := " | BLOCKED BY DEBRIS" if bool(hovered_tile["has_debris"]) else ""
		hover_info = (
			"HOVER (%d, %d) — %s [%s]\nUnlock: %s\nTerrain: %s (Elev +%d)%s"
			% [
				cell.x,
				cell.y,
				String(meta["name"]),
				status_tag,
				String(meta["unlock_method"]),
				MapData.get_terrain_label(String(hovered_tile["terrain"])),
				int(hovered_tile["elevation"]),
				debris_tag,
			]
		)

	if map_info_label != null:
		map_info_label.text = (
			"COMPOUND: %dx%d (%d tiles)\nUnlocked: %d/%d sectors | Walkable: %d | Debris left: %d\n\n%s"
			% [
				int(stats.get("cols", 0)),
				int(stats.get("rows", 0)),
				int(stats.get("total_tiles", 0)),
				int(stats.get("unlocked_sectors_count", 0)),
				int(stats.get("total_sectors", 0)),
				int(stats.get("walkable_count", 0)),
				int(stats.get("debris_count", 0)),
				hover_info,
			]
		)

	if map_log_label != null:
		map_log_label.text = log_msg


func _make_button(label_text: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	return btn


func _make_info_label(font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lbl
