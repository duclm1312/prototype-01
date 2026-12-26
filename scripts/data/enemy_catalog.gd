class_name EnemyCatalog
extends RefCounted

## Early Act 1 placeholder enemies (easily renamed/tuned later) plus
## WonMart Main Entrance Shutter constants and a Day 1 test wave formation.

const UnitRes := preload("res://scripts/data/unit_data.gd")
const SkillRes := preload("res://scripts/data/skill_data.gd")
const MapData := preload("res://scripts/data/wonmart_map_data.gd")

const SHUTTER_CELLS := MapData.SHUTTER_CELLS
const SHUTTER_MAX_HP := 300


static func create_enemy(enemy_id: String) -> UnitRes:
	var u := UnitRes.new()
	u.faction = "enemy"

	match enemy_id:
		"stalker":
			u.id = "stalker"
			u.display_name = "Chitin Stalker"
			u.role = "Alien Grunt"
			u.archetype = "Common Melee"
			u.accent_color = Color("#f43f5e")
			u.sprite_path = "res://assets/sprites/enemy_stalker.png"
			u.max_hp = 115
			u.atk = 42
			u.def_stat = 18
			u.spd = 70
			u.dex = 55
			u.pwr_weights = {"hp": 0.25, "atk": 0.25, "def": 0.15, "spd": 0.20, "dex": 0.15}
			u.trait_name = "Pack Scavenger"
			u.trait_desc = "Baseline melee swarmer pushing toward the WonMart shutter."
			var s_list: Array[SkillRes] = []
			s_list.append(SkillRes.create({
				"id": "chitin_slash",
				"display_name": "Chitin Slash",
				"description": "Quick melee claw strike.",
				"ap_cost": 2,
				"min_range": 1,
				"max_range": 1,
				"power": 12,
				"target_type": "enemy",
			}))
			u.skills = s_list
		"skitterling":
			u.id = "skitterling"
			u.display_name = "Skitterling"
			u.role = "Alien Rusher"
			u.archetype = "High-SPD Sprinter"
			u.accent_color = Color("#a3e635")
			u.sprite_path = "res://assets/sprites/enemy_skitterling.png"
			u.max_hp = 75
			u.atk = 36
			u.def_stat = 10
			u.spd = 105 # Starts at 5 AP!
			u.dex = 85
			u.pwr_weights = {"hp": 0.12, "atk": 0.24, "def": 0.08, "spd": 0.34, "dex": 0.22}
			u.trait_name = "Shutter Sprinter"
			u.trait_desc = "Fragile but starts at 5 AP — sprints straight for the store doors."
			var s_list: Array[SkillRes] = []
			s_list.append(SkillRes.create({
				"id": "shutter_dash_bite",
				"display_name": "Dash-Bite",
				"description": "Fast nip that excels at rushing shutters.",
				"ap_cost": 2,
				"min_range": 1,
				"max_range": 1,
				"power": 10,
				"target_type": "enemy",
			}))
			u.skills = s_list
		"bile_tick":
			u.id = "bile_tick"
			u.display_name = "Bile-Tick"
			u.role = "Alien Spitter"
			u.archetype = "Ranged Anti-Armor"
			u.accent_color = Color("#22c55e")
			u.sprite_path = "res://assets/sprites/enemy_bile_tick.png"
			u.max_hp = 90
			u.atk = 44
			u.def_stat = 14
			u.spd = 65
			u.dex = 60
			u.pwr_weights = {"hp": 0.15, "atk": 0.32, "def": 0.10, "spd": 0.23, "dex": 0.20}
			u.trait_name = "Lobbed Acid"
			u.trait_desc = "Spits over barricades with 18 PEN to melt armor."
			var s_list: Array[SkillRes] = []
			s_list.append(SkillRes.create({
				"id": "corrosive_glob",
				"display_name": "Corrosive Glob",
				"description": "Arced acid shot ignoring 18 DEF.",
				"ap_cost": 2,
				"min_range": 2,
				"max_range": 4,
				"power": 14,
				"pen": 18,
				"target_type": "enemy",
			}))
			u.skills = s_list
		"delivery_cart":
			u.id = "delivery_cart"
			u.display_name = "Haywire Delivery Cart"
			u.role = "Rogue AI Bot"
			u.archetype = "Armored Bruiser"
			u.accent_color = Color("#ef4444")
			u.sprite_path = "res://assets/sprites/enemy_delivery_cart.png"
			u.max_hp = 185
			u.atk = 46
			u.def_stat = 52
			u.spd = 45
			u.dex = 25
			u.pwr_weights = {"hp": 0.30, "atk": 0.20, "def": 0.32, "spd": 0.10, "dex": 0.08}
			u.trait_name = "Steel Bumper"
			u.trait_desc = "Thick shell shrugs off light hits; deals bonus dmg to barricades & shutters."
			var s_list: Array[SkillRes] = []
			s_list.append(SkillRes.create({
				"id": "bumper_bash",
				"display_name": "Bumper Bash",
				"description": "Heavy ram knocking target back 1 tile.",
				"ap_cost": 2,
				"min_range": 1,
				"max_range": 1,
				"power": 18,
				"knockback": 1,
				"target_type": "enemy",
			}))
			u.skills = s_list
		_:
			u.id = enemy_id

	return u


static func create_day1_test_wave() -> Array[Dictionary]:
	# All 4 positions lie on Front Street inside S1 (cols 27-31, rows 14-23).
	var wave: Array[Dictionary] = []
	wave.append({"unit": create_enemy("stalker"), "cell": Vector2i(28, 17)})
	wave.append({"unit": create_enemy("skitterling"), "cell": Vector2i(29, 18)})
	wave.append({"unit": create_enemy("delivery_cart"), "cell": Vector2i(29, 19)})
	wave.append({"unit": create_enemy("bile_tick"), "cell": Vector2i(30, 20)})
	return wave
