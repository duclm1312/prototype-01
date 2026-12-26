class_name StarterRoster
extends RefCounted

## Starter WonMart crew prototypes (10x JRPG integer scale) showcasing distinct
## archetypes, SPD -> AP tiers, DEF-scaled shields, PEN skills, and custom PWR weights.

const UnitRes := preload("res://scripts/data/unit_data.gd")
const SkillRes := preload("res://scripts/data/skill_data.gd")


static func create_starter_squad() -> Array[UnitRes]:
	var squad: Array[UnitRes] = []
	squad.append(_create_manager())
	squad.append(_create_sparks())
	squad.append(_create_assistant())
	return squad


static func _create_manager() -> UnitRes:
	var u := UnitRes.new()
	u.id = "manager"
	u.display_name = "Manager"
	u.role = "Shift Lead (MC)"
	u.archetype = "Balanced Leader"
	u.accent_color = Color("#38bdf8")
	u.sprite_path = "res://assets/sprites/crew_manager.png"
	u.max_hp = 145
	u.atk = 52
	u.def_stat = 35
	u.spd = 70
	u.dex = 68
	u.pwr_weights = {
		"hp": 0.20,
		"atk": 0.20,
		"def": 0.20,
		"spd": 0.20,
		"dex": 0.20,
	}
	u.guaranteed_growth = {
		"hp": 16,
		"atk": 6,
		"def": 4,
		"spd": 6,
		"dex": 5,
	}
	u.bonus_growth_weights = {
		"hp": 1.0,
		"atk": 1.2,
		"def": 1.0,
		"spd": 1.2,
		"dex": 1.0,
	}
	u.trait_name = "Shift Lead"
	u.trait_desc = "Adjacent allies gain +8 ATK."
	u.weapon_slot = "Security Baton"
	u.armor_slot = "WonMart Vest"
	u.gadget_slot = "Store Intercom"

	var baton := SkillRes.create({
		"id": "baton_strike",
		"display_name": "Baton Strike",
		"description": "Melee hit that knocks target back 1 hex.",
		"ap_cost": 2,
		"min_range": 1,
		"max_range": 1,
		"power": 18,
		"knockback": 1,
		"target_type": "enemy",
	})
	var hype := SkillRes.create({
		"id": "hype_up",
		"display_name": "Hype Up",
		"description": "Grant an ally +20 SPD and +1 AP this round.",
		"ap_cost": 2,
		"min_range": 0,
		"max_range": 2,
		"spd_delta": 20,
		"ap_delta": 1,
		"target_type": "ally",
	})
	var squad_skills: Array[SkillRes] = []
	squad_skills.append(baton)
	squad_skills.append(hype)
	u.skills = squad_skills
	return u


static func _create_sparks() -> UnitRes:
	var u := UnitRes.new()
	u.id = "sparks"
	u.display_name = "Sparks"
	u.role = "WonMart Stock-Bot"
	u.archetype = "Vanguard Tank"
	u.accent_color = Color("#fb923c")
	u.sprite_path = "res://assets/sprites/crew_sparks.png"
	u.max_hp = 180
	u.atk = 40
	u.def_stat = 60
	u.spd = 40
	u.dex = 30
	u.pwr_weights = {
		"hp": 0.30,
		"atk": 0.15,
		"def": 0.30,
		"spd": 0.15,
		"dex": 0.10,
	}
	u.guaranteed_growth = {
		"hp": 24,
		"def": 8,
		"atk": 4,
	}
	u.bonus_growth_weights = {
		"hp": 2.0,
		"atk": 0.8,
		"def": 2.0,
		"spd": 0.6,
		"dex": 0.4,
	}
	u.trait_name = "Heavy Chassis"
	u.trait_desc = "Takes -8 flat damage from hits; runs on Power Cells at Meal Time."
	u.weapon_slot = "Hydraulic Bumper"
	u.armor_slot = "Forklift Plating"
	u.gadget_slot = "Backup Capacitor"

	var ram := SkillRes.create({
		"id": "cart_ram",
		"display_name": "Cart Ram",
		"description": "Heavy shove dealing ATK+16 dmg (10 PEN) and +1 knockback.",
		"ap_cost": 2,
		"min_range": 1,
		"max_range": 1,
		"power": 16,
		"pen": 10,
		"knockback": 1,
		"target_type": "enemy",
	})
	var shield := SkillRes.create({
		"id": "bulkhead_shield",
		"display_name": "Bulkhead Shield",
		"description": "Project a DEF-scaled barrier (28 + 0.6x DEF).",
		"ap_cost": 2,
		"min_range": 0,
		"max_range": 2,
		"shield_base": 28,
		"shield_def_ratio": 0.6,
		"target_type": "ally",
	})
	var bot_skills: Array[SkillRes] = []
	bot_skills.append(ram)
	bot_skills.append(shield)
	u.skills = bot_skills
	return u


static func _create_assistant() -> UnitRes:
	var u := UnitRes.new()
	u.id = "assistant"
	u.display_name = "Pip"
	u.role = "Clumsy Assistant"
	u.archetype = "Lucky Trickster"
	u.accent_color = Color("#a855f7")
	u.sprite_path = "res://assets/sprites/crew_pip.png"
	u.max_hp = 100
	u.atk = 55
	u.def_stat = 15
	u.spd = 95
	u.dex = 105
	u.pwr_weights = {
		"hp": 0.12,
		"atk": 0.28,
		"def": 0.08,
		"spd": 0.28,
		"dex": 0.24,
	}
	u.guaranteed_growth = {
		"hp": 10,
		"atk": 7,
		"spd": 8,
		"dex": 9,
	}
	u.bonus_growth_weights = {
		"hp": 0.6,
		"atk": 1.6,
		"def": 0.4,
		"spd": 1.8,
		"dex": 1.8,
	}
	u.trait_name = "Happy Accident"
	u.trait_desc = "Stumbles out of danger (high DEX Dodge/Crit); dodging grants +10 SPD next turn."
	u.weapon_slot = "Hardware Slingshot"
	u.armor_slot = "Oversized Apron"
	u.gadget_slot = "Soapy Mop Bucket"

	var zap := SkillRes.create({
		"id": "canned_bean_shot",
		"display_name": "Canned-Bean Shot",
		"description": "Heavy tin-can ricochet with 22 PEN.",
		"ap_cost": 2,
		"min_range": 2,
		"max_range": 4,
		"power": 15,
		"pen": 22,
		"target_type": "enemy",
	})
	var spill := SkillRes.create({
		"id": "spill_aisle_4",
		"display_name": "Spill on Aisle 4",
		"description": "Slippery mess that drops enemy SPD by -25.",
		"ap_cost": 3,
		"min_range": 2,
		"max_range": 3,
		"power": 10,
		"spd_delta": -25,
		"target_type": "enemy",
	})
	var pip_skills: Array[SkillRes] = []
	pip_skills.append(zap)
	pip_skills.append(spill)
	u.skills = pip_skills
	return u
