class_name HUDController
extends CanvasLayer

## Owns the top status bar, bottom legend, right-side InspectorPanel styling,
## and switching between the MapInspector and CrewSheetPanel tabs.

const INSPECTOR_WIDTH := 396.0
const INSPECTOR_MARGIN := 18.0

@onready var inspector_panel: PanelContainer = $InspectorPanel
@onready var panel_vbox: VBoxContainer = $InspectorPanel/PanelVBox
@onready var map_inspector: VBoxContainer = $InspectorPanel/PanelVBox/MapInspector
@onready var crew_sheet_panel: VBoxContainer = $InspectorPanel/PanelVBox/CrewSheetPanel

var status_label: Label
var legend_label: Label
var tab_map_btn: Button
var tab_crew_btn: Button


func _ready() -> void:
	_setup_labels()
	_style_inspector()
	_setup_tabs()
	_update_layout()
	switch_tab("map")
	get_viewport().size_changed.connect(_update_layout)


func _setup_labels() -> void:
	status_label = Label.new()
	status_label.position = Vector2(20.0, 14.0)
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(status_label)

	legend_label = Label.new()
	legend_label.text = "Drag RMB/MMB or WASD: Pan  |  Wheel: Zoom  |  Space: Frame Unlocked  |  Orange X: Clearable Debris  |  Cyan: Elev +2 Roof"
	legend_label.add_theme_font_size_override("font_size", 12)
	legend_label.add_theme_color_override("font_color", Color("#94a3b8"))
	legend_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(legend_label)


func _style_inspector() -> void:
	inspector_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel_vbox.mouse_filter = Control.MOUSE_FILTER_STOP
	panel_vbox.add_theme_constant_override("separation", 8)

	var style := StyleBoxFlat.new()
	style.bg_color = Color("#111827")
	style.border_color = Color("#334155")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	inspector_panel.add_theme_stylebox_override("panel", style)


func _setup_tabs() -> void:
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 6)
	panel_vbox.add_child(tab_row)
	panel_vbox.move_child(tab_row, 0)

	tab_map_btn = Button.new()
	tab_map_btn.text = "Map & Sectors (6)"
	tab_map_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_map_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	tab_map_btn.pressed.connect(func() -> void: switch_tab("map"))
	tab_row.add_child(tab_map_btn)

	tab_crew_btn = Button.new()
	tab_crew_btn.text = "Crew Sheet (3)"
	tab_crew_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_crew_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	tab_crew_btn.pressed.connect(func() -> void: switch_tab("crew"))
	tab_row.add_child(tab_crew_btn)

	var sep := HSeparator.new()
	panel_vbox.add_child(sep)
	panel_vbox.move_child(sep, 1)


func _update_layout() -> void:
	var vp_size := get_viewport().get_visible_rect().size
	if legend_label != null:
		legend_label.position = Vector2(20.0, vp_size.y - 28.0)
	if inspector_panel != null:
		inspector_panel.position = Vector2(vp_size.x - INSPECTOR_WIDTH - INSPECTOR_MARGIN, 14.0)
		inspector_panel.size = Vector2(INSPECTOR_WIDTH, vp_size.y - 28.0)


func switch_tab(tab_name: String) -> void:
	var show_map := (tab_name == "map")
	map_inspector.visible = show_map
	crew_sheet_panel.visible = not show_map
	tab_map_btn.disabled = show_map
	tab_crew_btn.disabled = not show_map


func set_status_text(text: String) -> void:
	if status_label != null:
		status_label.text = text


func get_right_panel_reserved_px() -> float:
	return INSPECTOR_WIDTH + INSPECTOR_MARGIN
