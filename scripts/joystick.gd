extends Control
class_name TouchJoystick
## On-screen virtual joystick for touch input.

signal moved(direction: Vector2)

const RADIUS: float = 78.0
const DEADZONE: float = 0.12

var _touch_index: int = -1
var _center: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO
var _active: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_begin(event.position)
		elif not event.pressed and event.index == _touch_index:
			_end()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update(event.position)
	elif event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_begin(event.position)
		elif not event.pressed and _active:
			_end()
	elif event is InputEventMouseMotion and _active:
		_update(event.position)

func _begin(pos: Vector2) -> void:
	_active = true
	_center = pos
	_knob = pos
	moved.emit(Vector2.ZERO)
	queue_redraw()

func _update(pos: Vector2) -> void:
	var offset := pos - _center
	if offset.length() > RADIUS:
		offset = offset.normalized() * RADIUS
	_knob = _center + offset
	var strength := offset.length() / RADIUS
	var dir := Vector2.ZERO
	if strength > DEADZONE:
		dir = offset.normalized() * ((strength - DEADZONE) / (1.0 - DEADZONE))
	moved.emit(dir)
	queue_redraw()

func _end() -> void:
	_touch_index = -1
	_active = false
	moved.emit(Vector2.ZERO)
	queue_redraw()

func _draw() -> void:
	var base := _center if _active else size * 0.5
	draw_circle(base, RADIUS, Color(1, 1, 1, 0.10))
	draw_arc(base, RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 2.0)
	var knob := _knob if _active else base
	draw_circle(knob, 34.0, Color(1, 1, 1, 0.28))
	draw_arc(knob, 34.0, 0.0, TAU, 32, Color(1, 1, 1, 0.55), 2.0)
