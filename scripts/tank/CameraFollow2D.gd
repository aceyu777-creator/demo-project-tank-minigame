class_name CameraFollow2D
extends Camera2D

@export var target_path: NodePath
@export var follow_speed: float = 8.0
@export var look_ahead: Vector2 = Vector2(80.0, 20.0)
@export_group("Zoom Controls")
@export var zoom_controls_enabled: bool = true
@export var zoom_step: float = 0.12
@export var min_zoom: float = 0.35
@export var max_zoom: float = 3.0
@export var zoom_smooth_speed: float = 12.0
@export var mouse_wheel_zoom_enabled: bool = true
@export var mouse_anchor_hold_time: float = 0.18

var _zoom_in_was_pressed: bool = false
var _zoom_out_was_pressed: bool = false
var _target_zoom_value: float = 1.0
var _zoom_anchor_screen: Vector2 = Vector2.ZERO
var _zoom_anchor_world: Vector2 = Vector2.ZERO
var _zoom_anchor_timer: float = 0.0

@onready var target: Node2D = get_node_or_null(target_path)


func _ready() -> void:
	_target_zoom_value = clampf(zoom.x, min_zoom, max_zoom)
	zoom = Vector2(_target_zoom_value, _target_zoom_value)


func _unhandled_input(event: InputEvent) -> void:
	if not zoom_controls_enabled or not mouse_wheel_zoom_enabled:
		return
	var mouse_event := event as InputEventMouseButton
	if mouse_event == null or not mouse_event.pressed:
		return
	if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_request_zoom_delta(zoom_step, mouse_event.position)
		get_viewport().set_input_as_handled()
	elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_request_zoom_delta(-zoom_step, mouse_event.position)
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if target == null:
		return

	_handle_zoom_input()
	_update_zoom(delta)

	var desired_position := target.global_position + look_ahead
	if _zoom_anchor_timer > 0.0:
		_zoom_anchor_timer = maxf(_zoom_anchor_timer - delta, 0.0)
		desired_position = _get_anchor_camera_position()
	global_position = global_position.lerp(desired_position, clampf(delta * follow_speed, 0.0, 1.0))


func _handle_zoom_input() -> void:
	if not zoom_controls_enabled:
		_zoom_in_was_pressed = false
		_zoom_out_was_pressed = false
		return

	var zoom_in_pressed: bool = Input.is_physical_key_pressed(KEY_PLUS) or Input.is_physical_key_pressed(KEY_KP_ADD) or Input.is_physical_key_pressed(KEY_EQUAL)
	var zoom_out_pressed: bool = Input.is_physical_key_pressed(KEY_MINUS) or Input.is_physical_key_pressed(KEY_KP_SUBTRACT)
	if zoom_in_pressed and not _zoom_in_was_pressed:
		_request_zoom_delta(zoom_step, get_viewport_rect().size * 0.5)
	elif zoom_out_pressed and not _zoom_out_was_pressed:
		_request_zoom_delta(-zoom_step, get_viewport_rect().size * 0.5)
	_zoom_in_was_pressed = zoom_in_pressed
	_zoom_out_was_pressed = zoom_out_pressed


func _request_zoom_delta(delta_zoom: float, screen_position: Vector2) -> void:
	_capture_zoom_anchor(screen_position)
	_target_zoom_value = clampf(_target_zoom_value + delta_zoom, min_zoom, max_zoom)
	_zoom_anchor_timer = mouse_anchor_hold_time


func _capture_zoom_anchor(screen_position: Vector2) -> void:
	_zoom_anchor_screen = screen_position
	_zoom_anchor_world = _screen_to_world_at_zoom(screen_position, zoom.x)


func _update_zoom(delta: float) -> void:
	var next_zoom: float = lerpf(zoom.x, _target_zoom_value, clampf(delta * zoom_smooth_speed, 0.0, 1.0))
	zoom = Vector2(next_zoom, next_zoom)


func _get_anchor_camera_position() -> Vector2:
	var screen_center := get_viewport_rect().size * 0.5
	return _zoom_anchor_world - (_zoom_anchor_screen - screen_center) / maxf(zoom.x, 0.001)


func _screen_to_world_at_zoom(screen_position: Vector2, zoom_value: float) -> Vector2:
	var screen_center := get_viewport_rect().size * 0.5
	return global_position + (screen_position - screen_center) / maxf(zoom_value, 0.001)
