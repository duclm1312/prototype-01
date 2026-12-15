extends Node2D

## Milestone 1 Prep: 15x15 2.5D Tilted Hex Perimeter (WonMart Center) + Camera2D
## + Live Character Sheet Inspector.

const Formulas := preload("res://scripts/data/stat_formulas.gd")
const Roster := preload("res://scripts/data/starter_roster.gd")
const UnitRes := preload("res://scripts/data/unit_data.gd")

const COLS := 15
const ROWS := 15
const CENTER_CELL := Vector2i(7, 7)

const HEX_RADIUS := 42.0
const TILT_Y := 0.72
const SLAB_DEPTH := 10.0
const ELEVATED_EXTRA := 10.0
const WONMART_HEIGHT := 26.0
const SQRT3 := 1.7320508075688772

const INSPECTOR_WIDTH := 384.0
const INSPECTOR_MARGIN := 20.0

const DEFAULT_ZOOM := 0.76
const MIN_ZOOM := 0.50
const MAX_ZOOM := 1.50
const PAN_SPEED := 520.0

var grid_origin := Vector2.ZERO
var hovered_cell := Vector2i(-1, -1)
var unit_cell := Vector2i(7, 9) # South entrance outside WonMart
var elevated_cells: Dictionary = {}

var squad: Array[UnitRes] = []
var selected_index := 0
var rng := RandomNumberGenerator.new()
var last_level_msg := "Click 'Test Level Up' to preview archetype growth + 1 random bonus."

var camera: Camera2D
var is_panning := false

var wonmart_label: Label
var status_label: Label
var legend_label: Label
var inspector_panel: PanelContainer
var unit_buttons: Array[Button] = []
var header_label: Label
var stats_label: Label
var derived_label: Label
var weights_label: Label
var trait_label: Label
var skills_label: Label
var gear_label: Label
var level_log_label: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#0b1120"))
	rng.randomize()
	_init_map_data()
	squad = Roster.create_starter_squad()
	_setup_camera()
	_setup_world_labels()
	_setup_ui()
	_update_layout()
	_center_camera_on_wonmart()
	_refresh_inspector()
	get_viewport().size_changed.connect(_update_layout)
	queue_redraw()


func _init_map_data() -> void:
	elevated_cells.clear()
	var raised := [
		Vector2i(5, 5),
		Vector2i(9, 5),
		Vector2i(4, 7),
		Vector2i(10, 7),
		Vector2i(5, 9),
		Vector2i(9, 9),
		Vector2i(7, 3),
		Vector2i(7, 11),
	]
	for cell in raised:
		elevated_cells[cell] = 1


func _setup_camera() -> void:
	camera = Camera2D.new()
	camera.enabled = true
	camera.zoom = Vector2(DEFAULT_ZOOM, DEFAULT_ZOOM)
	add_child(camera)


func _setup_world_labels() -> void:
	wonmart_label = Label.new()
	wonmart_label.text = "WONMART"
	wonmart_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wonmart_label.size = Vector2(120.0, 28.0)
	wonmart_label.position = _offset_to_screen(CENTER_CELL) + Vector2(-60.0, -WONMART_HEIGHT - 13.0)
	wonmart_label.add_theme_font_size_override("font_size", 16)
	wonmart_label.add_theme_color_override("font_color", Color("#ecfeff"))
	wonmart_label.add_theme_color_override("font_outline_color", Color("#083344"))
	wonmart_label.add_theme_constant_override("outline_size", 4)
	wonmart_label.z_index = 10
	wonmart_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wonmart_label)


func _get_active_unit() -> UnitRes:
	if squad.is_empty():
		return null
	return squad[clampi(selected_index, 0, squad.size() - 1)]


func _setup_ui() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)

	status_label = Label.new()
	status_label.position = Vector2(24, 18)
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(status_label)

	legend_label = Label.new()
	legend_label.text = "Drag RMB/MMB or WASD: Pan  |  Wheel: Zoom  |  Space: Recenter  |  Highlight = Max Move (1 AP/hex)  |  Amber = +1 Elev (2 AP)"
	legend_label.add_theme_font_size_override("font_size", 12)
	legend_label.add_theme_color_override("font_color", Color("#94a3b8"))
	legend_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(legend_label)

	inspector_panel = PanelContainer.new()
	inspector_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#111827")
	style.border_color = Color("#334155")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(14)
	inspector_panel.add_theme_stylebox_override("panel", style)
	hud.add_child(inspector_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 8)
	root_vbox.mouse_filter = Control.MOUSE_FILTER_STOP
	inspector_panel.add_child(root_vbox)

	# Unit selector row
	var selector_row := HBoxContainer.new()
	selector_row.add_theme_constant_override("separation", 6)
	root_vbox.add_child(selector_row)

	unit_buttons.clear()
	for i in range(squad.size()):
		var btn := Button.new()
		btn.text = "[%d] %s" % [i + 1, squad[i].display_name]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.pressed.connect(_on_select_unit.bind(i))
		selector_row.add_child(btn)
		unit_buttons.append(btn)

	root_vbox.add_child(HSeparator.new())

	header_label = _make_info_label(15, Color("#f8fafc"))
	root_vbox.add_child(header_label)

	stats_label = _make_info_label(13, Color("#cbd5e1"))
	root_vbox.add_child(stats_label)

	derived_label = _make_info_label(13, Color("#38bdf8"))
	root_vbox.add_child(derived_label)

	weights_label = _make_info_label(12, Color("#94a3b8"))
	root_vbox.add_child(weights_label)

	root_vbox.add_child(HSeparator.new())

	trait_label = _make_info_label(12, Color("#fde68a"))
	root_vbox.add_child(trait_label)

	skills_label = _make_info_label(12, Color("#cbd5e1"))
	root_vbox.add_child(skills_label)

	gear_label = _make_info_label(12, Color("#94a3b8"))
	root_vbox.add_child(gear_label)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_child(spacer)

	level_log_label = _make_info_label(12, Color("#4ade80"))
	root_vbox.add_child(level_log_label)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(action_row)

	var level_btn := Button.new()
	level_btn.text = "Test Level Up (+1 Lv)"
	level_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	level_btn.pressed.connect(_on_test_level_up)
	action_row.add_child(level_btn)

	var center_btn := Button.new()
	center_btn.text = "Center"
	center_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	center_btn.pressed.connect(_center_camera_on_wonmart)
	action_row.add_child(center_btn)

	var reset_btn := Button.new()
	reset_btn.text = "Reset"
	reset_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	reset_btn.pressed.connect(_on_reset_roster)
	action_row.add_child(reset_btn)


func _make_info_label(font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lbl


func _update_layout() -> void:
	var vp_size := get_viewport_rect().size

	if legend_label != null:
		legend_label.position = Vector2(24.0, vp_size.y - 30.0)

	if inspector_panel != null:
		inspector_panel.position = Vector2(vp_size.x - INSPECTOR_WIDTH - INSPECTOR_MARGIN, 16.0)
		inspector_panel.size = Vector2(INSPECTOR_WIDTH, vp_size.y - 32.0)

	queue_redraw()


func _center_camera_on_wonmart() -> void:
	if camera == null:
		return
	camera.zoom = Vector2(DEFAULT_ZOOM, DEFAULT_ZOOM)
	var wonmart_pos := _offset_to_screen(CENTER_CELL)
	var inspector_offset_x := (INSPECTOR_WIDTH + INSPECTOR_MARGIN) * 0.5 / camera.zoom.x
	camera.position = wonmart_pos + Vector2(inspector_offset_x, 0.0)
	_clamp_camera()


func _clamp_camera() -> void:
	if camera == null:
		return
	var top_left := _offset_to_screen(Vector2i(0, 0))
	var bottom_right := _offset_to_screen(Vector2i(COLS - 1, ROWS - 1))
	var inspector_pad := (INSPECTOR_WIDTH + INSPECTOR_MARGIN) / camera.zoom.x
	camera.position.x = clampf(camera.position.x, top_left.x - 160.0, bottom_right.x + inspector_pad + 160.0)
	camera.position.y = clampf(camera.position.y, top_left.y - 160.0, bottom_right.y + 160.0)


func _process(delta: float) -> void:
	if camera == null:
		return
	var pan_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		pan_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		pan_dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		pan_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		pan_dir.y += 1.0

	if pan_dir != Vector2.ZERO:
		camera.position += pan_dir.normalized() * (PAN_SPEED / camera.zoom.x) * delta
		_clamp_camera()


func _input(event: InputEvent) -> void:
	# Always clear panning if the mouse button is released anywhere (even over UI).
	if is_panning and event is InputEventMouseButton and not event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
			is_panning = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_center_camera_on_wonmart()
			return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
			is_panning = event.pressed
			return
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_adjust_zoom(1.1)
			return
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_adjust_zoom(1.0 / 1.1)
			return
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var cell := _screen_to_offset(get_local_mouse_position())
			if is_walkable_cell(cell):
				unit_cell = cell
				_update_status_text()
				queue_redraw()
			return

	if event is InputEventMouseMotion:
		if is_panning and camera != null:
			camera.position -= event.relative / camera.zoom.x
			_clamp_camera()
		var cell := _screen_to_offset(get_local_mouse_position())
		if cell != hovered_cell:
			hovered_cell = cell
			_update_status_text()
			queue_redraw()


func _adjust_zoom(factor: float) -> void:
	if camera == null:
		return
	var next_zoom := clampf(camera.zoom.x * factor, MIN_ZOOM, MAX_ZOOM)
	camera.zoom = Vector2(next_zoom, next_zoom)
	_clamp_camera()


func _on_select_unit(idx: int) -> void:
	selected_index = idx
	last_level_msg = "Inspecting %s. Click 'Test Level Up' to preview growth." % _get_active_unit().display_name
	_refresh_inspector()
	queue_redraw()


func _on_test_level_up() -> void:
	var unit := _get_active_unit()
	if unit == null:
		return
	var gains := unit.apply_level_up(rng)
	var parts: Array[String] = []
	for key in ["hp", "atk", "def", "spd", "dex"]:
		var val := int(gains.get(key, 0))
		if val > 0:
			parts.append("+%d %s" % [val, key.to_upper()])
	var bonus_stat := String(gains.get("bonus_stat", "")).to_upper()
	last_level_msg = "%s reached Lv %d! Gains: %s (Bonus roll: %s)" % [
		unit.display_name,
		unit.level,
		", ".join(parts),
		bonus_stat,
	]
	_refresh_inspector()
	queue_redraw()


func _on_reset_roster() -> void:
	squad = Roster.create_starter_squad()
	selected_index = clampi(selected_index, 0, squad.size() - 1)
	last_level_msg = "Roster reset to Level 1 defaults."
	_refresh_inspector()
	queue_redraw()


func _refresh_inspector() -> void:
	var unit := _get_active_unit()
	if unit == null:
		return

	for i in range(unit_buttons.size()):
		unit_buttons[i].disabled = (i == selected_index)

	header_label.text = "%s  —  %s\nArchetype: %s  |  Lv %d  |  Bond %d" % [
		unit.display_name,
		unit.role,
		unit.archetype,
		unit.level,
		unit.bond_rank,
	]

	stats_label.text = "CORE STATS:  HP %d  |  ATK %d  |  DEF %d  |  SPD %d  |  DEX %d" % [
		unit.max_hp,
		unit.atk,
		unit.def_stat,
		unit.spd,
		unit.dex,
	]

	var max_ap := unit.get_max_ap()
	var next_spd := Formulas.get_next_ap_spd_threshold(unit.spd)
	var ap_hint := "(Base Cap)" if next_spd < 0 else "(+1 at SPD %d)" % next_spd
	var crit_pct := unit.get_crit_chance() * 100.0
	var dodge_pct := unit.get_dodge_chance() * 100.0
	derived_label.text = (
		"DERIVED:\n  AP: %d %s\n  Crit: %.1f%%   |   Dodge: %.1f%%   |   PWR: %d"
		% [max_ap, ap_hint, crit_pct, dodge_pct, unit.get_pwr()]
	)

	var w := unit.pwr_weights
	weights_label.text = (
		"PWR Weights: HP %.0f%% | ATK %.0f%% | DEF %.0f%% | SPD %.0f%% | DEX %.0f%%"
		% [
			float(w.get("hp", 0.0)) * 100.0,
			float(w.get("atk", 0.0)) * 100.0,
			float(w.get("def", 0.0)) * 100.0,
			float(w.get("spd", 0.0)) * 100.0,
			float(w.get("dex", 0.0)) * 100.0,
		]
	)

	trait_label.text = "TRAIT — %s: %s" % [unit.trait_name, unit.trait_desc]

	var skill_lines: Array[String] = ["SKILLS:"]
	for skill in unit.skills:
		var tags: Array[String] = ["%d AP" % skill.ap_cost, "Rng %d-%d" % [skill.min_range, skill.max_range]]
		if skill.power > 0:
			tags.append("Pwr +%d" % skill.power)
		if skill.pen > 0:
			tags.append("%d PEN" % skill.pen)
		if skill.shield_base > 0 or skill.shield_def_ratio > 0.0:
			var sh := Formulas.calc_shield(unit.def_stat, skill.shield_base, skill.shield_def_ratio)
			tags.append("Shield %d" % sh)
		if skill.knockback > 0:
			tags.append("KB %d" % skill.knockback)
		if skill.spd_delta != 0:
			tags.append("%+d SPD" % skill.spd_delta)
		if skill.ap_delta != 0:
			tags.append("%+d AP" % skill.ap_delta)
		skill_lines.append("• %s [%s]\n  %s" % [skill.display_name, ", ".join(tags), skill.description])
	skills_label.text = "\n".join(skill_lines)

	gear_label.text = "GEAR: %s  |  %s  |  %s" % [unit.weapon_slot, unit.armor_slot, unit.gadget_slot]
	level_log_label.text = last_level_msg
	_update_status_text()


# --- Map Landmark Helpers ---

func is_wonmart_cell(cell: Vector2i) -> bool:
	return _is_inside_grid(cell) and _hex_distance(cell, CENTER_CELL) <= 1


func is_spawn_edge(cell: Vector2i) -> bool:
	return cell.x == 0 or cell.x == COLS - 1 or cell.y == 0 or cell.y == ROWS - 1


func get_cell_elevation(cell: Vector2i) -> int:
	return int(elevated_cells.get(cell, 0))


func is_walkable_cell(cell: Vector2i) -> bool:
	return _is_inside_grid(cell) and not is_wonmart_cell(cell)


# --- Hex Coordinate Helpers (Odd-R Offset <-> Axial) ---

func _offset_to_axial(cell: Vector2i) -> Vector2i:
	var q := cell.x - ((cell.y - (cell.y & 1)) >> 1)
	return Vector2i(q, cell.y)


func _axial_to_offset(axial: Vector2i) -> Vector2i:
	var col := axial.x + ((axial.y - (axial.y & 1)) >> 1)
	return Vector2i(col, axial.y)


func _hex_distance(a_offset: Vector2i, b_offset: Vector2i) -> int:
	var a := _offset_to_axial(a_offset)
	var b := _offset_to_axial(b_offset)
	var dq := a.x - b.x
	var dr := a.y - b.y
	return (absi(dq) + absi(dq + dr) + absi(dr)) >> 1


func _offset_to_screen(cell: Vector2i) -> Vector2:
	var axial := _offset_to_axial(cell)
	var px := HEX_RADIUS * (SQRT3 * float(axial.x) + SQRT3 * 0.5 * float(axial.y))
	var py := HEX_RADIUS * (1.5 * float(axial.y)) * TILT_Y
	return grid_origin + Vector2(px, py)


func _screen_to_offset(pos: Vector2) -> Vector2i:
	var rel := pos - grid_origin
	var ux := rel.x
	var uy := rel.y / TILT_Y

	var fq := (SQRT3 / 3.0 * ux - (1.0 / 3.0) * uy) / HEX_RADIUS
	var fr := ((2.0 / 3.0) * uy) / HEX_RADIUS
	var fs := -fq - fr

	var rq := roundi(fq)
	var rr := roundi(fr)
	var rs := roundi(fs)

	var dq := absf(float(rq) - fq)
	var dr := absf(float(rr) - fr)
	var ds := absf(float(rs) - fs)

	if dq > dr and dq > ds:
		rq = -rr - rs
	elif dr > ds:
		rr = -rq - rs

	return _axial_to_offset(Vector2i(rq, rr))


func _is_inside_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < COLS and cell.y >= 0 and cell.y < ROWS


func _get_hex_points(center: Vector2, radius: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(6)
	for i in range(6):
		var angle := deg_to_rad(60.0 * float(i) - 30.0)
		pts[i] = center + Vector2(cos(angle) * radius, sin(angle) * radius * TILT_Y)
	return pts


func _update_status_text() -> void:
	var unit := _get_active_unit()
	var unit_name := unit.display_name if unit != null else "Unit"
	var ap_range := unit.get_max_ap() if unit != null else 4
	var hover_str := "-"
	if _is_inside_grid(hovered_cell):
		var dist := _hex_distance(unit_cell, hovered_cell)
		var tag := ""
		if is_wonmart_cell(hovered_cell):
			tag = " [WonMart]"
		elif get_cell_elevation(hovered_cell) > 0:
			tag = " [Elev +1]"
		elif is_spawn_edge(hovered_cell):
			tag = " [Spawn]"
		hover_str = "(%d, %d) dist=%d%s" % [hovered_cell.x, hovered_cell.y, dist, tag]
	status_label.text = (
		"WONMART PERIMETER (%dx%d)  |  %s (Move: %d hex / %d AP) at (%d, %d)  |  Hover: %s"
		% [COLS, ROWS, unit_name, ap_range, ap_range, unit_cell.x, unit_cell.y, hover_str]
	)


func _draw() -> void:
	var active := _get_active_unit()
	var move_range := active.get_max_ap() if active != null else 4
	var unit_color := active.accent_color if active != null else Color("#38bdf8")

	# Draw back-to-front (row 0 -> ROWS - 1) for natural 2.5D overlap
	for row in range(ROWS):
		for col in range(COLS):
			var cell := Vector2i(col, row)
			var center := _offset_to_screen(cell)
			var dist := _hex_distance(unit_cell, cell)
			var center_dist := _hex_distance(cell, CENTER_CELL)
			var elev := get_cell_elevation(cell)

			var top_color := Color("#1e293b") if (col + row) % 2 == 0 else Color("#243247")
			var lift := 0.0
			var border_override := Color("#334155")

			if is_wonmart_cell(cell):
				top_color = Color("#0e7490") if cell == CENTER_CELL else Color("#155e75")
				lift = WONMART_HEIGHT
				border_override = Color("#22d3ee")
			elif is_spawn_edge(cell):
				top_color = Color("#3f1a28")
			elif center_dist <= 3:
				top_color = Color("#1a3142") if (col + row) % 2 == 0 else Color("#1f3a4f")

			if elev > 0:
				top_color = Color("#475569").lerp(Color("#d97706"), 0.25)
				lift = float(elev) * ELEVATED_EXTRA
				border_override = Color("#f59e0b")

			if is_walkable_cell(cell) and dist > 0 and dist <= move_range:
				top_color = top_color.lerp(unit_color, 0.26)

			_draw_hex_tile(center, top_color, lift, border_override, cell == hovered_cell)

		if unit_cell.y == row:
			var unit_lift := float(get_cell_elevation(unit_cell)) * ELEVATED_EXTRA
			_draw_unit(_offset_to_screen(unit_cell) - Vector2(0.0, unit_lift), unit_color)


func _draw_hex_tile(
	center: Vector2,
	top_color: Color,
	lift: float,
	base_border: Color,
	is_hovered: bool
) -> void:
	var r := HEX_RADIUS - 1.5
	var top_center := center - Vector2(0.0, lift)
	var top := _get_hex_points(top_center, r)
	var depth := Vector2(0.0, SLAB_DEPTH + lift)

	var left_side := PackedVector2Array([top[2], top[3], top[3] + depth, top[2] + depth])
	var right_side := PackedVector2Array([top[1], top[2], top[2] + depth, top[1] + depth])
	draw_colored_polygon(left_side, top_color.darkened(0.32))
	draw_colored_polygon(right_side, top_color.darkened(0.48))

	draw_colored_polygon(top, top_color)

	var outline := top.duplicate()
	outline.append(top[0])
	var border_col := Color("#fbbf24") if is_hovered else base_border
	var border_w := 2.5 if is_hovered else 1.2
	draw_polyline(outline, border_col, border_w, false)


func _draw_unit(center: Vector2, unit_color: Color) -> void:
	var shadow := _get_hex_points(center + Vector2(0.0, 2.0), HEX_RADIUS * 0.40)
	draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.45))

	var body := Rect2(center + Vector2(-13.0, -34.0), Vector2(26.0, 36.0))
	draw_rect(body, unit_color, true)
	draw_rect(Rect2(center + Vector2(-9.0, -28.0), Vector2(18.0, 8.0)), unit_color.lightened(0.65), true)
	draw_rect(body, Color("#f0f9ff"), false, 2.0)
