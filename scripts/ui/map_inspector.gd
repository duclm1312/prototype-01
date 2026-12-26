class_name MapInspector
extends VBoxContainer

## Right-panel tab for toggling WonMart's 6 unlockable sectors,
## switching into Clear Debris / Defense placement modes, toggling the
## Day 1 test wave, and inspecting hovered tiles/units/defenses.

signal preset_selected(ids: Array)
signal sector_toggled(sector_id: int)
signal mode_toggled
signal defense_tool_selected(defense_id: String)
signal rotate_defense_requested
signal wave_toggle_requested
signal clear_debris_requested
signal reset_map_requested
signal frame_camera_requested

const MapData := preload("res://scripts/data/wonmart_map_data.gd")
const UnitRes := preload("res://scripts/data/unit_data.gd")
const DefenseRes := preload("res://scripts/data/defense_data.gd")

var mode_btn: Button
var wave_btn: Button
var rotate_btn: Button
var defense_buttons: Dictionary = {}
var sector_buttons: Dictionary = {}
var map_info_label: Label
var map_log_label: Label


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 7)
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
	sector_grid.add_theme_constant_override("v_separation", 4)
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

	var def_label := _make_info_label(11, Color("#94a3b8"))
	def_label.text = "ACT 1 DEFENSES & TEST WAVE:"
	add_child(def_label)

	var def_row := HBoxContainer.new()
	def_row.add_theme_constant_override("separation", 5)
	add_child(def_row)

	defense_buttons.clear()
	var catalog := DefenseRes.create_act1_catalog()
	for def_id in ["cart_barricade", "oil_slick", "stacked_pallets"]:
		var def_obj: DefenseRes = catalog[def_id]
		var btn := _make_button(def_obj.short_name)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func() -> void: defense_tool_selected.emit(def_id))
		def_row.add_child(btn)
		defense_buttons[def_id] = btn

	wave_btn = _make_button("Spawn Wave")
	wave_btn.pressed.connect(func() -> void: wave_toggle_requested.emit())
	def_row.add_child(wave_btn)

	rotate_btn = _make_button("Rotate 2x1 Cart: SE (+X) [R]")
	rotate_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rotate_btn.pressed.connect(func() -> void: rotate_defense_requested.emit())
	add_child(rotate_btn)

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
	log_msg: String,
	hovered_unit: UnitRes = null,
	hovered_defense: DefenseRes = null,
	wave_active: bool = false,
	placement_rotation: int = 0
) -> void:
	for sector_id in range(1, MapData.SECTORS.size() + 1):
		var is_on := bool(unlocked_sectors.get(sector_id, false))
		if sector_buttons.has(sector_id):
			var btn: Button = sector_buttons[sector_id]
			var short_name := String(MapData.SECTORS[sector_id]["short"])
			btn.text = "%s %s" % ["[ON]" if is_on else "[  ]", short_name]

	if mode_btn != null:
		if interaction_mode == "clear_debris":
			mode_btn.text = "Mode: Clear Debris"
		elif interaction_mode.begins_with("place_"):
			mode_btn.text = "Mode: Place Def"
		else:
			mode_btn.text = "Mode: Move Unit"

	var catalog := DefenseRes.create_act1_catalog()
	for def_id in defense_buttons.keys():
		var btn: Button = defense_buttons[def_id]
		var short_name := String(catalog[def_id].short_name)
		var active := (interaction_mode == "place_%s" % def_id)
		btn.text = "[%s]" % short_name if active else short_name

	if wave_btn != null:
		wave_btn.text = "Clear Wave" if wave_active else "Spawn Wave"

	if rotate_btn != null:
		var rot_label := "SE (+X)" if placement_rotation == 0 else "SW (+Y)"
		var cart_active := (interaction_mode == "place_cart_barricade")
		rotate_btn.text = (
			"[ACTIVE] Rotate 2x1 Cart: %s [R]" % rot_label
			if cart_active
			else "Rotate 2x1 Cart: %s [R]" % rot_label
		)

	var hover_info := "Hover any tile, unit, or defense to inspect."
	if not hovered_tile.is_empty():
		var cell: Vector2i = hovered_tile["cell"]
		var sid := int(hovered_tile["sector_id"])
		var meta: Dictionary = MapData.SECTORS[sid]
		var status_tag := "UNLOCKED" if bool(unlocked_sectors.get(sid, false)) else "LOCKED"
		var debris_tag := " | DEBRIS" if bool(hovered_tile["has_debris"]) else ""
		var lines: Array[String] = [
			"HOVER (%d, %d) — %s [%s]" % [cell.x, cell.y, String(meta["name"]), status_tag],
			"Terrain: %s (Elev +%d)%s" % [
				MapData.get_terrain_label(String(hovered_tile["terrain"])),
				int(hovered_tile["elevation"]),
				debris_tag,
			],
		]
		if hovered_defense != null:
			var size_tag := "2x1 " if hovered_defense.footprint_size == Vector2i(2, 1) else ""
			var def_tag := "Blocks Move" if hovered_defense.blocks_movement else ("Elev +%d" % hovered_defense.elevation_bonus if hovered_defense.elevation_bonus > 0 else "SPD %d" % hovered_defense.spd_penalty)
			lines.append("DEFENSE: %s%s (%s)" % [size_tag, hovered_defense.display_name, def_tag])
			if hovered_defense.elevation_bonus > 0:
				lines.append("  Effective Tile Elev: +%d" % (int(hovered_tile["elevation"]) + hovered_defense.elevation_bonus))
			lines.append("  %s" % hovered_defense.description)
		if hovered_unit != null:
			var team_tag := "ALLY" if hovered_unit.faction == "ally" else "ENEMY"
			lines.append("%s: %s (%s)" % [team_tag, hovered_unit.display_name, hovered_unit.role])
			lines.append(
				"  HP %d | ATK %d | DEF %d | SPD %d (%d AP) | PWR %d"
				% [
					hovered_unit.max_hp,
					hovered_unit.atk,
					hovered_unit.def_stat,
					hovered_unit.spd,
					hovered_unit.get_max_ap(),
					hovered_unit.get_pwr(),
				]
			)
		hover_info = "\n".join(lines)

	if map_info_label != null:
		map_info_label.text = (
			"COMPOUND: %dx%d | Sectors: %d/%d | Defs: %d | Enemies: %d\n%s"
			% [
				int(stats.get("cols", 0)),
				int(stats.get("rows", 0)),
				int(stats.get("unlocked_sectors_count", 0)),
				int(stats.get("total_sectors", 0)),
				int(stats.get("defense_count", 0)),
				int(stats.get("enemy_count", 0)),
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
