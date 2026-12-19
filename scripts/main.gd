extends Node2D

## Thin scene coordinator wiring IsoBoard, BoardCamera, HUD, MapInspector,
## and CrewSheetPanel together via signals.

const MapData := preload("res://scripts/data/wonmart_map_data.gd")
const Roster := preload("res://scripts/data/starter_roster.gd")
const UnitRes := preload("res://scripts/data/unit_data.gd")

@onready var iso_board: IsoBoard = $IsoBoard
@onready var board_camera: BoardCamera = $BoardCamera
@onready var hud: HUDController = $HUD
@onready var map_inspector: MapInspector = $HUD/InspectorPanel/PanelVBox/MapInspector
@onready var crew_sheet: CrewSheetPanel = $HUD/InspectorPanel/PanelVBox/CrewSheetPanel

var squad: Array[UnitRes] = []
var selected_index := 0
var rng := RandomNumberGenerator.new()

var map_log_msg := "Day 1: Only S1 Main Courtyard is unlocked. Clear orange Debris (D) or toggle Sectors!"
var last_level_msg := "Click 'Test Level Up' to preview archetype growth + 1 random bonus."


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#0b1120"))
	rng.randomize()
	squad = Roster.create_starter_squad()

	_connect_signals()
	crew_sheet.setup_roster(squad)

	var panel_px := hud.get_right_panel_reserved_px()
	board_camera.set_world_bounds(iso_board.get_full_screen_bounds(), panel_px)
	_frame_unlocked_compound()
	_sync_active_unit_visual()
	_refresh_all()


func _connect_signals() -> void:
	iso_board.tile_clicked.connect(_on_tile_clicked)
	iso_board.tile_hovered.connect(_on_tile_hovered)
	board_camera.recenter_requested.connect(_frame_unlocked_compound)

	map_inspector.preset_selected.connect(_on_preset_selected)
	map_inspector.sector_toggled.connect(_on_sector_toggled)
	map_inspector.mode_toggled.connect(_on_mode_toggled)
	map_inspector.clear_debris_requested.connect(_on_clear_all_debris)
	map_inspector.reset_map_requested.connect(_on_reset_map)
	map_inspector.frame_camera_requested.connect(_frame_unlocked_compound)

	crew_sheet.unit_selected.connect(_on_unit_selected)
	crew_sheet.level_up_requested.connect(_on_level_up_requested)
	crew_sheet.reset_roster_requested.connect(_on_reset_roster)


func _get_active_unit() -> UnitRes:
	if squad.is_empty():
		return null
	return squad[clampi(selected_index, 0, squad.size() - 1)]


func _sync_active_unit_visual() -> void:
	var unit := _get_active_unit()
	if unit == null:
		return
	iso_board.set_active_unit_visual(unit.get_max_ap(), unit.accent_color)


func _frame_unlocked_compound() -> void:
	board_camera.frame_world_rect(
		iso_board.get_unlocked_screen_bounds(),
		hud.get_right_panel_reserved_px()
	)


func _refresh_all() -> void:
	_refresh_map_ui()
	_refresh_crew_ui()
	_update_status_bar()


func _refresh_map_ui() -> void:
	map_inspector.refresh(
		iso_board.get_map_stats(),
		iso_board.unlocked_sectors,
		iso_board.interaction_mode,
		iso_board.get_tile(iso_board.hovered_cell),
		map_log_msg
	)


func _refresh_crew_ui() -> void:
	crew_sheet.refresh(_get_active_unit(), selected_index, last_level_msg)


func _update_status_bar() -> void:
	var unit := _get_active_unit()
	var unit_name := unit.display_name if unit != null else "Unit"
	var ap_range := unit.get_max_ap() if unit != null else 4
	var hover_str := "-"
	var t := iso_board.get_tile(iso_board.hovered_cell)
	if not t.is_empty():
		var sid := int(t["sector_id"])
		var dist := iso_board.cell_distance(iso_board.unit_cell, iso_board.hovered_cell)
		var lock_tag := "" if iso_board.is_sector_unlocked(sid) else " LOCKED"
		var debris_tag := " DEBRIS" if bool(t["has_debris"]) else ""
		hover_str = "(%d,%d) S%d %s%s%s [d=%d]" % [
			iso_board.hovered_cell.x,
			iso_board.hovered_cell.y,
			sid,
			String(t["terrain"]),
			lock_tag,
			debris_tag,
			dist,
		]
	hud.set_status_text(
		"WONMART (%dx%d)  |  %s (%d AP) at (%d,%d)  |  Hover: %s"
		% [MapData.COLS, MapData.ROWS, unit_name, ap_range, iso_board.unit_cell.x, iso_board.unit_cell.y, hover_str]
	)


# --- IsoBoard Handlers ---

func _on_tile_clicked(cell: Vector2i) -> void:
	var tile := iso_board.get_tile(cell)
	if tile.is_empty():
		return
	var sid := int(tile["sector_id"])
	if not iso_board.is_sector_unlocked(sid):
		var meta: Dictionary = MapData.SECTORS[sid]
		map_log_msg = "Locked: %s (%s)." % [String(meta["name"]), String(meta["unlock_method"])]
		_refresh_map_ui()
		return

	if iso_board.interaction_mode == "clear_debris":
		var res := iso_board.clear_debris_at(cell)
		map_log_msg = String(res["message"])
		_refresh_map_ui()
		_update_status_bar()
		return

	if iso_board.move_unit_to(cell):
		_update_status_bar()


func _on_tile_hovered(_cell: Vector2i) -> void:
	_refresh_map_ui()
	_update_status_bar()


# --- MapInspector Handlers ---

func _on_preset_selected(ids: Array) -> void:
	map_log_msg = iso_board.apply_sector_preset(ids)
	_frame_unlocked_compound()
	_refresh_map_ui()
	_update_status_bar()


func _on_sector_toggled(sector_id: int) -> void:
	map_log_msg = iso_board.toggle_sector(sector_id)
	_refresh_map_ui()
	_update_status_bar()


func _on_mode_toggled() -> void:
	var next_mode := "clear_debris" if iso_board.interaction_mode == "move" else "move"
	iso_board.set_interaction_mode(next_mode)
	map_log_msg = (
		"Clear Debris mode: click orange X tiles to simulate Day cleanup."
		if next_mode == "clear_debris"
		else "Move Unit mode: click walkable tiles (including Elev +2 Roof!)."
	)
	_refresh_map_ui()


func _on_clear_all_debris() -> void:
	var cleared := iso_board.clear_unlocked_debris()
	map_log_msg = "Cleared %d debris tiles across unlocked sectors." % cleared
	_refresh_map_ui()
	_update_status_bar()


func _on_reset_map() -> void:
	iso_board.reset_map()
	map_log_msg = "Map reset to Day 1 (S1 Main Courtyard only, debris restored)."
	_frame_unlocked_compound()
	_refresh_map_ui()
	_update_status_bar()


# --- CrewSheetPanel Handlers ---

func _on_unit_selected(index: int) -> void:
	selected_index = clampi(index, 0, squad.size() - 1)
	last_level_msg = "Inspecting %s. Click 'Test Level Up' to preview growth." % _get_active_unit().display_name
	_sync_active_unit_visual()
	_refresh_crew_ui()
	_update_status_bar()


func _on_level_up_requested() -> void:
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
	_sync_active_unit_visual()
	_refresh_crew_ui()
	_update_status_bar()


func _on_reset_roster() -> void:
	squad = Roster.create_starter_squad()
	selected_index = clampi(selected_index, 0, squad.size() - 1)
	last_level_msg = "Roster reset to Level 1 defaults."
	crew_sheet.setup_roster(squad)
	_sync_active_unit_visual()
	_refresh_crew_ui()
	_update_status_bar()
