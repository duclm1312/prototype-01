extends Node2D

## Milestone 0.5: 2.5D Tilted Pointy-Top Hex Grid Test
## Verifies tabletop hex feel, accurate mouse-to-hex picking, and hex distance.

const COLS := 8
const ROWS := 8
const HEX_RADIUS := 44.0
const TILT_Y := 0.72
const SLAB_DEPTH := 10.0
const MOVE_RANGE := 2
const SQRT3 := 1.7320508075688772

var grid_origin := Vector2.ZERO
var hovered_cell := Vector2i(-1, -1) # offset (col, row)
var unit_cell := Vector2i(3, 6)      # offset (col, row)

var status_label: Label


func _ready() -> void:
	_setup_ui()
	_update_layout()
	get_viewport().size_changed.connect(_update_layout)
	queue_redraw()


func _setup_ui() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)

	status_label = Label.new()
	status_label.position = Vector2(24, 18)
	status_label.add_theme_font_size_override("font_size", 18)
	status_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	hud.add_child(status_label)
	_update_status_text()


func _update_layout() -> void:
	var vp_size := get_viewport_rect().size
	var hex_w := SQRT3 * HEX_RADIUS
	var board_w := (float(COLS) + 0.5) * hex_w
	var board_h := float(ROWS - 1) * (1.5 * HEX_RADIUS * TILT_Y) + (2.0 * HEX_RADIUS * TILT_Y) + SLAB_DEPTH

	# grid_origin is the center of cell (0, 0)
	grid_origin = Vector2(
		floor((vp_size.x - board_w) * 0.5 + hex_w * 0.5),
		floor((vp_size.y - board_h) * 0.5 + HEX_RADIUS * TILT_Y + 24.0)
	)
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var cell := _screen_to_offset(get_local_mouse_position())
		if cell != hovered_cell:
			hovered_cell = cell
			_update_status_text()
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := _screen_to_offset(get_local_mouse_position())
		if _is_inside_grid(cell):
			unit_cell = cell
			_update_status_text()
			queue_redraw()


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
	var hover_str := "-"
	if _is_inside_grid(hovered_cell):
		var dist := _hex_distance(unit_cell, hovered_cell)
		hover_str = "(%d, %d)  dist=%d" % [hovered_cell.x, hovered_cell.y, dist]
	status_label.text = (
		"PROTOTYPE 01  |  2.5D Tilted Hex Test (%dx%d)  |  Unit: (%d, %d)  |  Hover: %s  |  Click any hex to move"
		% [COLS, ROWS, unit_cell.x, unit_cell.y, hover_str]
	)


func _draw() -> void:
	var vp_size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp_size), Color("#0b1120"), true)

	# Draw back-to-front (row 0 -> ROWS - 1) for natural 2.5D overlap
	for row in range(ROWS):
		for col in range(COLS):
			var cell := Vector2i(col, row)
			var center := _offset_to_screen(cell)
			var dist := _hex_distance(unit_cell, cell)

			var top_color := Color("#1e293b") if (col + row) % 2 == 0 else Color("#243247")
			if row == 0:
				# Alien / Rogue Bot spawn edge
				top_color = Color("#451a2b")
			elif row == ROWS - 1:
				# Mega-Mart shutter / perimeter gate
				top_color = Color("#134e4a")

			if dist > 0 and dist <= MOVE_RANGE:
				top_color = top_color.lerp(Color("#38bdf8"), 0.22)

			_draw_hex_tile(center, top_color, cell == hovered_cell)

		# Draw unit standee on its row so front tiles naturally stay in front
		if unit_cell.y == row:
			_draw_unit(_offset_to_screen(unit_cell))


func _draw_hex_tile(center: Vector2, top_color: Color, is_hovered: bool) -> void:
	var r := HEX_RADIUS - 1.5
	var top := _get_hex_points(center, r)
	var depth := Vector2(0.0, SLAB_DEPTH)

	# Visible front-left and front-right 2.5D slab sides
	var left_side := PackedVector2Array([top[2], top[3], top[3] + depth, top[2] + depth])
	var right_side := PackedVector2Array([top[1], top[2], top[2] + depth, top[1] + depth])
	draw_colored_polygon(left_side, top_color.darkened(0.32))
	draw_colored_polygon(right_side, top_color.darkened(0.48))

	# Top face
	draw_colored_polygon(top, top_color)

	# Crisp outline
	var outline := top.duplicate()
	outline.append(top[0])
	var border_col := Color("#fbbf24") if is_hovered else Color("#334155")
	var border_w := 2.5 if is_hovered else 1.2
	draw_polyline(outline, border_col, border_w, false)


func _draw_unit(center: Vector2) -> void:
	# Ground shadow
	var shadow := _get_hex_points(center + Vector2(0.0, 2.0), HEX_RADIUS * 0.42)
	draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.45))

	# Simple 2.5D upright standee placeholder (later: pixel-art character sprite)
	var body := Rect2(center + Vector2(-13.0, -34.0), Vector2(26.0, 36.0))
	draw_rect(body, Color("#38bdf8"), true)
	draw_rect(Rect2(center + Vector2(-9.0, -28.0), Vector2(18.0, 8.0)), Color("#e0f2fe"), true) # visor
	draw_rect(body, Color("#f0f9ff"), false, 2.0)
