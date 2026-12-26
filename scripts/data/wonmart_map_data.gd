class_name WonMartMapData
extends RefCounted

## Master 44x34 (1,496-tile) WonMart Neighborhood Blueprint.
## Disgaea-scale tactical layout based on user sketch: Side Street (N),
## Front Street (center-east), upside-down L-shaped WonMart with Main Entrance
## & fenced Main Gate, South Parking Lot, Storage (NE), and Substation (SE)
## across 6 unlockable sectors.

const COLS := 44
const ROWS := 34
const DEFAULT_START_CELL := Vector2i(19, 18)

const SHUTTER_CELLS := [
	Vector2i(16, 17),
	Vector2i(16, 18),
	Vector2i(16, 19),
	Vector2i(16, 20),
]

const SECTORS := {
	1: {
		"name": "Main Courtyard & Gate",
		"short": "S1 Courtyard",
		"unlock_method": "Unlocked Day 1 (Starter Zone)",
		"accent": Color("#14b8a6"),
		"default_unlocked": true,
	},
	2: {
		"name": "South Parking Lot",
		"short": "S2 Parking",
		"unlock_method": "Day Cleanup / Early Mission",
		"accent": Color("#38bdf8"),
		"default_unlocked": false,
	},
	3: {
		"name": "WonMart Rooftop",
		"short": "S3 Rooftop",
		"unlock_method": "Story Mission: Restore Roof Hatch",
		"accent": Color("#22d3ee"),
		"default_unlocked": false,
	},
	4: {
		"name": "Side Street & Back Alley",
		"short": "S4 Side St",
		"unlock_method": "Mid-Game Story / Night Recon",
		"accent": Color("#a78bfa"),
		"default_unlocked": false,
	},
	5: {
		"name": "Storage Yard & East Alley",
		"short": "S5 Storage",
		"unlock_method": "Mid-Late Story Mission",
		"accent": Color("#fb923c"),
		"default_unlocked": false,
	},
	6: {
		"name": "Power Substation",
		"short": "S6 Substation",
		"unlock_method": "Late-Game / Endgame Siege",
		"accent": Color("#facc15"),
		"default_unlocked": false,
	},
}

const LANDMARKS := [
	{"label": "WONMART ROOF", "cell": Vector2i(11, 16), "lift": 24.0, "sector_id": 3},
	{"label": "MAIN ENTRANCE", "cell": Vector2i(17, 18), "lift": 0.0, "sector_id": 1},
	{"label": "MAIN GATE", "cell": Vector2i(26, 18), "lift": 0.0, "sector_id": 1},
	{"label": "FRONT STREET", "cell": Vector2i(29, 15), "lift": 0.0, "sector_id": 1},
	{"label": "PARKING LOT", "cell": Vector2i(13, 30), "lift": 0.0, "sector_id": 2},
	{"label": "SIDE STREET", "cell": Vector2i(13, 2), "lift": 0.0, "sector_id": 4},
	{"label": "STORAGE", "cell": Vector2i(38, 5), "lift": 22.0, "sector_id": 5},
	{"label": "SUBSTATION", "cell": Vector2i(38, 25), "lift": 10.0, "sector_id": 6},
]


static func _fill_sector(sectors: Dictionary, x0: int, y0: int, x1: int, y1: int, sector_id: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			sectors[Vector2i(x, y)] = sector_id


static func _fill_terrain(terrains: Dictionary, x0: int, y0: int, x1: int, y1: int, ch: String) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			terrains[Vector2i(x, y)] = ch


static func _set_terrain(terrains: Dictionary, cells: Array, ch: String) -> void:
	for c in cells:
		terrains[c] = ch


static func build_tiles() -> Dictionary:
	var sectors: Dictionary = {}
	var terrains: Dictionary = {}

	# Base fill: asphalt in S4
	_fill_sector(sectors, 0, 0, COLS - 1, ROWS - 1, 4)
	_fill_terrain(terrains, 0, 0, COLS - 1, ROWS - 1, ".")

	# --- Sector layout (painted in order so overlaps resolve cleanly) ---
	# S2: South Parking Lot (paint before S3 and S4 lower-left overlap)
	_fill_sector(sectors, 0, 23, 26, 33, 2)

	# S4: Side Street & Back Alley
	_fill_sector(sectors, 0, 0, 26, 7, 4)
	_fill_sector(sectors, 0, 8, 5, 24, 4)
	_fill_sector(sectors, 24, 8, 26, 11, 4)

	# S3: WonMart L-shaped Rooftop
	_fill_sector(sectors, 6, 8, 15, 25, 3)
	_fill_sector(sectors, 16, 8, 23, 11, 3)

	# S5: Storage Yard & East Alley
	_fill_sector(sectors, 27, 0, 43, 13, 5)

	# S6: Power Substation
	_fill_sector(sectors, 27, 14, 43, 33, 6)

	# S1: Main Courtyard & Gate (painted last so it claims Front Street slice)
	_fill_sector(sectors, 16, 12, 26, 22, 1)
	_fill_sector(sectors, 27, 14, 31, 23, 1)

	# --- Terrain layout ---
	# Main roads (=)
	_fill_terrain(terrains, 0, 0, 26, 4, "=")   # Side Street
	_fill_terrain(terrains, 27, 0, 31, 33, "=") # Front Street
	_fill_terrain(terrains, 32, 11, 43, 13, "=") # East Cross-Alley

	# Compound perimeter fence (#), then punch gates open
	_fill_terrain(terrains, 0, 5, 26, 5, "#")   # North fence
	_fill_terrain(terrains, 2, 5, 4, 5, ".")    # North alley gap
	_fill_terrain(terrains, 26, 5, 26, 33, "#") # East fence
	_fill_terrain(terrains, 26, 17, 26, 20, ",") # Main Gate
	_fill_terrain(terrains, 26, 27, 26, 28, ".") # Parking curb gate

	# WonMart L-shaped Rooftop (S3)
	_fill_terrain(terrains, 6, 8, 15, 25, "R")
	_fill_terrain(terrains, 16, 8, 23, 11, "R")
	_fill_terrain(terrains, 8, 10, 13, 23, "M")  # Vertical wing HVAC core
	_fill_terrain(terrains, 14, 9, 21, 10, "M")  # Upper-east wing HVAC core
	_set_terrain(terrains, [Vector2i(16, 12), Vector2i(5, 14)], "L") # Roof ladders

	# S1: Main Courtyard & Gate
	_fill_terrain(terrains, 16, 16, 18, 21, ",") # Storefront sidewalk
	_fill_terrain(terrains, 19, 18, 26, 19, ",") # Main Gate walkway
	_set_terrain(terrains, [
		Vector2i(18, 15), Vector2i(22, 15),
		Vector2i(18, 21), Vector2i(22, 21),
	], "^") # Planters / cover
	_set_terrain(terrains, [
		Vector2i(20, 13), Vector2i(21, 13),
		Vector2i(24, 14), Vector2i(24, 15),
		Vector2i(20, 22), Vector2i(21, 22),
		Vector2i(24, 21), Vector2i(17, 14),
	], "D") # Clearable debris
	_set_terrain(terrains, [Vector2i(31, 16), Vector2i(31, 20)], "E")

	# S2: South Parking Lot
	_fill_terrain(terrains, 18, 27, 20, 28, "K") # Cart Kiosk
	_set_terrain(terrains, [
		Vector2i(8, 28), Vector2i(12, 28),
		Vector2i(8, 31), Vector2i(22, 30),
	], "^") # Islands / bumper crates
	_set_terrain(terrains, [
		Vector2i(10, 27), Vector2i(15, 29),
		Vector2i(16, 29), Vector2i(4, 29),
		Vector2i(22, 25),
	], "D")
	_set_terrain(terrains, [Vector2i(11, 33), Vector2i(20, 33)], "E")

	# S4: Side Street & Back Alley
	_set_terrain(terrains, [
		Vector2i(2, 10), Vector2i(2, 18),
		Vector2i(10, 6), Vector2i(18, 6),
	], "^")
	_set_terrain(terrains, [
		Vector2i(3, 13), Vector2i(14, 6),
		Vector2i(24, 9),
	], "D")
	_set_terrain(terrains, [
		Vector2i(0, 2), Vector2i(12, 0),
		Vector2i(0, 17),
	], "E")

	# S5: Storage Yard & East Alley
	_fill_terrain(terrains, 34, 2, 41, 8, "R") # Storage roof
	_fill_terrain(terrains, 36, 4, 39, 6, "M") # Roof core
	_set_terrain(terrains, [Vector2i(33, 6)], "L")
	_set_terrain(terrains, [
		Vector2i(33, 2), Vector2i(36, 9),
		Vector2i(40, 9),
	], "^")
	_set_terrain(terrains, [Vector2i(34, 9), Vector2i(38, 10)], "D")
	_set_terrain(terrains, [Vector2i(29, 0), Vector2i(43, 12)], "E")

	# S6: Power Substation
	_fill_terrain(terrains, 32, 14, 43, 14, "#") # North substation wall
	_fill_terrain(terrains, 32, 14, 32, 33, "#") # West substation wall
	_fill_terrain(terrains, 32, 18, 32, 21, ".") # Yard gate
	_fill_terrain(terrains, 36, 22, 41, 29, "#") # Inner control building
	_set_terrain(terrains, [
		Vector2i(35, 17), Vector2i(39, 17),
		Vector2i(35, 24), Vector2i(35, 27),
		Vector2i(38, 31),
	], "^") # Transformers
	_set_terrain(terrains, [
		Vector2i(34, 20), Vector2i(37, 19),
		Vector2i(41, 18),
	], "D")
	_set_terrain(terrains, [Vector2i(29, 33), Vector2i(43, 25)], "E")

	# Build tile dictionary
	var tiles: Dictionary = {}
	for row in range(ROWS):
		for col in range(COLS):
			var cell := Vector2i(col, row)
			var sector_id: int = int(sectors[cell])
			var terrain: String = String(terrains[cell])

			var elev := 0
			var impassable := false
			var has_debris := false
			var is_spawn := false

			match terrain:
				"^", "K", "L":
					elev = 1
				"R":
					elev = 2
				"M":
					elev = 2
					impassable = true
				"#":
					elev = 1
					impassable = true
				"D":
					has_debris = true
				"E":
					is_spawn = true

			tiles[cell] = {
				"cell": cell,
				"sector_id": sector_id,
				"terrain": terrain,
				"elevation": elev,
				"impassable": impassable,
				"has_debris": has_debris,
				"is_spawn": is_spawn,
			}
	return tiles


static func get_terrain_label(terrain: String) -> String:
	match terrain:
		".":
			return "Parking Asphalt"
		",":
			return "Concrete Sidewalk"
		"=":
			return "Main Street"
		"^":
			return "Raised Crate / Transformer"
		"K":
			return "Cart Kiosk"
		"L":
			return "Roof Access Ladder"
		"R":
			return "Rooftop Perch"
		"M":
			return "Roof Core / HVAC"
		"#":
			return "Fence / Solid Wall"
		"D":
			return "Clearable Debris"
		"E":
			return "Enemy Entrance"
		_:
			return "Ground"
