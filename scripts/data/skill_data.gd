class_name SkillData
extends Resource

## Reusable combat skill definition shared by allies, enemies, and defenses.

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var ap_cost: int = 2
@export var min_range: int = 1
@export var max_range: int = 1
@export var power: int = 0
@export var pen: int = 0
@export var shield_base: int = 0
@export var shield_def_ratio: float = 0.0
@export var knockback: int = 0
@export var spd_delta: int = 0
@export var ap_delta: int = 0
@export var target_type: String = "enemy" # "enemy", "ally", "self"


static func create(config: Dictionary) -> SkillData:
	var skill := new()
	skill.id = String(config.get("id", ""))
	skill.display_name = String(config.get("display_name", "Skill"))
	skill.description = String(config.get("description", ""))
	skill.ap_cost = int(config.get("ap_cost", 2))
	skill.min_range = int(config.get("min_range", 1))
	skill.max_range = int(config.get("max_range", 1))
	skill.power = int(config.get("power", 0))
	skill.pen = int(config.get("pen", 0))
	skill.shield_base = int(config.get("shield_base", 0))
	skill.shield_def_ratio = float(config.get("shield_def_ratio", 0.0))
	skill.knockback = int(config.get("knockback", 0))
	skill.spd_delta = int(config.get("spd_delta", 0))
	skill.ap_delta = int(config.get("ap_delta", 0))
	skill.target_type = String(config.get("target_type", "enemy"))
	return skill
