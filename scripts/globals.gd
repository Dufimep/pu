extends Node
class_name GameGlobals
## Global constants, enums and signals for Terraria Polish.

const TILE_SIZE: int = 16
const WORLD_W: int = 400
const WORLD_H: int = 220
const SURFACE_Y: int = 60

const GRAVITY: float = 1400.0
const MOVE_SPEED: float = 130.0
const JUMP_VELOCITY: float = -430.0
const MAX_FALL_SPEED: float = 900.0
const REACH_TILES: int = 6
const MAX_HEALTH: int = 100

const ATLAS_COLS: int = 7
const ATLAS_PATH: String = "res://assets/tile_atlas.png"

enum TileType {
	AIR = -1,
	DIRT = 0,
	GRASS = 1,
	STONE = 2,
	WOOD = 3,
	COPPER = 4,
	IRON = 5,
	GOLD = 6,
	AMETHYST = 7,
	TOPAZ = 8,
	SAND = 9,
	CLAY = 10,
	MUD = 11,
	ASH = 12,
	OBSIDIAN = 13,
	HELLSTONE = 14,
}

## Signals
signal health_changed(current: int, maximum: int)
signal inventory_changed()
signal tile_changed(tile_pos: Vector2i, tile_type: int)

## Returns atlas cell (col,row) for a tile type, or (-1,-1) for air.
static func atlas_coords(tile: int) -> Vector2i:
	match tile:
		TileType.DIRT: return Vector2i(0, 0)
		TileType.GRASS: return Vector2i(1, 0)
		TileType.STONE: return Vector2i(2, 0)
		TileType.WOOD: return Vector2i(3, 0)
		TileType.COPPER: return Vector2i(4, 0)
		TileType.IRON: return Vector2i(5, 0)
		TileType.GOLD: return Vector2i(6, 0)
		TileType.AMETHYST: return Vector2i(0, 1)
		TileType.TOPAZ: return Vector2i(1, 1)
		TileType.SAND: return Vector2i(2, 1)
		TileType.CLAY: return Vector2i(3, 1)
		TileType.MUD: return Vector2i(4, 1)
		TileType.ASH: return Vector2i(5, 1)
		TileType.OBSIDIAN: return Vector2i(6, 1)
		TileType.HELLSTONE: return Vector2i(5, 2)
		_: return Vector2i(-1, -1)

static func tile_name(tile: int) -> String:
	match tile:
		TileType.DIRT: return "Dirt"
		TileType.GRASS: return "Grass"
		TileType.STONE: return "Stone"
		TileType.WOOD: return "Wood"
		TileType.COPPER: return "Copper"
		TileType.IRON: return "Iron"
		TileType.GOLD: return "Gold"
		TileType.AMETHYST: return "Amethyst"
		TileType.TOPAZ: return "Topaz"
		TileType.SAND: return "Sand"
		TileType.CLAY: return "Clay"
		TileType.MUD: return "Mud"
		TileType.ASH: return "Ash"
		TileType.OBSIDIAN: return "Obsidian"
		TileType.HELLSTONE: return "Hellstone"
		_: return "Air"

static func tile_color(tile: int) -> Color:
	match tile:
		TileType.DIRT: return Color(0.45, 0.30, 0.16)
		TileType.GRASS: return Color(0.28, 0.55, 0.20)
		TileType.STONE: return Color(0.50, 0.50, 0.50)
		TileType.WOOD: return Color(0.62, 0.43, 0.24)
		TileType.COPPER: return Color(0.80, 0.45, 0.22)
		TileType.IRON: return Color(0.72, 0.68, 0.62)
		TileType.GOLD: return Color(0.95, 0.82, 0.25)
		TileType.AMETHYST: return Color(0.68, 0.35, 0.88)
		TileType.TOPAZ: return Color(0.98, 0.60, 0.15)
		TileType.SAND: return Color(0.86, 0.78, 0.52)
		TileType.CLAY: return Color(0.55, 0.33, 0.38)
		TileType.MUD: return Color(0.36, 0.27, 0.20)
		TileType.ASH: return Color(0.24, 0.24, 0.24)
		TileType.OBSIDIAN: return Color(0.16, 0.09, 0.22)
		TileType.HELLSTONE: return Color(0.55, 0.16, 0.08)
		_: return Color(0, 0, 0, 0)

static func is_solid_type(tile: int) -> bool:
	return tile != TileType.AIR
