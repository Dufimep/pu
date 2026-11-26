extends Node2D
## Entry point: builds the world, player and HUD at runtime.

var world: World
var player: Player
var hud: GameHUD

func _ready() -> void:
	world = World.new()
	world.name = "World"
	add_child(world)

	player = Player.new()
	player.name = "Player"
	player.world = world
	add_child(player)
	player.global_position = world.get_spawn_position()

	var cam := Camera2D.new()
	cam.name = "Camera"
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 10.0
	cam.zoom = Vector2(2.0, 2.0)
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = Globals.WORLD_W * Globals.TILE_SIZE
	cam.limit_bottom = Globals.WORLD_H * Globals.TILE_SIZE
	player.add_child(cam)
	cam.make_current()

	hud = GameHUD.new()
	hud.name = "HUD"
	hud.player = player
	add_child(hud)

	Globals.health_changed.emit(player.health, Globals.MAX_HEALTH)
