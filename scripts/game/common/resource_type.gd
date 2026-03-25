extends Object
class_name ResourceType

enum Type {
	NONE = 0,
	WATER = 1,
	WOOD = 2,
	OIL = 3,
	FIRE = 4,
	COSMIC = 5
}

static func enum_to_string(t: int) -> String:
	match t:
		Type.WATER: return "Water"
		Type.WOOD: return "Wood"
		Type.OIL: return "Oil"
		Type.FIRE: return "Fire"
		Type.COSMIC: return "Cosmic"
		_ : return "None"

static func to_tile_id(t: int) -> int:
	return t
