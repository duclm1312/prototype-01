class_name StatFormulas
extends RefCounted

## Pure static combat formulas, diminishing-return curves, and PWR calculations.
## Intentionally independent of UnitData to avoid circular class_name dependencies.

const BASE_AP := 4
const SPD_TIER_1 := 100
const SPD_TIER_2 := 180
const MAX_BASE_AP := 6

const DODGE_ASYMPTOTE := 0.50
const DODGE_K := 250.0

const CRIT_ASYMPTOTE := 0.75
const CRIT_K := 200.0
const CRIT_MULTIPLIER := 1.5

enum DropTier {
	STANDARD_ISSUE,
	REFURBISHED,
	OVERCLOCKED,
	BLACK_BOX,
	CLASSIFIED_PROTOTYPE,
}


static func get_tier_name(tier: int) -> String:
	match tier:
		DropTier.STANDARD_ISSUE:
			return "Standard Issue"
		DropTier.REFURBISHED:
			return "Refurbished"
		DropTier.OVERCLOCKED:
			return "Overclocked"
		DropTier.BLACK_BOX:
			return "Black-Box"
		DropTier.CLASSIFIED_PROTOTYPE:
			return "Classified Prototype"
		_:
			return "Unknown"


static func get_tier_color(tier: int) -> Color:
	match tier:
		DropTier.STANDARD_ISSUE:
			return Color("#94a3b8")
		DropTier.REFURBISHED:
			return Color("#4ade80")
		DropTier.OVERCLOCKED:
			return Color("#38bdf8")
		DropTier.BLACK_BOX:
			return Color("#c084fc")
		DropTier.CLASSIFIED_PROTOTYPE:
			return Color("#fbbf24")
		_:
			return Color("#e2e8f0")


## Calculates turn AP from SPD using stepped tiers, plus temporary combat buffs.
static func calc_max_ap(spd: int, temp_ap_bonus: int = 0) -> int:
	var base_ap := BASE_AP
	if spd >= SPD_TIER_1:
		base_ap += 1
	if spd >= SPD_TIER_2:
		base_ap += 1
	base_ap = mini(base_ap, MAX_BASE_AP)
	return maxi(1, base_ap + temp_ap_bonus)


## Returns the next SPD threshold needed for +1 base AP, or -1 if already capped.
static func get_next_ap_spd_threshold(spd: int) -> int:
	if spd < SPD_TIER_1:
		return SPD_TIER_1
	if spd < SPD_TIER_2:
		return SPD_TIER_2
	return -1


## Smooth hyperbolic diminishing returns: approaches DODGE_ASYMPTOTE without hitting 100%.
static func calc_dodge_chance(dex: int) -> float:
	if dex <= 0:
		return 0.0
	var d := float(dex)
	return DODGE_ASYMPTOTE * (d / (d + DODGE_K))


## Smooth hyperbolic diminishing returns for critical hit chance.
static func calc_crit_chance(dex: int) -> float:
	if dex <= 0:
		return 0.0
	var d := float(dex)
	return CRIT_ASYMPTOTE * (d / (d + CRIT_K))


## Flat DEF mitigation with flat PEN bypass (minimum 1 damage on hit).
static func calc_damage(
	atk: int,
	skill_power: int,
	target_def: int,
	pen: int = 0,
	is_crit: bool = false
) -> int:
	var raw := float(atk + skill_power)
	if is_crit:
		raw *= CRIT_MULTIPLIER
	var effective_def := maxi(0, target_def - maxi(0, pen))
	return maxi(1, roundi(raw) - effective_def)


## DEF-scaled Shield strength.
static func calc_shield(def_stat: int, base_shield: int, def_ratio: float = 0.5) -> int:
	return maxi(0, base_shield + roundi(float(def_stat) * def_ratio))


## Combined PWR rating using per-character Archetype Weights over normalized core stats.
static func calc_pwr(
	max_hp: int,
	atk: int,
	def_stat: int,
	spd: int,
	dex: int,
	weights: Dictionary,
	level: int = 1,
	bond_rank: int = 1,
	gear_pwr: int = 0
) -> int:
	var norm_hp := float(max_hp) * 2.0
	var norm_atk := float(atk) * 5.4
	var norm_def := float(def_stat) * 3.8
	var norm_spd := float(spd) * 2.4
	var norm_dex := float(dex) * 1.9

	var w_hp := float(weights.get("hp", 0.2))
	var w_atk := float(weights.get("atk", 0.2))
	var w_def := float(weights.get("def", 0.2))
	var w_spd := float(weights.get("spd", 0.2))
	var w_dex := float(weights.get("dex", 0.2))

	var weight_sum := w_hp + w_atk + w_def + w_spd + w_dex
	if weight_sum <= 0.0:
		w_hp = 0.2
		w_atk = 0.2
		w_def = 0.2
		w_spd = 0.2
		w_dex = 0.2
		weight_sum = 1.0

	var weighted_score := (
		norm_hp * w_hp
		+ norm_atk * w_atk
		+ norm_def * w_def
		+ norm_spd * w_spd
		+ norm_dex * w_dex
	) / weight_sum

	var base_pwr := roundi(weighted_score * 5.0)
	var growth_bonus := maxi(0, level - 1) * 80 + maxi(0, bond_rank - 1) * 50 + gear_pwr
	return maxi(1, base_pwr + growth_bonus)
