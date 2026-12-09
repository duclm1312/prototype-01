extends Node2D

## Milestone 0 starter scene: verifies Godot 4.7.2 setup with a minimal
## interactive 8x8 tactical grid representing the Mega-Mart perimeter.

const GRID_SIZE := 8
const TILE_SIZE := 64

var grid_origin := Vector2.ZERO
var hovered_cell := Vector2i(-1, -1)
var unit_cell := Vector2i(3, 6)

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
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	hud.add_child(status_label)
	_update_status_text()


func _update_layout() -> void:
	var vp_size := get_viewport_rect().size
	var board_px := float(GRID_SIZE * TILE_SIZE)
	grid_origin = Vector2(
		floor((vp_size.x - board_px) * 0.5),
		floor((vp_size.y - board_px) * 0.5) + 24.0
	)
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var cell := _screen_to_cell(get_local_mouse_position())
		if cell != hovered_cell:
			hovered_cell = cell
			_update_status_text()
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := _screen_to_cell(get_local_mouse_position())
		if _is_inside_grid(cell):
			unit_cell = cell
			_update_status_text()
			queue_redraw()


func _screen_to_cell(pos: Vector2) -> Vector2i:
	var rel := pos - grid_origin
	return Vector2i(
		floori(rel.x / float(TILE_SIZE)),
		floori(rel.y / float(TILE_SIZE))
	)


func _is_inside_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < GRID_SIZE and cell.y >= 0 and cell.y < GRID_SIZE


func _update_status_text() -> void:
	var hover_str := "-"
	if _is_inside_grid(hovered_cell):
		hover_str = "(%d, %d)" % [hovered_cell.x, hovered_cell.y]
	status_label.text = (
		"PROTOTYPE 01  |  8x8 Mega-Mart Perimeter Test  |  Unit: (%d, %d)  |  Hover: %s  |  Click any tile to move"
		% [unit_cell.x, unit_cell.y, hover_str]
	)


func _draw() -> void:
	var vp_size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp_size), Color("#0f172a"), true)

	# Draw 8x8 tactical grid
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var rect := Rect2(
				grid_origin + Vector2(x * TILE_SIZE, y * TILE_SIZE),
				Vector2(TILE_SIZE, TILE_SIZE)
			)

			var tile_color := Color("#1e293b") if (x + y) % 2 == 0 else Color("#243247")
			if y == 0:
				# Top edge: Alien / Rogue Bot spawn line
				tile_color = Color("#3b1d2a")
			elif y == GRID_SIZE - 1:
				# Bottom edge: Mega-Mart shutter / perimeter gate
				tile_color = Color("#163a45")

			draw_rect(rect, tile_color, true)
			draw_rect(rect, Color("#334155"), false, 1.0)

	# Draw test unit
	var unit_rect := Rect2(
		grid_origin + Vector2(unit_cell.x * TILE_SIZE + 12, unit_cell.y * TILE_SIZE + 12),
		Vector2(TILE_SIZE - 24, TILE_SIZE - 24)
	)
	draw_rect(unit_rect, Color("#38bdf8"), true)
	draw_rect(unit_rect, Color("#e0f2fe"), false, 2.0)

	# Draw hover highlight
	if _is_inside_grid(hovered_cell):
		var hover_rect := Rect2(
			grid_origin + Vector2(hovered_cell.x * TILE_SIZE + 2, hovered_cell.y * TILE_SIZE + 2),
			Vector2(TILE_SIZE - 4, TILE_SIZE - 4)
		)
		draw_rect(hover_rect, Color("#fbbf24"), false, 2.0)
