extends CharacterBody2D
class_name Player
## Platformer player with grid-based collision, mining and building.

const TILE: int = 16
const BODY_SIZE := Vector2(12.0, 26.0)
const HOTBAR: Array[int] = [
	GameGlobals.TileType.DIRT,
	GameGlobals.TileType.GRASS,
	GameGlobals.TileType.STONE,
	GameGlobals.TileType.WOOD,
	GameGlobals.TileType.SAND,
	GameGlobals.TileType.CLAY,
	GameGlobals.TileType.COPPER,
	GameGlobals.TileType.IRON,
	GameGlobals.TileType.GOLD,
	GameGlobals.TileType.AMETHYST,
]

var world: World = null
var on_ground := false
var facing := 1
var health: int = Globals.MAX_HEALTH
var selected_index: int = 0
var inventory: Dictionary = {}

var _touch_dir: float = 0.0
var _want_jump: bool = false
var _coyote: float = 0.0
var _jump_buffer: float = 0.0
var _using_mouse: bool = false

func _ready() -> void:
	inventory = {
		Globals.TileType.DIRT: 50,
		Globals.TileType.GRASS: 30,
		Globals.TileType.STONE: 50,
		Globals.TileType.WOOD: 40,
		Globals.TileType.SAND: 20,
		Globals.TileType.CLAY: 20,
	}
	queue_redraw()

func selected_tile() -> int:
	return HOTBAR[clampi(selected_index, 0, HOTBAR.size() - 1)]

func select_index(index: int) -> void:
	selected_index = clampi(index, 0, HOTBAR.size() - 1)

func set_move_input(dir: Vector2) -> void:
	_touch_dir = clampf(dir.x, -1.0, 1.0)

func request_jump() -> void:
	_want_jump = true

func request_break() -> void:
	_do_break()

func request_place() -> void:
	_do_place()

func _physics_process(delta: float) -> void:
	var keyboard := Input.get_axis("ui_left", "ui_right")
	var move := clampf(keyboard + _touch_dir, -1.0, 1.0)
	if absf(move) > 0.01:
		facing = 1 if move > 0.0 else -1
		if is_equal_approx(_touch_dir, 0.0):
			pass

	if Input.is_action_just_pressed("ui_accept"):
		_want_jump = true

	velocity.x = move * Globals.MOVE_SPEED
	velocity.y = minf(velocity.y + Globals.GRAVITY * delta, Globals.MAX_FALL_SPEED)

	# Coyote time + jump buffering.
	if on_ground:
		_coyote = 0.10
	else:
		_coyote -= delta
	if _want_jump:
		_jump_buffer = 0.12
		_want_jump = false
	else:
		_jump_buffer -= delta
	if _jump_buffer > 0.0 and _coyote > 0.0:
		velocity.y = Globals.JUMP_VELOCITY
		_jump_buffer = 0.0
		_coyote = 0.0
		on_ground = false

	_move_x(velocity.x * delta)
	on_ground = false
	_move_y(velocity.y * delta)

	if global_position.y > Globals.WORLD_H * TILE + 200:
		_respawn()

func _move_x(amount: float) -> void:
	var remaining := absf(amount)
	var dir := signf(amount)
	while remaining > 0.001:
		var step := minf(2.0, remaining) * dir
		global_position.x += step
		if _collides():
			global_position.x -= step
			velocity.x = 0.0
			return
		remaining -= 2.0

func _move_y(amount: float) -> void:
	var remaining := absf(amount)
	var dir := signf(amount)
	while remaining > 0.001:
		var step := minf(2.0, remaining) * dir
		global_position.y += step
		if _collides():
			global_position.y -= step
			if dir > 0.0:
				on_ground = true
			velocity.y = 0.0
			return
		remaining -= 2.0

func _collides() -> bool:
	if world == null:
		return false
	var rect := Rect2(global_position - BODY_SIZE * 0.5, BODY_SIZE)
	var x0 := floori(rect.position.x / TILE)
	var x1 := floori((rect.end.x - 0.01) / TILE)
	var y0 := floori(rect.position.y / TILE)
	var y1 := floori((rect.end.y - 0.01) / TILE)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if world.is_solid(tx, ty):
				return true
	return false

func _aim_tile() -> Vector2i:
	var target: Vector2
	if _using_mouse:
		target = get_global_mouse_position()
	else:
		target = global_position + Vector2(float(facing) * TILE * 2.5, 6.0)
	var offset := target - global_position
	var max_reach := float(Globals.REACH_TILES * TILE)
	if offset.length() > max_reach:
		target = global_position + offset.normalized() * max_reach
	return world.world_to_tile(target)

func _do_break() -> void:
	if world == null:
		return
	var tp := _aim_tile()
	var center := Vector2(tp.x * TILE + TILE / 2, tp.y * TILE + TILE / 2)
	if center.distance_to(global_position) > float(Globals.REACH_TILES * TILE) + TILE:
		return
	var broken := world.break_tile(center)
	if broken != Globals.TileType.AIR:
		inventory[broken] = int(inventory.get(broken, 0)) + 1
		Globals.inventory_changed.emit()

func _do_place() -> void:
	if world == null:
		return
	var tile_type := selected_tile()
	var count := int(inventory.get(tile_type, 0))
	if count <= 0:
		return
	var tp := _aim_tile()
	var center := Vector2(tp.x * TILE + TILE / 2, tp.y * TILE + TILE / 2)
	if center.distance_to(global_position) > float(Globals.REACH_TILES * TILE) + TILE:
		return
	if world.place_tile(center, tile_type):
		inventory[tile_type] = count - 1
		Globals.inventory_changed.emit()

func take_damage(amount: int) -> void:
	health = maxi(health - amount, 0)
	Globals.health_changed.emit(health, Globals.MAX_HEALTH)
	if health <= 0:
		_respawn()

func heal(amount: int) -> void:
	health = mini(health + amount, Globals.MAX_HEALTH)
	Globals.health_changed.emit(health, Globals.MAX_HEALTH)

func _respawn() -> void:
	if world != null:
		global_position = world.get_spawn_position()
	velocity = Vector2.ZERO
	health = Globals.MAX_HEALTH
	Globals.health_changed.emit(health, Globals.MAX_HEALTH)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_using_mouse = true
	elif event is InputEventMouseButton and event.pressed:
		_using_mouse = true
		if event.button_index == MOUSE_BUTTON_LEFT:
			_do_break()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_do_place()

func _draw() -> void:
	var body := Rect2(-BODY_SIZE.x * 0.5, -BODY_SIZE.y * 0.5, BODY_SIZE.x, BODY_SIZE.y)
	draw_rect(body, Color(0.22, 0.42, 0.85))
	var head := Rect2(-6.0, -BODY_SIZE.y * 0.5, 12.0, 9.0)
	draw_rect(head, Color(0.95, 0.78, 0.6))
	var eye_x := 2.0 if facing > 0 else -4.0
	draw_rect(Rect2(eye_x, -11.0, 2.0, 2.0), Color(0.1, 0.1, 0.1))
	var arm_x := 6.0 if facing > 0 else -8.0
	draw_rect(Rect2(arm_x, -3.0, 2.0, 10.0), Color(0.16, 0.32, 0.7))
