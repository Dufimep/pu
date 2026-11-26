extends Node2D
class_name World
## Procedural tile world with drawing + break/place support.

const TILE: int = 16
const ATLAS := preload("res://assets/tile_atlas.png")

var tiles: PackedInt32Array = PackedInt32Array()
var _last_view: Rect2i = Rect2i()

func _ready() -> void:
	_generate()

func _generate() -> void:
	tiles.resize(Globals.WORLD_W * Globals.WORLD_H)
	tiles.fill(Globals.TileType.AIR)

	var height_noise := FastNoiseLite.new()
	height_noise.seed = 1337
	height_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	height_noise.frequency = 0.012

	var cave_noise := FastNoiseLite.new()
	cave_noise.seed = 4242
	cave_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	cave_noise.frequency = 0.06

	var rng := RandomNumberGenerator.new()
	rng.seed = 2026

	for x in Globals.WORLD_W:
		var surface: int = Globals.SURFACE_Y + int(height_noise.get_noise_1d(float(x)) * 10.0)
		for y in Globals.WORLD_H:
			var t: int = Globals.TileType.AIR
			if y > surface:
				t = Globals.TileType.DIRT if y <= surface + 4 else Globals.TileType.STONE
				if y > surface + 6 and cave_noise.get_noise_2d(float(x), float(y)) > 0.42:
					t = Globals.TileType.AIR
				elif t == Globals.TileType.STONE:
					var r: float = rng.randf()
					if r < 0.020:
						t = Globals.TileType.COPPER
					elif r < 0.035:
						t = Globals.TileType.IRON
					elif r < 0.043:
						t = Globals.TileType.GOLD
					elif r < 0.048:
						t = Globals.TileType.AMETHYST
					elif r < 0.052:
						t = Globals.TileType.TOPAZ
					elif y > Globals.WORLD_H - 30 and r < 0.070:
						t = Globals.TileType.HELLSTONE
			elif y == surface:
				t = Globals.TileType.GRASS
			_set_raw(x, y, t)
	queue_redraw()

func get_spawn_position() -> Vector2:
	var x: int = Globals.WORLD_W / 2
	var y: int = Globals.SURFACE_Y
	while y < Globals.WORLD_H and not is_solid(x, y):
		y += 1
	return Vector2(float(x * TILE + TILE / 2), float((y - 2) * TILE))

func in_bounds(tx: int, ty: int) -> bool:
	return tx >= 0 and tx < Globals.WORLD_W and ty >= 0 and ty < Globals.WORLD_H

func get_tile(tx: int, ty: int) -> int:
	if not in_bounds(tx, ty):
		return Globals.TileType.AIR
	return tiles[ty * Globals.WORLD_W + tx]

func is_solid(tx: int, ty: int) -> bool:
	if not in_bounds(tx, ty):
		return false
	return tiles[ty * Globals.WORLD_W + tx] != Globals.TileType.AIR

func is_solid_world(world_pos: Vector2) -> bool:
	return is_solid(floori(world_pos.x / TILE), floori(world_pos.y / TILE))

func world_to_tile(world_pos: Vector2) -> Vector2i:
	return Vector2i(floori(world_pos.x / TILE), floori(world_pos.y / TILE))

func _set_raw(tx: int, ty: int, tile_type: int) -> void:
	if not in_bounds(tx, ty):
		return
	tiles[ty * Globals.WORLD_W + tx] = tile_type

func set_tile(tx: int, ty: int, tile_type: int) -> void:
	if not in_bounds(tx, ty):
		return
	_set_raw(tx, ty, tile_type)
	Globals.tile_changed.emit(Vector2i(tx, ty), tile_type)
	queue_redraw()

## Breaks the tile at world position, returns the broken tile type or AIR.
func break_tile(world_pos: Vector2) -> int:
	var tp := world_to_tile(world_pos)
	var current := get_tile(tp.x, tp.y)
	if current == Globals.TileType.AIR:
		return Globals.TileType.AIR
	set_tile(tp.x, tp.y, Globals.TileType.AIR)
	return current

## Places a tile if the target is empty and touches a solid neighbour.
func place_tile(world_pos: Vector2, tile_type: int) -> bool:
	if tile_type == Globals.TileType.AIR:
		return false
	var tp := world_to_tile(world_pos)
	if not in_bounds(tp.x, tp.y) or is_solid(tp.x, tp.y):
		return false
	var has_neighbour := is_solid(tp.x + 1, tp.y) or is_solid(tp.x - 1, tp.y) \
		or is_solid(tp.x, tp.y + 1) or is_solid(tp.x, tp.y - 1)
	if not has_neighbour:
		return false
	set_tile(tp.x, tp.y, tile_type)
	return true

func _visible_tile_rect() -> Rect2i:
	var vp := get_viewport()
	if vp == null:
		return Rect2i(0, 0, Globals.WORLD_W, Globals.WORLD_H)
	var vis := vp.get_visible_rect()
	var inv := vp.get_canvas_transform().affine_inverse()
	var top_left: Vector2 = inv * vis.position
	var bottom_right: Vector2 = inv * vis.end
	var tx0: int = floori(top_left.x / TILE) - 1
	var ty0: int = floori(top_left.y / TILE) - 1
	var tx1: int = floori(bottom_right.x / TILE) + 1
	var ty1: int = floori(bottom_right.y / TILE) + 1
	tx0 = clampi(tx0, 0, Globals.WORLD_W - 1)
	ty0 = clampi(ty0, 0, Globals.WORLD_H - 1)
	tx1 = clampi(tx1, 0, Globals.WORLD_W - 1)
	ty1 = clampi(ty1, 0, Globals.WORLD_H - 1)
	return Rect2i(tx0, ty0, tx1 - tx0 + 1, ty1 - ty0 + 1)

func _process(_delta: float) -> void:
	var r := _visible_tile_rect()
	if r != _last_view:
		_last_view = r
		queue_redraw()

func _draw() -> void:
	var view := _visible_tile_rect()
	for ty in range(view.position.y, view.position.y + view.size.y):
		for tx in range(view.position.x, view.position.x + view.size.x):
			var t := get_tile(tx, ty)
			if t == Globals.TileType.AIR:
				continue
			var cell := Globals.atlas_coords(t)
			if cell.x < 0:
				continue
			var src := Rect2(cell.x * TILE, cell.y * TILE, TILE, TILE)
			var dst := Rect2(tx * TILE, ty * TILE, TILE, TILE)
			draw_texture_rect_region(ATLAS, dst, src)
