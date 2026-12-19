class_name WonMartMapData
extends RefCounted

## Master 28x22 (616-hex) WonMart Neighborhood Blueprint.
## Layout based on user sketch: Side Street (N), Front Street (center-east),
## upside-down L-shaped WonMart with Main Entrance & fenced Main Gate,
## South Parking Lot, Storage (NE), and Substation (SE) across 6 unlockable sectors.

const COLS := 28
const ROWS := 22
const DEFAULT_START_CELL := Vector2i(12, 12)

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
	{"label": "WONMART ROOF", "cell": Vector2i(7, 10), "lift": 24.0, "sector_id": 3},
	{"label": "MAIN ENTRANCE", "cell": Vector2i(11, 12), "lift": 0.0, "sector_id": 1},
	{"label": "MAIN GATE", "cell": Vector2i(16, 12), "lift": 0.0, "sector_id": 1},
	{"label": "FRONT STREET", "cell": Vector2i(18, 10), "lift": 0.0, "sector_id": 1},
	{"label": "PARKING LOT", "cell": Vector2i(8, 19), "lift": 0.0, "sector_id": 2},
	{"label": "SIDE STREET", "cell": Vector2i(8, 1), "lift": 0.0, "sector_id": 4},
	{"label": "STORAGE", "cell": Vector2i(24, 3), "lift": 22.0, "sector_id": 5},
	{"label": "SUBSTATION", "cell": Vector2i(24, 16), "lift": 10.0, "sector_id": 6},
]

# 22 rows x 28 chars: '1'..'6' = Sectors 1..6
const SECTOR_GRID := [
	"4444444444444444455555555555",
	"4444444444444444455555555555",
	"4444444444444444455555555555",
	"4444444444444444455555555555",
	"4444444444444444455555555555",
	"4444333333333334455555555555",
	"4444333333333334455555555555",
	"4444333333333334455555555555",
	"4444333333111111455555555555",
	"4444333333111111111166666666",
	"4444333333111111111166666666",
	"4444333333111111111166666666",
	"4444333333111111111166666666",
	"4444333333111111111166666666",
	"4444333333111111111166666666",
	"4444333333222222211166666666",
	"2222333333222222266666666666",
	"2222222222222222266666666666",
	"2222222222222222266666666666",
	"2222222222222222266666666666",
	"2222222222222222266666666666",
	"2222222222222222266666666666",
]

# 22 rows x 28 chars:
# . = Asphalt (Elev 0)         , = Sidewalk (Elev 0)       = = Main Road (Elev 0)
# ^ = Crate/Dock (Elev 1)      K = Cart Kiosk (Elev 1)     L = Ladder Access (Elev 1)
# R = Roof Perch (Elev 2)      M = Roof Core/HVAC (Wall)   # = Solid Wall / Fence
# D = Clearable Debris         E = Enemy Spawn Entrance
const TERRAIN_GRID := [
	"========E=========E=..^....E",
	"====================.RRRRRR.",
	"====================.RMMMMR.",
	"#..##############===.RMMMMR.",
	".^...D...^......#===LRRRRRR.",
	"..^.RRRRRRRRRRR.#===.RRRRRR.",
	".D..RRMMMMMMMRR.#===..^..D..",
	"....RRRRRRRRRRR.#==========E",
	".^..RRMMRRL.,,D.#===========",
	"..D.RRMMRR.,^..,#===########",
	"E...RRMMRR,,,.D.#===#..^...#",
	"..^.RRMMRR,,,,,,.===...^..D#",
	"....RRMMRR,,,,,,.==E..^....#",
	".^..RRMMRR,,,D...===.#..###.",
	"..D.RRMMRR.D^..^#===#..####.",
	"....RRMMRR.,,.^D.===#.^####.",
	"..^.RRRRRR...D...===#..####E",
	"..D......^..KK..#===#.^###.#",
	".....^.....KK...#===#..D...#",
	"..^....D.....^..#===#..^.^.#",
	"................#===#......#",
	"....^...E....^..#=E=###..###",
]


static func sector_char_to_id(ch: String) -> int:
	return int(ch)


static func build_tiles() -> Dictionary:
	var tiles: Dictionary = {}
	for row in range(ROWS):
		var sector_row: String = String(SECTOR_GRID[row])
		var terrain_row: String = String(TERRAIN_GRID[row])
		for col in range(COLS):
			var cell := Vector2i(col, row)
			var sector_id := sector_char_to_id(sector_row.substr(col, 1))
			var terrain: String = terrain_row.substr(col, 1)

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
