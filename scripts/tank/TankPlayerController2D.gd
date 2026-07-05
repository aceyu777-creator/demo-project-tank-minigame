class_name TankPlayerController2D
extends Node

## Simple keyboard controller. Keep input outside TankChassis2D.

@export var chassis_path: NodePath = NodePath("..")
@export var turret_path: NodePath = NodePath("../TurretSystem")
@export var enabled: bool = true
@export var show_input_debug: bool = true
@export var boost_key: Key = KEY_SHIFT
@export var main_fire_key: Key = KEY_J
@export var machine_fire_key: Key = KEY_K
@export var secondary_fire_key: Key = KEY_L
@export var face_left_key: Key = KEY_Q
@export var face_right_key: Key = KEY_E
@export var aim_up_key: Key = KEY_Z
@export var aim_down_key: Key = KEY_X
@export var stabilizer_toggle_key: Key = KEY_H
@export var suspension_jump_key: Key = KEY_C
@export var turret_down_press_key: Key = KEY_S
@export var turret_lift_key: Key = KEY_W
@export_group("Recoil Tuning")
@export var recoil_tuning_enabled: bool = true
@export var recoil_torque_increase_key: Key = KEY_T
@export var recoil_torque_decrease_key: Key = KEY_R
@export var recoil_torque_fine_increase_key: Key = KEY_G
@export var recoil_torque_fine_decrease_key: Key = KEY_F
@export var recoil_torque_reset_key: Key = KEY_Y
@export var recoil_torque_step: float = 50.0
@export var recoil_torque_fine_step: float = 5.0
@export var recoil_torque_default: float = 6.5
@export var recoil_torque_min: float = 0.0
@export var recoil_torque_max: float = 500.0
@export var recoil_tuning_label_time: float = 1.4
@export_group("Mechanical Stop Tuning")
@export var stop_tuning_enabled: bool = true
@export var stop_strength_increase_key: Key = KEY_P
@export var stop_strength_decrease_key: Key = KEY_O
@export var stop_strength_fine_increase_key: Key = KEY_M
@export var stop_strength_fine_decrease_key: Key = KEY_N
@export var stop_strength_reset_key: Key = KEY_B
@export var stop_strength_step: float = 1.0
@export var stop_strength_fine_step: float = 0.2
@export var stop_strength_default: float = 1.0
@export var stop_strength_min: float = 0.0
@export var stop_strength_max: float = 12.0
@export_group("Posture Recovery Tuning")
@export var posture_recovery_tuning_enabled: bool = true
@export var posture_recovery_increase_key: Key = KEY_I
@export var posture_recovery_decrease_key: Key = KEY_U
@export var posture_recovery_reset_key: Key = KEY_V
@export var posture_recovery_step: float = 2.0
@export var posture_recovery_default: float = 3.0
@export var posture_recovery_min: float = 1.0
@export var posture_recovery_max: float = 30.0
@export_group("Road Wheel Weight Tuning")
@export var wheel_weight_tuning_enabled: bool = true
@export var wheel_weight_increase_key: Key = KEY_KP_8
@export var wheel_weight_decrease_key: Key = KEY_KP_2
@export var wheel_weight_fine_increase_key: Key = KEY_KP_9
@export var wheel_weight_fine_decrease_key: Key = KEY_KP_3
@export var wheel_weight_reset_key: Key = KEY_KP_5
@export var wheel_weight_step: float = 2.0
@export var wheel_weight_fine_step: float = 0.4
@export var wheel_weight_default: float = 1.0
@export var wheel_weight_min: float = 0.2
@export var wheel_weight_max: float = 20.0
@export_group("Live Motion Tuning Panel")
@export var live_motion_tuning_enabled: bool = true
@export var live_motion_tuning_show_on_start: bool = true
@export var live_motion_tuning_toggle_key: Key = KEY_F2
@export var live_motion_tuning_next_key: Key = KEY_DOWN
@export var live_motion_tuning_previous_key: Key = KEY_UP
@export var live_motion_tuning_decrease_key: Key = KEY_COMMA
@export var live_motion_tuning_increase_key: Key = KEY_PERIOD
@export var live_motion_tuning_reset_key: Key = KEY_BACKSPACE
@export var live_motion_tuning_fast_multiplier: float = 8.0
@export var live_motion_tuning_fine_multiplier: float = 0.2
@export_group("Mouse Drag Debug")
@export var mouse_drag_enabled: bool = true
@export var mouse_drag_direct_follow: bool = true
@export var mouse_drag_button: MouseButton = MOUSE_BUTTON_LEFT
@export var mouse_drag_pick_radius: float = 150.0
@export var mouse_drag_stiffness: float = 980000.0
@export var mouse_drag_damping: float = 85000.0
@export var mouse_drag_max_force: float = 22000000.0
@export var mouse_drag_angular_damping: float = 260000.0
@export_range(0.0, 1.0, 0.01) var mouse_drag_release_velocity_scale: float = 0.65
@export var mouse_drag_max_release_speed: float = 1400.0

var _stabilizer_key_was_pressed: bool = false
var _jump_key_was_pressed: bool = false
var _recoil_reset_key_was_pressed: bool = false
var _stop_reset_key_was_pressed: bool = false
var _is_mouse_dragging: bool = false
var _mouse_drag_button_was_pressed: bool = false
var _mouse_drag_local_grab_point: Vector2 = Vector2.ZERO
var _mouse_drag_previous_position: Vector2 = Vector2.ZERO
var _mouse_drag_velocity: Vector2 = Vector2.ZERO
var _recoil_tuning_label_left: float = 0.0
var _stop_tuning_label_left: float = 0.0
var _posture_tuning_label_left: float = 0.0
var _wheel_weight_label_left: float = 0.0
var _recoil_tuning_layer: CanvasLayer
var _recoil_tuning_panel: PanelContainer
var _recoil_tuning_label: Label
var _stop_strength: float = 1.0
var _posture_recovery_strength: float = 3.0
var _wheel_weight_strength: float = 1.0
var _stop_tuning_initialized: bool = false
var _posture_reset_key_was_pressed: bool = false
var _wheel_weight_reset_key_was_pressed: bool = false
var _main_cannon_1_was_pressed: bool = false
var _main_cannon_2_was_pressed: bool = false
var _main_cannon_3_was_pressed: bool = false
var _base_track_rolling_drag_rate: float = 1.0
var _base_drivetrain_engine_brake_rate: float = 1.0
var _base_track_static_grip_rate: float = 1.0
var _base_engine_hold_force: float = 1.0
var _base_engine_hold_angular_damping: float = 1.0
var _live_motion_tuning_visible: bool = true
var _live_motion_selected_index: int = 0
var _live_motion_toggle_was_pressed: bool = false
var _live_motion_next_was_pressed: bool = false
var _live_motion_previous_was_pressed: bool = false
var _live_motion_reset_was_pressed: bool = false
var _live_motion_defaults: Dictionary = {}

@onready var chassis: TankChassis2D = get_node_or_null(chassis_path) as TankChassis2D
@onready var turret: TankTurret2D = get_node_or_null(turret_path) as TankTurret2D


func _ready() -> void:
	_live_motion_tuning_visible = live_motion_tuning_enabled and live_motion_tuning_show_on_start
	_posture_recovery_strength = clampf(posture_recovery_default, posture_recovery_min, posture_recovery_max)
	_wheel_weight_strength = clampf(wheel_weight_default, wheel_weight_min, wheel_weight_max)
	if chassis != null:
		_apply_posture_recovery_strength()
		_apply_wheel_weight_strength()
	_rebuild_recoil_tuning_label()


func _physics_process(delta: float) -> void:
	if chassis == null or not enabled:
		return

	_update_mouse_drag_state()
	if _is_mouse_dragging:
		_apply_mouse_drag(delta)
	_update_recoil_tuning(delta)
	_update_stop_tuning(delta)
	_update_posture_recovery_tuning(delta)
	_update_wheel_weight_tuning(delta)
	_update_live_motion_tuning(delta)

	var right := Input.get_action_strength("ui_right")
	var left := Input.get_action_strength("ui_left")

	# Read physical keys too, so the demo works even if the Input Map is empty
	# or the keyboard layout is not the expected one.
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		right = 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		left = 1.0

	chassis.set_throttle(right - left)
	chassis.set_brake(1.0 if Input.is_physical_key_pressed(KEY_SPACE) else 0.0)
	chassis.set_boost(1.0 if Input.is_physical_key_pressed(boost_key) else 0.0)
	var jump_pressed: bool = Input.is_physical_key_pressed(suspension_jump_key)
	var turret_down_pressed: bool = Input.is_physical_key_pressed(turret_down_press_key)
	var turret_lift_pressed: bool = Input.is_physical_key_pressed(turret_lift_key)
	var recoil_brace_strength := 0.0
	if jump_pressed:
		recoil_brace_strength += 0.5
	if turret_down_pressed:
		recoil_brace_strength += 0.5
	if turret_lift_pressed:
		recoil_brace_strength -= 0.5
	if chassis.has_method("set_recoil_brace"):
		chassis.call("set_recoil_brace", clampf(recoil_brace_strength, -1.0, 1.0))
	chassis.set_jump_charge(1.0 if jump_pressed else 0.0)
	if _jump_key_was_pressed and not jump_pressed:
		chassis.trigger_suspension_jump()
	_jump_key_was_pressed = jump_pressed
	if Input.is_physical_key_pressed(face_left_key):
		chassis.set_facing_direction(-1.0)
		if turret != null:
			turret.set_facing_direction(-1.0)
	if Input.is_physical_key_pressed(face_right_key):
		chassis.set_facing_direction(1.0)
		if turret != null:
			turret.set_facing_direction(1.0)

	if turret != null:
		var stabilizer_pressed := Input.is_physical_key_pressed(stabilizer_toggle_key)
		if stabilizer_pressed and not _stabilizer_key_was_pressed:
			turret.toggle_main_stabilizer()
		_stabilizer_key_was_pressed = stabilizer_pressed

		var aim_up: float = 1.0 if Input.is_physical_key_pressed(aim_up_key) else 0.0
		var aim_down: float = 1.0 if Input.is_physical_key_pressed(aim_down_key) else 0.0
		turret.set_aim_input(aim_down - aim_up)
		var turret_down_press: float = 1.0 if turret_down_pressed else 0.0
		var turret_lift: float = 1.0 if turret_lift_pressed else 0.0
		turret.set_turret_down_press(turret_down_press - turret_lift)
		_handle_weapon_test_keys()
		if Input.is_physical_key_pressed(main_fire_key) or (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not _is_mouse_dragging):
			turret.fire_main_cannon()
		if Input.is_physical_key_pressed(machine_fire_key):
			turret.fire_machine_gun()
		if Input.is_physical_key_pressed(secondary_fire_key) or (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not _is_mouse_dragging):
			turret.fire_secondary_launcher()


func _update_recoil_tuning(delta: float) -> void:
	if not recoil_tuning_enabled or chassis == null:
		_recoil_tuning_label_left = maxf(_recoil_tuning_label_left - delta, 0.0)
		_update_recoil_tuning_label()
		return
	_recoil_tuning_label_left = maxf(_recoil_tuning_label_left - delta, 0.0)
	var delta_scale := 0.0
	if Input.is_physical_key_pressed(recoil_torque_increase_key):
		delta_scale += recoil_torque_step * delta
	if Input.is_physical_key_pressed(recoil_torque_decrease_key):
		delta_scale -= recoil_torque_step * delta
	if Input.is_physical_key_pressed(recoil_torque_fine_increase_key):
		delta_scale += recoil_torque_fine_step * delta
	if Input.is_physical_key_pressed(recoil_torque_fine_decrease_key):
		delta_scale -= recoil_torque_fine_step * delta
	if not is_zero_approx(delta_scale):
		chassis.recoil_torque_scale = clampf(chassis.recoil_torque_scale + delta_scale, recoil_torque_min, recoil_torque_max)
		_recoil_tuning_label_left = recoil_tuning_label_time
	var recoil_reset_pressed := Input.is_physical_key_pressed(recoil_torque_reset_key)
	if recoil_reset_pressed and not _recoil_reset_key_was_pressed:
		chassis.recoil_torque_scale = clampf(recoil_torque_default, recoil_torque_min, recoil_torque_max)
		_recoil_tuning_label_left = recoil_tuning_label_time
	_recoil_reset_key_was_pressed = recoil_reset_pressed
	_update_recoil_tuning_label()


func _rebuild_recoil_tuning_label() -> void:
	if _recoil_tuning_label != null and is_instance_valid(_recoil_tuning_label):
		return
	_recoil_tuning_layer = CanvasLayer.new()
	_recoil_tuning_layer.name = "RecoilTuningLayer"
	_recoil_tuning_layer.layer = 4096
	_recoil_tuning_panel = PanelContainer.new()
	_recoil_tuning_panel.name = "LiveMotionTuningPanel"
	_recoil_tuning_panel.position = Vector2(520.0, 12.0)
	_recoil_tuning_panel.size = Vector2(420.0, 310.0)
	_recoil_tuning_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02, 0.025, 0.02, 0.78)
	style.border_color = Color(1.0, 0.86, 0.35, 0.95)
	style.set_border_width_all(2)
	style.set_content_margin(SIDE_LEFT, 8.0)
	style.set_content_margin(SIDE_TOP, 8.0)
	style.set_content_margin(SIDE_RIGHT, 8.0)
	style.set_content_margin(SIDE_BOTTOM, 8.0)
	_recoil_tuning_panel.add_theme_stylebox_override("panel", style)
	_recoil_tuning_label = Label.new()
	_recoil_tuning_label.name = "RecoilTuningLabel"
	_recoil_tuning_label.size = Vector2(404.0, 294.0)
	_recoil_tuning_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_recoil_tuning_label.add_theme_font_size_override("font_size", 13)
	_recoil_tuning_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.5, 1.0))
	var ui_parent: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	ui_parent.add_child(_recoil_tuning_layer)
	_recoil_tuning_layer.add_child(_recoil_tuning_panel)
	_recoil_tuning_panel.add_child(_recoil_tuning_label)
	_update_recoil_tuning_label()


func _update_recoil_tuning_label() -> void:
	if _recoil_tuning_label == null or not is_instance_valid(_recoil_tuning_label):
		return
	_recoil_tuning_label.visible = _live_motion_tuning_visible or (show_input_debug and (recoil_tuning_enabled or stop_tuning_enabled or posture_recovery_tuning_enabled or wheel_weight_tuning_enabled or _recoil_tuning_label_left > 0.0 or _stop_tuning_label_left > 0.0 or _posture_tuning_label_left > 0.0 or _wheel_weight_label_left > 0.0))
	if _recoil_tuning_panel != null and is_instance_valid(_recoil_tuning_panel):
		_recoil_tuning_panel.visible = _recoil_tuning_label.visible
	if not _recoil_tuning_label.visible:
		return
	if chassis == null:
		_recoil_tuning_label.text = "Live motion tuning panel\nController UI is alive, but chassis_path is not resolved."
		return
	if _live_motion_tuning_visible:
		_recoil_tuning_label.text = _get_live_motion_tuning_text()
		return
	_recoil_tuning_label.text = "Recoil torque: %.2f\nR/T -/+%.1f   F/G -/+%.1f   Y reset\nStop weight: %.2fx\nO/P -/+%.1f   N/M -/+%.1f   B reset\nPosture recovery: %.2fx\nU/I -/+%.1f   V reset\nRoad wheel weight: %.2fx\nNumpad 2/8 coarse   3/9 fine   5 reset" % [
		chassis.recoil_torque_scale,
		recoil_torque_step,
		recoil_torque_fine_step,
		_stop_strength,
		stop_strength_step,
		stop_strength_fine_step,
		_posture_recovery_strength,
		posture_recovery_step,
		_wheel_weight_strength
	]


func _update_live_motion_tuning(delta: float) -> void:
	if not live_motion_tuning_enabled or chassis == null:
		_live_motion_tuning_visible = false
		_update_recoil_tuning_label()
		return
	_capture_live_motion_defaults()

	var toggle_pressed: bool = Input.is_physical_key_pressed(live_motion_tuning_toggle_key)
	if toggle_pressed and not _live_motion_toggle_was_pressed:
		_live_motion_tuning_visible = not _live_motion_tuning_visible
	_live_motion_toggle_was_pressed = toggle_pressed

	if not _live_motion_tuning_visible:
		_update_recoil_tuning_label()
		return

	var item_count: int = _get_live_motion_tuning_count()
	if item_count <= 0:
		_update_recoil_tuning_label()
		return

	var next_pressed: bool = Input.is_physical_key_pressed(live_motion_tuning_next_key)
	if next_pressed and not _live_motion_next_was_pressed:
		_live_motion_selected_index = (_live_motion_selected_index + 1) % item_count
	_live_motion_next_was_pressed = next_pressed

	var previous_pressed: bool = Input.is_physical_key_pressed(live_motion_tuning_previous_key)
	if previous_pressed and not _live_motion_previous_was_pressed:
		_live_motion_selected_index = (_live_motion_selected_index - 1 + item_count) % item_count
	_live_motion_previous_was_pressed = previous_pressed

	var reset_pressed: bool = Input.is_physical_key_pressed(live_motion_tuning_reset_key)
	if reset_pressed and not _live_motion_reset_was_pressed:
		_set_live_motion_tuning_value(_live_motion_selected_index, _get_live_motion_default(_live_motion_selected_index))
	_live_motion_reset_was_pressed = reset_pressed

	var direction: float = 0.0
	if Input.is_physical_key_pressed(live_motion_tuning_increase_key):
		direction += 1.0
	if Input.is_physical_key_pressed(live_motion_tuning_decrease_key):
		direction -= 1.0
	if direction != 0.0:
		var multiplier: float = 1.0
		if Input.is_physical_key_pressed(KEY_SHIFT):
			multiplier *= live_motion_tuning_fast_multiplier
		if Input.is_physical_key_pressed(KEY_CTRL):
			multiplier *= live_motion_tuning_fine_multiplier
		var current_value: float = _get_live_motion_tuning_value(_live_motion_selected_index)
		var step: float = _get_live_motion_tuning_step(_live_motion_selected_index)
		_set_live_motion_tuning_value(_live_motion_selected_index, current_value + direction * step * multiplier * maxf(delta, 0.016))
	_update_recoil_tuning_label()


func _get_live_motion_tuning_count() -> int:
	return 11


func _get_live_motion_tuning_name(index: int) -> String:
	match index:
		0:
			return "stabilization_angular_damping_ratio"
		1:
			return "stopped_posture_strength_multiplier"
		2:
			return "stopped_posture_damping_multiplier"
		3:
			return "drivetrain_engine_brake_rate"
		4:
			return "drivetrain_reverse_brake_rate"
		5:
			return "track_static_grip_rate"
		6:
			return "track_rolling_drag_rate"
		7:
			return "engine_hold_force"
		8:
			return "engine_hold_angular_damping"
		9:
			return "engine_stats.acceleration"
		10:
			return "engine_stats.engine_power"
	return "unknown"


func _get_live_motion_tuning_value(index: int) -> float:
	if chassis == null:
		return 0.0
	match index:
		0:
			return chassis.stabilization_angular_damping_ratio
		1:
			return chassis.stopped_posture_strength_multiplier
		2:
			return chassis.stopped_posture_damping_multiplier
		3:
			return chassis.drivetrain_engine_brake_rate
		4:
			return chassis.drivetrain_reverse_brake_rate
		5:
			return chassis.track_static_grip_rate
		6:
			return chassis.track_rolling_drag_rate
		7:
			return chassis.engine_hold_force
		8:
			return chassis.engine_hold_angular_damping
		9:
			return chassis.engine_stats.acceleration if chassis.engine_stats != null else 0.0
		10:
			return chassis.engine_stats.engine_power if chassis.engine_stats != null else 0.0
	return 0.0


func _set_live_motion_tuning_value(index: int, value: float) -> void:
	if chassis == null:
		return
	match index:
		0:
			chassis.stabilization_angular_damping_ratio = clampf(value, 0.0, 2.0)
		1:
			chassis.stopped_posture_strength_multiplier = clampf(value, 1.0, 40.0)
		2:
			chassis.stopped_posture_damping_multiplier = clampf(value, 1.0, 50.0)
		3:
			chassis.drivetrain_engine_brake_rate = clampf(value, 0.0, 30.0)
		4:
			chassis.drivetrain_reverse_brake_rate = clampf(value, 0.0, 30.0)
		5:
			chassis.track_static_grip_rate = clampf(value, 0.0, 50.0)
		6:
			chassis.track_rolling_drag_rate = clampf(value, 0.0, 10.0)
		7:
			chassis.engine_hold_force = clampf(value, 0.0, 6000000.0)
		8:
			chassis.engine_hold_angular_damping = clampf(value, 0.0, 500000.0)
		9:
			if chassis.engine_stats != null:
				chassis.engine_stats.acceleration = clampf(value, 0.1, 8.0)
		10:
			if chassis.engine_stats != null:
				chassis.engine_stats.engine_power = clampf(value, 1000.0, 8000000.0)


func _get_live_motion_tuning_step(index: int) -> float:
	match index:
		0:
			return 0.02
		1, 2:
			return 0.25
		3, 4, 5:
			return 0.5
		6:
			return 0.05
		7:
			return 50000.0
		8:
			return 2000.0
		9:
			return 0.05
		10:
			return 50000.0
	return 1.0


func _capture_live_motion_defaults() -> void:
	if not _live_motion_defaults.is_empty() or chassis == null:
		return
	for index in range(_get_live_motion_tuning_count()):
		_live_motion_defaults[index] = _get_live_motion_tuning_value(index)


func _get_live_motion_default(index: int) -> float:
	if _live_motion_defaults.has(index):
		return float(_live_motion_defaults[index])
	return _get_live_motion_tuning_value(index)


func _get_live_motion_tuning_text() -> String:
	var lines := PackedStringArray()
	lines.append("Live motion tuning panel")
	lines.append("F2 hide/show | Up/Down select | , decrease | . increase")
	lines.append("Shift = fast | Ctrl = fine | Backspace = reset selected")
	lines.append("Current values:")
	for index in range(_get_live_motion_tuning_count()):
		var prefix: String = "> " if index == _live_motion_selected_index else "  "
		lines.append("%s%s = %.4f" % [prefix, _get_live_motion_tuning_name(index), _get_live_motion_tuning_value(index)])
	lines.append("")
	lines.append("Tip: reduce acceleration/engine_power for less launch squat; raise stopped posture + damping for stronger stop dip/recovery.")
	return "\n".join(lines)


func _update_stop_tuning(delta: float) -> void:
	if chassis == null:
		return
	_capture_stop_tuning_baseline()
	if not stop_tuning_enabled:
		_stop_tuning_label_left = maxf(_stop_tuning_label_left - delta, 0.0)
		_update_recoil_tuning_label()
		return
	_stop_tuning_label_left = maxf(_stop_tuning_label_left - delta, 0.0)
	var delta_strength := 0.0
	if Input.is_physical_key_pressed(stop_strength_increase_key):
		delta_strength += stop_strength_step * delta
	if Input.is_physical_key_pressed(stop_strength_decrease_key):
		delta_strength -= stop_strength_step * delta
	if Input.is_physical_key_pressed(stop_strength_fine_increase_key):
		delta_strength += stop_strength_fine_step * delta
	if Input.is_physical_key_pressed(stop_strength_fine_decrease_key):
		delta_strength -= stop_strength_fine_step * delta
	if not is_zero_approx(delta_strength):
		_stop_strength = clampf(_stop_strength + delta_strength, stop_strength_min, stop_strength_max)
		_apply_stop_tuning_strength()
		_stop_tuning_label_left = recoil_tuning_label_time
	var stop_reset_pressed := Input.is_physical_key_pressed(stop_strength_reset_key)
	if stop_reset_pressed and not _stop_reset_key_was_pressed:
		_stop_strength = clampf(stop_strength_default, stop_strength_min, stop_strength_max)
		_apply_stop_tuning_strength()
		_stop_tuning_label_left = recoil_tuning_label_time
	_stop_reset_key_was_pressed = stop_reset_pressed
	_update_recoil_tuning_label()


func _capture_stop_tuning_baseline() -> void:
	if _stop_tuning_initialized or chassis == null:
		return
	_stop_tuning_initialized = true
	_stop_strength = clampf(stop_strength_default, stop_strength_min, stop_strength_max)
	_base_track_rolling_drag_rate = chassis.track_rolling_drag_rate
	_base_drivetrain_engine_brake_rate = chassis.drivetrain_engine_brake_rate
	_base_track_static_grip_rate = chassis.track_static_grip_rate
	_base_engine_hold_force = chassis.engine_hold_force
	_base_engine_hold_angular_damping = chassis.engine_hold_angular_damping
	_apply_stop_tuning_strength()


func _apply_stop_tuning_strength() -> void:
	if chassis == null:
		return
	chassis.track_rolling_drag_rate = _base_track_rolling_drag_rate * _stop_strength
	chassis.drivetrain_engine_brake_rate = _base_drivetrain_engine_brake_rate * _stop_strength
	chassis.track_static_grip_rate = _base_track_static_grip_rate * _stop_strength
	chassis.engine_hold_force = _base_engine_hold_force * _stop_strength
	chassis.engine_hold_angular_damping = _base_engine_hold_angular_damping * _stop_strength


func _update_posture_recovery_tuning(delta: float) -> void:
	if chassis == null:
		return
	_posture_tuning_label_left = maxf(_posture_tuning_label_left - delta, 0.0)
	if not posture_recovery_tuning_enabled:
		_update_recoil_tuning_label()
		return
	var delta_strength := 0.0
	if Input.is_physical_key_pressed(posture_recovery_increase_key):
		delta_strength += posture_recovery_step * delta
	if Input.is_physical_key_pressed(posture_recovery_decrease_key):
		delta_strength -= posture_recovery_step * delta
	if not is_zero_approx(delta_strength):
		_posture_recovery_strength = clampf(_posture_recovery_strength + delta_strength, posture_recovery_min, posture_recovery_max)
		_apply_posture_recovery_strength()
		_posture_tuning_label_left = recoil_tuning_label_time
	var posture_reset_pressed := Input.is_physical_key_pressed(posture_recovery_reset_key)
	if posture_reset_pressed and not _posture_reset_key_was_pressed:
		_posture_recovery_strength = clampf(posture_recovery_default, posture_recovery_min, posture_recovery_max)
		_apply_posture_recovery_strength()
		_posture_tuning_label_left = recoil_tuning_label_time
	_posture_reset_key_was_pressed = posture_reset_pressed
	_update_recoil_tuning_label()


func _apply_posture_recovery_strength() -> void:
	if chassis == null:
		return
	chassis.stopped_posture_recovery_enabled = true
	chassis.stopped_posture_strength_multiplier = _posture_recovery_strength
	chassis.stopped_posture_damping_multiplier = _posture_recovery_strength * 1.35


func _update_wheel_weight_tuning(delta: float) -> void:
	if chassis == null:
		return
	_apply_wheel_weight_strength()
	_wheel_weight_label_left = maxf(_wheel_weight_label_left - delta, 0.0)
	if not wheel_weight_tuning_enabled:
		_update_recoil_tuning_label()
		return
	var delta_strength := 0.0
	if Input.is_physical_key_pressed(wheel_weight_increase_key):
		delta_strength += wheel_weight_step * delta
	if Input.is_physical_key_pressed(wheel_weight_decrease_key):
		delta_strength -= wheel_weight_step * delta
	if Input.is_physical_key_pressed(wheel_weight_fine_increase_key):
		delta_strength += wheel_weight_fine_step * delta
	if Input.is_physical_key_pressed(wheel_weight_fine_decrease_key):
		delta_strength -= wheel_weight_fine_step * delta
	if not is_zero_approx(delta_strength):
		_wheel_weight_strength = clampf(_wheel_weight_strength + delta_strength, wheel_weight_min, wheel_weight_max)
		_apply_wheel_weight_strength()
		_wheel_weight_label_left = recoil_tuning_label_time
	var wheel_reset_pressed := Input.is_physical_key_pressed(wheel_weight_reset_key)
	if wheel_reset_pressed and not _wheel_weight_reset_key_was_pressed:
		_wheel_weight_strength = clampf(wheel_weight_default, wheel_weight_min, wheel_weight_max)
		_apply_wheel_weight_strength()
		_wheel_weight_label_left = recoil_tuning_label_time
	_wheel_weight_reset_key_was_pressed = wheel_reset_pressed
	_update_recoil_tuning_label()


func _apply_wheel_weight_strength() -> void:
	if chassis == null:
		return
	var suspension_points := chassis.get_node_or_null("SuspensionPoints")
	if suspension_points == null:
		return
	for child in suspension_points.get_children():
		var wheel := child as WheelSuspension2D
		if wheel == null or wheel.wheel_role != WheelSuspension2D.WheelRole.ROAD:
			continue
		wheel.visual_follow_speed = 18.0 * _wheel_weight_strength
		wheel.visual_compress_speed = 180.0 * _wheel_weight_strength
		wheel.visual_extend_speed = 120.0 * _wheel_weight_strength
		wheel.visual_compression_scale = 1.08 + (_wheel_weight_strength - 1.0) * 0.08
		wheel.track_visual_clearance = maxf(0.5, 2.0 / sqrt(maxf(_wheel_weight_strength, 0.2)))


func _update_mouse_drag_state() -> void:
	if not mouse_drag_enabled or chassis == null:
		_is_mouse_dragging = false
		_mouse_drag_button_was_pressed = false
		return

	var button_pressed: bool = Input.is_mouse_button_pressed(mouse_drag_button)
	if button_pressed:
		if not _mouse_drag_button_was_pressed and _is_mouse_over_chassis():
			_is_mouse_dragging = true
			_mouse_drag_local_grab_point = chassis.to_local(chassis.get_global_mouse_position())
			_mouse_drag_previous_position = chassis.global_position
			_mouse_drag_velocity = Vector2.ZERO
	else:
		if _is_mouse_dragging and mouse_drag_direct_follow:
			chassis.linear_velocity = _mouse_drag_velocity.limit_length(maxf(mouse_drag_max_release_speed, 1.0)) * mouse_drag_release_velocity_scale
		_is_mouse_dragging = false
	_mouse_drag_button_was_pressed = button_pressed


func _is_mouse_over_chassis() -> bool:
	var mouse_position: Vector2 = chassis.get_global_mouse_position()
	return mouse_position.distance_to(chassis.global_position) <= maxf(mouse_drag_pick_radius, 1.0)


func _apply_mouse_drag(delta: float) -> void:
	if mouse_drag_direct_follow:
		_apply_direct_mouse_drag(delta)
	else:
		_apply_mouse_drag_force(delta)


func _apply_direct_mouse_drag(delta: float) -> void:
	if delta <= 0.0:
		return

	var grab_global: Vector2 = chassis.to_global(_mouse_drag_local_grab_point)
	var target_global: Vector2 = chassis.get_global_mouse_position()
	var desired_origin: Vector2 = chassis.global_position + (target_global - grab_global)
	_mouse_drag_velocity = (desired_origin - _mouse_drag_previous_position) / delta
	chassis.global_position = desired_origin
	chassis.linear_velocity = Vector2.ZERO
	chassis.angular_velocity = move_toward(chassis.angular_velocity, 0.0, maxf(mouse_drag_angular_damping / maxf(chassis.mass, 1.0), 1.0) * delta)
	chassis.sleeping = false
	_mouse_drag_previous_position = desired_origin


func _apply_mouse_drag_force(delta: float) -> void:
	if delta <= 0.0:
		return

	var grab_global: Vector2 = chassis.to_global(_mouse_drag_local_grab_point)
	var target_global: Vector2 = chassis.get_global_mouse_position()
	var offset_from_center: Vector2 = grab_global - chassis.global_position
	var point_velocity: Vector2 = chassis.linear_velocity + Vector2(-chassis.angular_velocity * offset_from_center.y, chassis.angular_velocity * offset_from_center.x)
	var displacement: Vector2 = target_global - grab_global
	var drag_force: Vector2 = displacement * mouse_drag_stiffness - point_velocity * mouse_drag_damping
	drag_force = drag_force.limit_length(maxf(mouse_drag_max_force, 1.0))
	chassis.apply_force(drag_force, offset_from_center)
	chassis.apply_torque(-chassis.angular_velocity * mouse_drag_angular_damping)


func _handle_weapon_test_keys() -> void:
	# 1-3 switch the installed main cannon. J / mouse left fires the selected cannon.
	var cannon_1_pressed := Input.is_physical_key_pressed(KEY_1)
	var cannon_2_pressed := Input.is_physical_key_pressed(KEY_2)
	var cannon_3_pressed := Input.is_physical_key_pressed(KEY_3)
	if cannon_1_pressed and not _main_cannon_1_was_pressed:
		turret.set_main_cannon_index(0)
	if cannon_2_pressed and not _main_cannon_2_was_pressed:
		turret.set_main_cannon_index(1)
	if cannon_3_pressed and not _main_cannon_3_was_pressed:
		turret.set_main_cannon_index(2)
	_main_cannon_1_was_pressed = cannon_1_pressed
	_main_cannon_2_was_pressed = cannon_2_pressed
	_main_cannon_3_was_pressed = cannon_3_pressed
	if Input.is_physical_key_pressed(KEY_4):
		turret.fire_secondary_launcher_variant(0)
	if Input.is_physical_key_pressed(KEY_5):
		turret.fire_secondary_launcher_variant(1)
	if Input.is_physical_key_pressed(KEY_6):
		turret.fire_secondary_launcher_variant(2)
	if Input.is_physical_key_pressed(KEY_7):
		turret.fire_machine_gun_variant(0)
	if Input.is_physical_key_pressed(KEY_8):
		turret.fire_machine_gun_variant(1)
	if Input.is_physical_key_pressed(KEY_9):
		turret.fire_machine_gun_variant(2)


func _exit_tree() -> void:
	if chassis != null:
		chassis.set_throttle(0.0)
		chassis.set_brake(0.0)
		chassis.set_boost(0.0)
		chassis.set_jump_charge(0.0)
	if turret != null:
		turret.set_aim_input(0.0)
		turret.set_turret_down_press(0.0)
	if _recoil_tuning_layer != null and is_instance_valid(_recoil_tuning_layer):
		_recoil_tuning_layer.queue_free()
