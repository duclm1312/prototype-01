class_name UnitData
extends Resource

## Complete Character Sheet & Progression schema for allies and enemies.

const Formulas := preload("res://scripts/data/stat_formulas.gd")
const SkillRes := preload("res://scripts/data/skill_data.gd")

const STAT_KEYS := ["hp", "atk", "def", "spd", "dex"]

# --- Profile ---
@export var id: String = ""
@export var display_name: String = "Survivor"
@export var role: String = "Crew"
@export var archetype: String = "Balanced"
@export var faction: String = "ally"
@export var accent_color: Color = Color("#38bdf8")
@export var sprite_path: String = ""
@export var level: int = 1
@export var xp: int = 0
@export var bond_rank: int = 1

# --- 5 Core Stats ---
@export var max_hp: int = 120
@export var atk: int = 40
@export var def_stat: int = 20
@export var spd: int = 60
@export var dex: int = 60

# --- Custom Archetype PWR Weights ---
@export var pwr_weights: Dictionary = {
	"hp": 0.20,
	"atk": 0.20,
	"def": 0.20,
	"spd": 0.20,
	"dex": 0.20,
}

# --- Permanent Level-Up Growth Profile ---
@export var guaranteed_growth: Dictionary = {
	"hp": 15,
	"atk": 5,
}
@export var bonus_growth_weights: Dictionary = {
	"hp": 1.0,
	"atk": 1.0,
	"def": 1.0,
	"spd": 1.0,
	"dex": 1.0,
}

# --- Identity & Loadout ---
@export var trait_name: String = ""
@export var trait_desc: String = ""
@export var skills: Array[SkillRes] = []
@export var weapon_slot: String = ""
@export var armor_slot: String = ""
@export var gadget_slot: String = ""
@export var gear_pwr_bonus: int = 0

# --- Day Meal / Status Hooks ---
@export var is_hungry: bool = false
@export var daily_perm_boosts_used: int = 0


func get_max_ap(temp_bonus: int = 0) -> int:
	return Formulas.calc_max_ap(spd, temp_bonus)


func get_dodge_chance() -> float:
	return Formulas.calc_dodge_chance(dex)


func get_crit_chance() -> float:
	return Formulas.calc_crit_chance(dex)


func get_pwr() -> int:
	return Formulas.calc_pwr(
		max_hp,
		atk,
		def_stat,
		spd,
		dex,
		pwr_weights,
		level,
		bond_rank,
		gear_pwr_bonus
	)


func get_xp_to_next_level() -> int:
	return 100 + maxi(0, level - 1) * 50


## Applies guaranteed archetype core growth + 1 weighted random bonus stat roll.
func apply_level_up(rng: RandomNumberGenerator) -> Dictionary:
	level += 1
	var gains: Dictionary = {
		"hp": 0,
		"atk": 0,
		"def": 0,
		"spd": 0,
		"dex": 0,
		"bonus_stat": "",
	}

	for stat_key in STAT_KEYS:
		var guaranteed := int(guaranteed_growth.get(stat_key, 0))
		if guaranteed > 0:
			_add_stat(stat_key, guaranteed)
			gains[stat_key] = int(gains[stat_key]) + guaranteed

	var bonus_stat := _pick_weighted_stat(rng)
	if bonus_stat != "":
		var bonus_amt := _get_bonus_roll_amount(bonus_stat)
		_add_stat(bonus_stat, bonus_amt)
		gains[bonus_stat] = int(gains[bonus_stat]) + bonus_amt
		gains["bonus_stat"] = bonus_stat

	return gains


func _get_bonus_roll_amount(stat_key: String) -> int:
	if stat_key == "hp":
		return 10
	return 4


func _add_stat(stat_key: String, amount: int) -> void:
	match stat_key:
		"hp":
			max_hp += amount
		"atk":
			atk += amount
		"def":
			def_stat += amount
		"spd":
			spd += amount
		"dex":
			dex += amount


func _pick_weighted_stat(rng: RandomNumberGenerator) -> String:
	var total_weight := 0.0
	for stat_key in STAT_KEYS:
		total_weight += maxf(0.0, float(bonus_growth_weights.get(stat_key, 0.0)))

	if total_weight <= 0.0:
		return STAT_KEYS[rng.randi_range(0, STAT_KEYS.size() - 1)]

	var roll := rng.randf() * total_weight
	var cumulative := 0.0
	for stat_key in STAT_KEYS:
		cumulative += maxf(0.0, float(bonus_growth_weights.get(stat_key, 0.0)))
		if roll <= cumulative:
			return stat_key

	return STAT_KEYS[STAT_KEYS.size() - 1]
