class_name CrewSheetPanel
extends VBoxContainer

## Right-panel tab displaying the active WonMart crew member's full Character Sheet,
## derived AP / Crit / Dodge / custom PWR ratings, skills, and level-up test controls.

signal unit_selected(index: int)
signal level_up_requested
signal reset_roster_requested

const Formulas := preload("res://scripts/data/stat_formulas.gd")
const UnitRes := preload("res://scripts/data/unit_data.gd")

var selector_row: HBoxContainer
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
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 8)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_controls()


func _build_controls() -> void:
	selector_row = HBoxContainer.new()
	selector_row.add_theme_constant_override("separation", 6)
	add_child(selector_row)

	header_label = _make_info_label(15, Color("#f8fafc"))
	add_child(header_label)

	stats_label = _make_info_label(13, Color("#cbd5e1"))
	add_child(stats_label)

	derived_label = _make_info_label(13, Color("#38bdf8"))
	add_child(derived_label)

	weights_label = _make_info_label(12, Color("#94a3b8"))
	add_child(weights_label)

	add_child(HSeparator.new())

	trait_label = _make_info_label(12, Color("#fde68a"))
	add_child(trait_label)

	skills_label = _make_info_label(12, Color("#cbd5e1"))
	add_child(skills_label)

	gear_label = _make_info_label(12, Color("#94a3b8"))
	add_child(gear_label)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(spacer)

	level_log_label = _make_info_label(12, Color("#4ade80"))
	add_child(level_log_label)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 8)
	add_child(action_row)

	var level_btn := Button.new()
	level_btn.text = "Test Level Up (+1 Lv)"
	level_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	level_btn.pressed.connect(func() -> void: level_up_requested.emit())
	action_row.add_child(level_btn)

	var reset_btn := Button.new()
	reset_btn.text = "Reset Roster"
	reset_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	reset_btn.pressed.connect(func() -> void: reset_roster_requested.emit())
	action_row.add_child(reset_btn)


func setup_roster(squad: Array) -> void:
	for btn in unit_buttons:
		if is_instance_valid(btn):
			btn.queue_free()
	unit_buttons.clear()

	for i in range(squad.size()):
		var unit: UnitRes = squad[i]
		var btn := Button.new()
		btn.text = "[%d] %s" % [i + 1, unit.display_name]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.pressed.connect(func() -> void: unit_selected.emit(i))
		selector_row.add_child(btn)
		unit_buttons.append(btn)


func refresh(unit: UnitRes, selected_index: int, log_msg: String) -> void:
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
	level_log_label.text = log_msg


func _make_info_label(font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lbl
