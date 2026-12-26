class_name DefenseData
extends Resource

## Reusable schema for placeable perimeter defenses.
## Act 1 starts strictly with improvised, zero-electricity supermarket stock.

@export var id: String = ""
@export var display_name: String = "Defense"
@export var short_name: String = "Def"
@export var description: String = ""
@export var sprite_path: String = ""
@export var accent_color: Color = Color("#94a3b8")

@export var max_hp: int = 0
@export var def_stat: int = 0
@export var blocks_movement: bool = false
@export var elevation_bonus: int = 0
@export var spd_penalty: int = 0
@export var charges: int = 0
@export var scrap_cost: int = 1
@export var footprint_size: Vector2i = Vector2i(1, 1)
@export var rotatable: bool = false


static func create_act1_catalog() -> Dictionary:
	return {
		"cart_barricade": create_defense("cart_barricade"),
		"oil_slick": create_defense("oil_slick"),
		"stacked_pallets": create_defense("stacked_pallets"),
	}


static func create_defense(defense_id: String) -> DefenseData:
	var d := new()
	match defense_id:
		"cart_barricade":
			d.id = "cart_barricade"
			d.display_name = "Zip-Tied Cart Barricade"
			d.short_name = "Cart"
			d.description = "2x1 rotatable barricade. Blocks enemy movement to funnel waves (Press R to rotate)."
			d.sprite_path = "res://assets/sprites/def_barricade.png"
			d.accent_color = Color("#94a3b8")
			d.max_hp = 140
			d.def_stat = 25
			d.blocks_movement = true
			d.scrap_cost = 1
			d.footprint_size = Vector2i(2, 1)
			d.rotatable = true
		"oil_slick":
			d.id = "oil_slick"
			d.display_name = "Cooking-Oil & Soap Slick"
			d.short_name = "Oil"
			d.description = "Walk-over trap: -30 SPD when stepped or knocked onto."
			d.sprite_path = "res://assets/sprites/def_oil_slick.png"
			d.accent_color = Color("#facc15")
			d.blocks_movement = false
			d.spd_penalty = -30
			d.charges = 3
			d.scrap_cost = 1
		"stacked_pallets":
			d.id = "stacked_pallets"
			d.display_name = "Stacked Wooden Pallets"
			d.short_name = "Pallets"
			d.description = "Placeable +1 Elev high-ground platform for ranged crew."
			d.sprite_path = "res://assets/sprites/def_pallets.png"
			d.accent_color = Color("#d97706")
			d.max_hp = 110
			d.def_stat = 15
			d.blocks_movement = false
			d.elevation_bonus = 1
			d.scrap_cost = 1
		_:
			d.id = defense_id
	return d
