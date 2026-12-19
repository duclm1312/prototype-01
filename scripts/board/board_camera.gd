class_name BoardCamera
extends Camera2D

## Smooth pan/zoom Camera2D for inspecting the 28x22 WonMart compound.

signal recenter_requested

const IMath := preload("res://scripts/board/iso_math.gd")

const MIN_ZOOM := 0.36
const MAX_ZOOM := 1.50
const PAN_SPEED := 580.0

var world_bounds := Rect2(Vector2.ZERO, Vector2(1000.0, 600.0))
var right_panel_px := 414.0
var is_panning := false


func _ready() -> void:
	enabled = true


func set_world_bounds(bounds: Rect2, panel_px: float) -> void:
	world_bounds = bounds
	right_panel_px = panel_px
	_clamp_camera()


func frame_world_rect(target_rect: Rect2, panel_px: float) -> void:
	right_panel_px = panel_px
	var center := target_rect.position + target_rect.size * 0.5
	var span := Vector2(
		maxf(280.0, target_rect.size.x + IMath.TILE_W * 2.5),
		maxf(260.0, target_rect.size.y + IMath.TILE_H * 4.0)
	)
	var vp_size := get_viewport_rect().size
	var play_w := maxf(320.0, vp_size.x - right_panel_px - 20.0)
	var play_h := maxf(240.0, vp_size.y - 90.0)
	var target_zoom := clampf(minf(play_w / span.x, play_h / span.y), MIN_ZOOM, 0.92)

	zoom = Vector2(target_zoom, target_zoom)
	var inspector_offset_x := right_panel_px * 0.5 / target_zoom
	position = center + Vector2(inspector_offset_x, 0.0)
	_clamp_camera()


func _process(delta: float) -> void:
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
		position += pan_dir.normalized() * (PAN_SPEED / zoom.x) * delta
		_clamp_camera()


func _input(event: InputEvent) -> void:
	if is_panning and event is InputEventMouseButton and not event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
			is_panning = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			recenter_requested.emit()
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

	if event is InputEventMouseMotion and is_panning:
		position -= event.relative / zoom.x
		_clamp_camera()


func _adjust_zoom(factor: float) -> void:
	var next_zoom := clampf(zoom.x * factor, MIN_ZOOM, MAX_ZOOM)
	zoom = Vector2(next_zoom, next_zoom)
	_clamp_camera()


func _clamp_camera() -> void:
	var inspector_pad := right_panel_px / zoom.x
	position.x = clampf(position.x, world_bounds.position.x - 180.0, world_bounds.end.x + inspector_pad + 180.0)
	position.y = clampf(position.y, world_bounds.position.y - 180.0, world_bounds.end.y + 180.0)
