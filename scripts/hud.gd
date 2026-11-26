extends CanvasLayer
class_name GameHUD
## Touch HUD: health, hotbar, action buttons, joystick and debug info.

var player: Player = null

var _health_bar: ProgressBar
var _health_label: Label
var _debug_label: Label
var _selected_label: Label
var _hotbar: HBoxContainer
var _slot_buttons: Array[Button] = []

func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_build_health(root)
	_build_debug(root)
	_build_hotbar(root)
	_build_actions(root)
	_build_joystick(root)

	Globals.health_changed.connect(_on_health_changed)
	Globals.inventory_changed.connect(_refresh_hotbar)
	if player != null:
		Globals.health_changed.emit(player.health, Globals.MAX_HEALTH)
	_refresh_hotbar()

func _build_health(root: Control) -> void:
	_health_bar = ProgressBar.new()
	_health_bar.position = Vector2(16, 16)
	_health_bar.size = Vector2(220, 24)
	_health_bar.min_value = 0
	_health_bar.max_value = Globals.MAX_HEALTH
	_health_bar.value = Globals.MAX_HEALTH
	_health_bar.show_percentage = false
	root.add_child(_health_bar)

	_health_label = Label.new()
	_health_label.position = Vector2(24, 18)
	_health_label.add_theme_font_size_override("font_size", 14)
	_health_label.add_theme_color_override("font_color", Color(1, 1, 1))
	root.add_child(_health_label)

func _build_debug(root: Control) -> void:
	_debug_label = Label.new()
	_debug_label.position = Vector2(16, 48)
	_debug_label.add_theme_font_size_override("font_size", 13)
	_debug_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	root.add_child(_debug_label)

	_selected_label = Label.new()
	_selected_label.position = Vector2(16, 100)
	_selected_label.add_theme_font_size_override("font_size", 14)
	_selected_label.add_theme_color_override("font_color", Color(1, 1, 0.7))
	root.add_child(_selected_label)

func _build_hotbar(root: Control) -> void:
	_hotbar = HBoxContainer.new()
	_hotbar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hotbar.offset_left = -270
	_hotbar.offset_right = 270
	_hotbar.offset_top = -74
	_hotbar.offset_bottom = -14
	_hotbar.alignment = BoxContainer.ALIGNMENT_CENTER
	_hotbar.add_theme_constant_override("separation", 4)
	root.add_child(_hotbar)

	for i in Player.HOTBAR.size():
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(50, 54)
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(_on_slot_pressed.bind(i))
		_hotbar.add_child(btn)
		_slot_buttons.append(btn)

func _build_actions(root: Control) -> void:
	var actions := VBoxContainer.new()
	actions.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.offset_left = -140
	actions.offset_right = -16
	actions.offset_top = -240
	actions.offset_bottom = -16
	actions.add_theme_constant_override("separation", 10)
	root.add_child(actions)

	var jump := _make_button("JUMP")
	jump.pressed.connect(_on_jump_pressed)
	actions.add_child(jump)

	var brk := _make_button("BREAK")
	brk.pressed.connect(_on_break_pressed)
	actions.add_child(brk)

	var place := _make_button("PLACE")
	place.pressed.connect(_on_place_pressed)
	actions.add_child(place)

func _make_button(text_value: String) -> Button:
	var btn := Button.new()
	btn.text = text_value
	btn.custom_minimum_size = Vector2(120, 60)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 18)
	return btn

func _build_joystick(root: Control) -> void:
	var joy := TouchJoystick.new()
	joy.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joy.offset_left = 16
	joy.offset_right = 236
	joy.offset_top = -236
	joy.offset_bottom = -16
	joy.moved.connect(_on_joystick_moved)
	root.add_child(joy)

func _process(_delta: float) -> void:
	if player == null:
		return
	_debug_label.text = "FPS: %d\nPos: (%d, %d)\nHealth: %d/%d" % [
		Engine.get_frames_per_second(),
		int(player.global_position.x),
		int(player.global_position.y),
		player.health,
		Globals.MAX_HEALTH,
	]
	_selected_label.text = "Selected: %s (%d)" % [
		Globals.tile_name(player.selected_tile()),
		int(player.inventory.get(player.selected_tile(), 0)),
	]

func _refresh_hotbar() -> void:
	if player == null:
		return
	for i in _slot_buttons.size():
		var tile_type: int = Player.HOTBAR[i]
		var count := int(player.inventory.get(tile_type, 0))
		var btn := _slot_buttons[i]
		btn.text = "%s\n%d" % [Globals.tile_name(tile_type).substr(0, 5), count]
		var col := Globals.tile_color(tile_type)
		btn.add_theme_color_override("font_color", col.lightened(0.35))
		if i == player.selected_index:
			btn.modulate = Color(1.0, 1.0, 0.55)
		else:
			btn.modulate = Color(1, 1, 1)

func _on_slot_pressed(index: int) -> void:
	if player == null:
		return
	player.select_index(index)
	_refresh_hotbar()

func _on_jump_pressed() -> void:
	if player != null:
		player.request_jump()

func _on_break_pressed() -> void:
	if player != null:
		player.request_break()

func _on_place_pressed() -> void:
	if player != null:
		player.request_place()

func _on_joystick_moved(dir: Vector2) -> void:
	if player != null:
		player.set_move_input(dir)

func _on_health_changed(current: int, maximum: int) -> void:
	_health_bar.max_value = maximum
	_health_bar.value = current
	_health_label.text = "HP %d / %d" % [current, maximum]
