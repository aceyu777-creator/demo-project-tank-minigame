class_name TankChassis2D
extends RigidBody2D

## 2D tracked tank chassis built from raycast suspension samples.
## Attach this script to a RigidBody2D.

const WheelSuspensionScript := preload("res://scripts/tank/WheelSuspension2D.gd")
const TRACK_LINK_TEXTURE := preload("res://assets/tank/player/track_link.png")
const ARMOR_PLATE_TEXTURE := preload("res://assets/tank/player/armor_plate.png")

@export var engine_stats: TankEngineStats
@export var equipment_mass_kg: float = 0.0:
	set(value):
		equipment_mass_kg = maxf(value, 0.0)
		if is_inside_tree():
			_apply_config()
@export var weapon_equipment_mass_kg: float = 0.0:
	set(value):
		weapon_equipment_mass_kg = maxf(value, 0.0)
		if is_inside_tree():
			_apply_config()
@export var chassis_config: TankChassisConfig:
	set(value):
		chassis_config = value
		if is_inside_tree():
			_apply_config()

@export var suspension_points_path: NodePath = NodePath("SuspensionPoints")
@export var lower_track_line_path: NodePath = NodePath("TrackVisual/LowerTrackLine")
@export var track_outline_path: NodePath = NodePath("TrackVisual/TrackOutline")
@export var track_fill_path: NodePath = NodePath("TrackVisual/TrackFill")
@export var body_visual_path: NodePath = NodePath("BodyVisual")
@export var auto_create_wheels_from_config: bool = false
@export var engine_enabled: bool = true
@export var debug_draw_enabled: bool = false
@export var prevent_rollover: bool = true
@export_range(0.0, 1.4, 0.01) var max_body_tilt: float = 0.62
@export var boost_power_multiplier: float = 2.5
@export var boost_max_speed_multiplier: float = 2.5
@export_group("Equipment Load")
@export_range(0.0, 2.0, 0.01) var equipment_load_power_penalty: float = 0.85
@export_range(0.0, 2.0, 0.01) var equipment_load_speed_penalty: float = 0.45
@export_range(0.0, 2.0, 0.01) var equipment_load_jump_penalty: float = 0.55
@export_range(0.1, 1.0, 0.01) var equipment_load_min_power_scale: float = 0.55
@export_range(0.1, 1.0, 0.01) var equipment_load_min_speed_scale: float = 0.68
@export_range(0.1, 1.0, 0.01) var equipment_load_min_jump_scale: float = 0.62
@export_group("")
@export var idle_engine_rpm: float = 3000.0
@export var drive_engine_rpm: float = 6000.0
@export var boost_engine_rpm: float = 25000.0
@export var rpm_rise_rate: float = 56000.0
@export var rpm_fall_rate: float = 22000.0
@export var track_speed_at_drive_rpm: float = 220.0
@export var hard_max_speed_limit_enabled: bool = false
@export_range(0.1, 1.0, 0.01) var track_power_fade_start_ratio: float = 0.86
@export var track_overspeed_drag_rate: float = 0.95
@export_range(0.0, 1.0, 0.01) var track_visual_rpm_bias: float = 0.82
@export var direction_change_speed_threshold: float = 45.0
@export var reverse_drive_brake_multiplier: float = 0.72
@export var throttle_response_when_reversing: float = 0.35
@export var track_teeth_enabled: bool = true
@export var track_teeth_spacing: float = 12.0
@export var track_teeth_length: float = 7.0
@export var track_teeth_color: Color = Color(0.1, 0.105, 0.1, 1.0)
@export var track_links_wire_enabled: bool = false
@export var track_link_texture_enabled: bool = true
@export var track_link_texture_tint: Color = Color.WHITE
@export var track_link_texture_offset: Vector2 = Vector2.ZERO
@export var track_link_count: int = 0
@export var track_link_wire_width: float = 1.2
@export var track_slack: float = 5.0
@export var track_bottom_slack: float = 2.0
@export var track_contact_sampling_enabled: bool = true
@export_range(0.0, 1.5, 0.01) var track_contact_start_ratio: float = 0.92
@export var track_contact_extra_length: float = 10.0
@export_range(0.0, 1.0, 0.01) var track_visual_ground_follow_ratio: float = 0.22
@export var track_visual_max_ground_follow: float = 5.0
@export var slip_enabled: bool = true
@export_range(0.0, 1.0, 0.01) var slip_threshold: float = 0.62
@export_range(0.0, 1.0, 0.01) var slip_force_loss: float = 0.45
@export var slip_track_scroll_boost: float = 260.0
@export var draw_track_effect_lines: bool = false
@export var slip_color: Color = Color(0.62, 0.56, 0.42, 0.9)
@export var brake_track_lock_threshold: float = 0.2
@export var brake_slide_friction: float = 0.055
@export var brake_skid_color: Color = Color(0.16, 0.15, 0.13, 0.95)
@export var engine_shake_enabled: bool = true
@export var idle_shake_strength: float = 0.35
@export var throttle_shake_strength: float = 1.6
@export var boost_shake_strength: float = 2.2
@export var slip_shake_strength: float = 1.4
@export var rpm_shake_strength: float = 3.4
@export var engine_shake_frequency: float = 34.0
@export var engine_physics_shake_force: float = 22.0
@export_range(0.0, 1.0, 0.01) var engine_to_armor_shake_ratio: float = 0.5
@export var engine_shake_multiplier: float = 1.0
@export var engine_to_body_shake_delay: float = 0.2
@export var engine_to_track_shake_delay: float = 0.08
@export_range(0.0, 1.0, 0.01) var engine_to_track_shake_ratio: float = 0.35
@export_range(0.0, 1.0, 0.01) var engine_to_physics_shake_ratio: float = 0.22
@export_range(0.0, 1.0, 0.01) var engine_shared_visual_shake_ratio: float = 0.1
@export var drivetrain_pulse_strength: float = 1.0
@export var road_springs_visible: bool = true
@export var road_spring_color: Color = Color.html("#40301A")
@export var road_spring_outline_color: Color = Color.BLACK
@export var road_spring_outline_extra_width: float = 23.0
@export var road_spring_width: float = 1.5
@export var road_spring_coils: int = 5
@export var road_spring_radius: float = 5.0
@export var road_spring_top_visual_offset: Vector2 = Vector2(0.0, -5.0)
@export var road_spring_shadow_color: Color = Color(0.0, 0.0, 0.0, 0.55)
@export var road_spring_shadow_offset: Vector2 = Vector2(1.0, 1.0)
@export var road_spring_noise_visible: bool = true
@export var road_spring_noise_dark_color: Color = Color(0.12, 0.09, 0.045, 0.55)
@export var road_spring_noise_light_color: Color = Color(0.42, 0.32, 0.18, 0.42)
@export var road_spring_noise_width: float = 1.0
@export var road_spring_noise_offset: float = 0.75
@export var exhaust_port_path: NodePath = NodePath("BodyVisual/ExhaustPort")
@export var exhaust_spawn_offset: Vector2 = Vector2(40.0, 0.0)
@export var exhaust_enabled: bool = true
@export var exhaust_smoke_color: Color = Color(0.18, 0.18, 0.17, 0.72)
@export var exhaust_spawn_rate_idle: float = 7.0
@export var exhaust_spawn_rate_high_rpm: float = 38.0
@export var exhaust_particle_lifetime: float = 0.85
@export var dust_enabled: bool = true
@export var dust_color: Color = Color(0.34, 0.3, 0.22, 0.68)
@export var gravel_color: Color = Color(0.18, 0.16, 0.13, 1.0)
@export var dust_spawn_rate: float = 28.0
@export var gravel_spawn_rate: float = 12.0
@export var track_effect_speed_threshold: float = 36.0
@export var g_force_marker_enabled: bool = true
@export var g_force_reference: float = 980.0
@export var g_force_marker_origin: Vector2 = Vector2(0.0, 34.0)
@export var g_force_marker_scale: float = 9.0
@export var g_force_marker_color: Color = Color(1.0, 1.0, 1.0, 1.0)
@export var g_force_marker_outline_color: Color = Color(1.0, 0.0, 0.0, 1.0)
@export_group("Drivetrain Hold")
@export var engine_hold_enabled: bool = true
@export var engine_hold_speed_threshold: float = 70.0
@export var engine_hold_force: float = 98000.0
@export var engine_hold_min_stop_speed: float = 3.0
@export var engine_hold_angular_damping: float = 14000.0
@export var stopped_posture_recovery_enabled: bool = true
@export var stopped_posture_speed_threshold: float = 80.0
@export_range(0.0, 1.0, 0.01) var stopped_posture_throttle_threshold: float = 0.06
@export var stopped_posture_strength_multiplier: float = 3.0
@export var stopped_posture_damping_multiplier: float = 4.0
@export var track_rolling_drag_rate: float = 0.55
@export var drivetrain_engine_brake_rate: float = 2.8
@export var drivetrain_reverse_brake_rate: float = 2.2
@export var track_static_grip_speed: float = 9.0
@export var track_static_grip_rate: float = 8.0
@export_range(0.0, 1.0, 0.01) var drive_force_lever_scale: float = 1.0
@export_range(0.0, 1.5, 0.01) var mechanical_stop_force_lever_scale: float = 1.0
@export var mechanical_stop_pitch_torque_scale: float = 1.4
@export var recoil_slide_damping: float = 0.72
@export var recoil_recovery_time: float = 0.32
@export var recoil_track_release_time: float = 0.22
@export_range(0.0, 1.0, 0.01) var recoil_track_grip_ratio: float = 0.18
@export var recoil_torque_scale: float = 4.5
@export var max_recoil_torque_impulse: float = 0.0
@export var stabilization_angular_damping_ratio: float = 0.18
@export_group("Armor")
@export var armor_max_health: float = 1250.0
@export var front_armor: float = 165.0
@export var side_armor: float = 105.0
@export var rear_armor: float = 70.0
@export var armor_damage_scale: float = 0.18
@export var armor_impulse_scale: float = 0.35
@export var mobility_kill_enabled: bool = false
@export var draw_armor_bar: bool = false
@export_group("Suspension Jump")
@export var suspension_jump_enabled: bool = true
@export var suspension_jump_charge_time: float = 0.55
@export_range(0.0, 1.0, 0.01) var suspension_jump_min_charge: float = 0.18
@export var suspension_jump_impulse: float = 24000000.0
@export var suspension_jump_preload_force: float = 52000000.0
@export var suspension_jump_cooldown: float = 0.45
@export_range(0.0, 1.0, 0.01) var suspension_jump_forward_carry: float = 0.16
@export_group("Recoil Brace")
@export var recoil_brace_enabled: bool = true
@export_range(0.0, 2.0, 0.01) var recoil_brace_recoil_absorption: float = 1.1
@export var recoil_brace_downforce: float = 36000000.0
@export var recoil_brace_angular_damping: float = 420000.0
@export var recoil_brace_visual_drop: float = 5.0
@export var recoil_brace_response: float = 10.0
@export_range(0.0, 1.0, 0.01) var recoil_brace_jump_preload_scale: float = 0.25
@export_group("Landing Impact")
@export var landing_effect_enabled: bool = true
@export var landing_min_impact_speed: float = 120.0
@export var landing_visual_strength: float = 10.0
@export var landing_rebound_frequency: float = 15.0
@export var landing_rebound_decay: float = 8.0
@export var landing_body_delay: float = 0.035
@export var landing_turret_delay: float = 0.11
@export var landing_main_cannon_delay: float = 0.16
@export var landing_chassis_impulse_scale: float = 0.18
@export var landing_max_visual_offset: float = 24.0
@export var landing_height_reference: float = 220.0
@export var landing_min_height_for_bonus: float = 24.0
@export var landing_height_bonus_strength: float = 1.25
@export var landing_max_impact_amount: float = 2.5
@export_range(0.0, 1.0, 0.01) var landing_wheel_visual_compression: float = 0.35
@export_group("External Armor Plates")
@export var external_armor_enabled: bool = false
@export var external_armor_plate_count: int = 9
@export var external_armor_plate_health: float = 180.0
@export var external_armor_plate_size: Vector2 = Vector2(18.0, 24.0)
@export var external_armor_start: Vector2 = Vector2(0.0, 7.0)
@export var external_armor_spacing: float = 19.0
@export var external_armor_color: Color = Color(0.47, 0.28, 0.13, 1.0)
@export var external_armor_outline_color: Color = Color(0.16, 0.09, 0.04, 1.0)
@export var external_armor_swing_strength: float = 0.028
@export var external_armor_swing_stiffness: float = 34.0
@export var external_armor_swing_damping: float = 8.5
@export var external_armor_hit_radius: float = 18.0
@export_range(0.0, 1.0, 0.01) var external_armor_damage_absorption: float = 0.78
@export var armor_drop_enabled: bool = true
@export var armor_drop_lifetime: float = 8.0
@export var armor_drop_impulse_scale: float = 0.015
@export_group("Hanging Chain Armor")
@export var chain_armor_enabled: bool = false
@export var chain_armor_count: int = 9
@export var chain_armor_segments: int = 4
@export var chain_armor_health: float = 90.0
@export var chain_armor_start: Vector2 = Vector2(0.0, 17.0)
@export var chain_armor_spacing: float = 18.0
@export var chain_armor_link_length: float = 8.0
@export var chain_armor_link_radius: float = 2.7
@export var chain_armor_bottom_plate_size: Vector2 = Vector2(10.0, 8.0)
@export var chain_armor_color: Color = Color(0.36, 0.22, 0.1, 1.0)
@export var chain_armor_line_color: Color = Color(0.18, 0.1, 0.04, 1.0)
@export var chain_armor_collision_radius: float = 7.0
@export var chain_armor_hit_radius: float = 13.0
@export_range(0.0, 1.0, 0.01) var chain_armor_damage_absorption: float = 0.52
@export_range(0.0, 1.0, 0.01) var chain_armor_velocity_damping: float = 0.92
@export var chain_armor_constraint_iterations: int = 4

var throttle_input: float = 0.0
var brake_input: float = 0.0
var boost_input: float = 0.0
var smoothed_throttle: float = 0.0
var wheels: Array[WheelSuspension2D] = []

var _grounded_wheels: Array[WheelSuspension2D] = []
var _average_ground_normal: Vector2 = Vector2.UP
var _average_ground_tangent: Vector2 = Vector2.RIGHT
var _track_scroll_offset: float = 0.0
var _drivetrain_pulse_time: float = 0.0
var _slip_amount: float = 0.0
var _slip_direction: float = 0.0
var _engine_shake_time: float = 0.0
var _engine_rpm: float = 3000.0
var _engine_shared_shake_offset: Vector2 = Vector2.ZERO
var _engine_shared_shake_rotation: float = 0.0
var _commanded_track_speed: float = 0.0
var _last_linear_velocity: Vector2 = Vector2.ZERO
var _g_force_vector: Vector2 = Vector2.ZERO
var _engine_shake_history: Array[Dictionary] = []
var _exhaust_spawn_accumulator: float = 0.0
var _dust_spawn_accumulator: float = 0.0
var _gravel_spawn_accumulator: float = 0.0
var _exhaust_particles: Array[Dictionary] = []
var _dust_particles: Array[Dictionary] = []
var _gravel_particles: Array[Dictionary] = []
var _debug_font: Font = SystemFont.new()
var _armor_health: float = 0.0
var _last_armor_hit_time: float = 0.0
var _facing_direction: float = -1.0
var _recoil_recovery_left: float = 0.0
var _recoil_track_release_left: float = 0.0
var _pending_recoil_impulse: Vector2 = Vector2.ZERO
var _pending_recoil_torque_impulse: float = 0.0
var _pending_recoil_time_left: float = 0.0
var _pending_recoil_total_time: float = 0.0
var _jump_charge_input: float = 0.0
var _jump_charge_amount: float = 0.0
var _jump_cooldown_left: float = 0.0
var _recoil_brace_input: float = 0.0
var _recoil_brace_amount: float = 0.0
var _landing_impact_amount: float = 0.0
var _landing_time: float = 999.0
var _landing_body_amount: float = 0.0
var _landing_turret_amount: float = 0.0
var _landing_main_amount: float = 0.0
var _landing_was_grounded: bool = true
var _airborne_highest_y: float = 0.0
var _last_landing_drop_distance: float = 0.0
var _external_armor_plates: Array[Dictionary] = []
var _external_armor_visual_root: Node2D
var _chain_armor_items: Array[Dictionary] = []
var _chain_armor_visual_root: Node2D
var _suspension_visual_root: Node2D
var _suspension_visual_lines: Array[Line2D] = []
var _suspension_visual_outline_lines: Array[Line2D] = []
var _suspension_visual_shadow_lines: Array[Line2D] = []
var _suspension_visual_noise_dark_lines: Array[Line2D] = []
var _suspension_visual_noise_light_lines: Array[Line2D] = []

@onready var suspension_points: Node2D = get_node_or_null(suspension_points_path)
@onready var lower_track_line: Line2D = get_node_or_null(lower_track_line_path)
@onready var track_outline: Line2D = get_node_or_null(track_outline_path)
@onready var track_fill: Polygon2D = get_node_or_null(track_fill_path)
@onready var body_visual: Node2D = get_node_or_null(body_visual_path)
@onready var exhaust_port: Node2D = get_node_or_null(exhaust_port_path)


func _ready() -> void:
	can_sleep = false
	_armor_health = armor_max_health
	_engine_rpm = idle_engine_rpm
	_last_linear_velocity = linear_velocity
	if auto_create_wheels_from_config and suspension_points != null and suspension_points.get_child_count() == 0:
		_create_wheels_from_config()
	_collect_wheels()
	_apply_config()
	_apply_visual_facing()
	_rebuild_suspension_visual_lines()
	_rebuild_external_armor_plates()
	_rebuild_chain_armor()


func _physics_process(delta: float) -> void:
	if engine_stats == null:
		engine_stats = TankEngineStats.new()
	_last_armor_hit_time = maxf(_last_armor_hit_time - delta, 0.0)
	_recoil_recovery_left = maxf(_recoil_recovery_left - delta, 0.0)
	_recoil_track_release_left = maxf(_recoil_track_release_left - delta, 0.0)
	_jump_cooldown_left = maxf(_jump_cooldown_left - delta, 0.0)

	var response: float = engine_stats.engine_response
	smoothed_throttle = move_toward(smoothed_throttle, throttle_input if engine_enabled else 0.0, response * delta)
	_update_engine_rpm(delta)
	_apply_pending_weapon_recoil(delta)
	_update_jump_charge(delta)
	_update_recoil_brace(delta)

	_sample_and_apply_suspension(delta)
	_update_landing_impact(delta)
	_apply_suspension_jump_preload(delta)
	_apply_recoil_brace_forces(delta)
	_apply_drive_and_brakes(delta)
	_update_g_force(delta)
	_update_external_armor_plates(delta)
	_update_chain_armor(delta)
	_apply_engine_shake(delta)
	_apply_stabilization(delta)
	_limit_motion()
	_update_visuals(delta)
	_update_effects(delta)

	if debug_draw_enabled or (chassis_config != null and chassis_config.debug_draw_enabled):
		queue_redraw()
	elif track_teeth_enabled or road_springs_visible or exhaust_enabled or dust_enabled or g_force_marker_enabled:
		queue_redraw()


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if not prevent_rollover:
		return

	var rotation := wrapf(state.transform.get_rotation(), -PI, PI)
	var clamped_rotation := clampf(rotation, -max_body_tilt, max_body_tilt)
	if not is_equal_approx(rotation, clamped_rotation):
		state.transform = Transform2D(clamped_rotation, state.transform.origin)
		state.angular_velocity = 0.0


func set_throttle(value: float) -> void:
	throttle_input = clampf(value, -1.0, 1.0)


func set_brake(value: float) -> void:
	brake_input = clampf(value, 0.0, 1.0)


func set_boost(value: float) -> void:
	boost_input = clampf(value, 0.0, 1.0)


func set_jump_charge(value: float) -> void:
	_jump_charge_input = clampf(value, 0.0, 1.0)


func set_recoil_brace(value: float) -> void:
	_recoil_brace_input = clampf(value, -1.0, 1.0)


func trigger_suspension_jump() -> void:
	if not suspension_jump_enabled or _jump_cooldown_left > 0.0:
		_jump_charge_amount = 0.0
		_jump_charge_input = 0.0
		return
	if _jump_charge_amount < suspension_jump_min_charge:
		_jump_charge_amount = 0.0
		_jump_charge_input = 0.0
		return

	var road_wheels: Array[WheelSuspension2D] = _get_grounded_road_wheels()
	if road_wheels.is_empty():
		_jump_charge_amount = 0.0
		_jump_charge_input = 0.0
		return

	var charge: float = clampf(_jump_charge_amount, 0.0, 1.0)
	var total_impulse: float = suspension_jump_impulse * charge * _get_equipment_jump_scale()
	var forward_boost: Vector2 = _average_ground_tangent * get_current_speed() * mass * suspension_jump_forward_carry * charge
	for wheel in road_wheels:
		var contact_offset: Vector2 = _get_track_ground_contact_global(wheel) - global_position
		var impulse: Vector2 = wheel.ground_normal.normalized() * (total_impulse / float(road_wheels.size()))
		apply_impulse(impulse + forward_boost / float(road_wheels.size()), contact_offset)

	_jump_cooldown_left = suspension_jump_cooldown
	_jump_charge_amount = 0.0
	_jump_charge_input = 0.0


func set_engine_enabled(enabled: bool) -> void:
	engine_enabled = enabled


func set_facing_direction(direction: float) -> void:
	if direction == 0.0:
		return
	_facing_direction = signf(direction)
	_apply_visual_facing()
	var turret_system := get_node_or_null("TurretSystem")
	if turret_system != null and turret_system.has_method("set_facing_direction"):
		turret_system.call("set_facing_direction", _facing_direction)
	queue_redraw()


func _apply_visual_facing() -> void:
	if body_visual != null:
		body_visual.scale.x = absf(body_visual.scale.x) * _facing_direction
	if suspension_points != null:
		suspension_points.scale.x = absf(suspension_points.scale.x)
		for child in suspension_points.get_children():
			var wheel := child as Node2D
			if wheel == null:
				continue
			if not wheel.has_meta("base_position"):
				wheel.set_meta("base_position", wheel.position)
			var base_position: Vector2 = wheel.get_meta("base_position") as Vector2
			wheel.position = Vector2(base_position.x * _facing_direction, base_position.y)
			var wheel_visual := wheel.get_node_or_null("WheelVisual") as Node2D
			if wheel_visual != null:
				wheel_visual.scale.x = absf(wheel_visual.scale.x) * _facing_direction


func get_facing_direction() -> float:
	return _facing_direction


func get_grounded_ratio() -> float:
	var suspension_wheel_count := _get_suspension_wheel_count()
	if suspension_wheel_count <= 0:
		return 0.0
	return float(_grounded_wheels.size()) / float(suspension_wheel_count)


func get_current_speed() -> float:
	var forward: Vector2 = _average_ground_tangent if not _grounded_wheels.is_empty() else Vector2.RIGHT
	return linear_velocity.dot(forward)


func get_grounded_wheel_count() -> int:
	return _grounded_wheels.size()


func get_drive_sprocket_tooth_count() -> int:
	for wheel in wheels:
		if wheel.wheel_role == WheelSuspension2D.WheelRole.DRIVE:
			return maxi(roundi(TAU * wheel.wheel_radius / maxf(track_teeth_spacing, 1.0)), 4)
	return 0


func _get_screen_aligned_tangent(tangent: Vector2) -> Vector2:
	if tangent.length_squared() <= 0.0001:
		return Vector2.RIGHT
	var aligned_tangent := tangent.normalized()
	if aligned_tangent.dot(Vector2.RIGHT) < 0.0:
		aligned_tangent = -aligned_tangent
	return aligned_tangent


func refresh_wheels() -> void:
	_collect_wheels()
	_apply_visual_facing()
	_rebuild_suspension_visual_lines()


func get_engine_rpm() -> float:
	return _engine_rpm


func get_armor_ratio() -> float:
	return clampf(_armor_health / maxf(armor_max_health, 0.001), 0.0, 1.0)


func get_total_real_mass_kg() -> float:
	return mass


func get_total_equipment_mass_kg() -> float:
	return equipment_mass_kg + weapon_equipment_mass_kg


func set_equipment_mass_kg(value: float) -> void:
	equipment_mass_kg = value


func set_weapon_equipment_mass_kg(value: float) -> void:
	weapon_equipment_mass_kg = value


func apply_projectile_hit(damage: float, impulse: Vector2, hit_position: Vector2, _projectile_kind: int) -> void:
	var local_hit := to_local(hit_position)
	var local_direction := to_local(hit_position + impulse.normalized()) - local_hit
	var remaining_damage: float = _apply_chain_armor_hit(damage, impulse, local_hit)
	remaining_damage = _apply_external_armor_hit(remaining_damage, impulse, local_hit)
	if remaining_damage <= 0.0:
		_last_armor_hit_time = 0.3
		apply_impulse(impulse * armor_impulse_scale * 0.45, hit_position - global_position)
		return
	var armor_value := _get_armor_value_for_hit(local_hit, local_direction)
	var penetration_ratio := clampf(remaining_damage / maxf(armor_value, 1.0), 0.08, 2.5)
	var effective_damage := maxf(remaining_damage - armor_value * 0.45, remaining_damage * 0.08) * armor_damage_scale * penetration_ratio
	_armor_health = maxf(_armor_health - effective_damage, 0.0)
	_last_armor_hit_time = 0.3
	apply_impulse(impulse * armor_impulse_scale, hit_position - global_position)
	if mobility_kill_enabled and _armor_health <= 0.0:
		engine_enabled = false
		smoothed_throttle = 0.0
		apply_torque_impulse(randf_range(-15000.0, 15000.0))


func apply_weapon_recoil(impulse: Vector2, hit_position: Vector2, transfer_time: float = 0.0) -> void:
	_recoil_recovery_left = recoil_recovery_time
	_recoil_track_release_left = recoil_track_release_time
	var brace_absorption: float = recoil_brace_recoil_absorption * _recoil_brace_amount if recoil_brace_enabled else 0.0
	var recoil_impulse := Vector2(impulse.x, 0.0) * (1.0 - clampf(brace_absorption, -1.0, 0.95))
	var torque_impulse := _calculate_recoil_torque_impulse(recoil_impulse, hit_position)
	if transfer_time > 0.0:
		_pending_recoil_impulse += recoil_impulse
		_pending_recoil_torque_impulse += torque_impulse
		_pending_recoil_time_left = maxf(_pending_recoil_time_left, transfer_time)
		_pending_recoil_total_time = maxf(_pending_recoil_total_time, transfer_time)
		return
	apply_central_impulse(recoil_impulse)
	apply_torque_impulse(torque_impulse)


func _apply_pending_weapon_recoil(delta: float) -> void:
	if _pending_recoil_time_left <= 0.0 or (_pending_recoil_impulse == Vector2.ZERO and is_zero_approx(_pending_recoil_torque_impulse)):
		return
	var step_ratio: float = clampf(delta / maxf(_pending_recoil_time_left, 0.0001), 0.0, 1.0)
	var step_impulse: Vector2 = _pending_recoil_impulse * step_ratio
	var step_torque_impulse: float = _pending_recoil_torque_impulse * step_ratio
	apply_central_impulse(Vector2(step_impulse.x, 0.0))
	apply_torque_impulse(step_torque_impulse)
	_pending_recoil_impulse -= step_impulse
	_pending_recoil_torque_impulse -= step_torque_impulse
	_pending_recoil_time_left = maxf(_pending_recoil_time_left - delta, 0.0)
	if _pending_recoil_time_left <= 0.0:
		_pending_recoil_impulse = Vector2.ZERO
		_pending_recoil_torque_impulse = 0.0


func _calculate_recoil_torque_impulse(recoil_impulse: Vector2, hit_position: Vector2) -> float:
	if is_zero_approx(recoil_torque_scale) or recoil_impulse == Vector2.ZERO:
		return 0.0
	var lever_arm: Vector2 = hit_position - global_position
	var torque_impulse: float = lever_arm.cross(recoil_impulse) * recoil_torque_scale
	if max_recoil_torque_impulse > 0.0:
		torque_impulse = clampf(torque_impulse, -max_recoil_torque_impulse, max_recoil_torque_impulse)
	return torque_impulse


func _rebuild_external_armor_plates() -> void:
	if _external_armor_visual_root != null and is_instance_valid(_external_armor_visual_root):
		_external_armor_visual_root.queue_free()
	_external_armor_plates.clear()
	if not external_armor_enabled:
		return

	_external_armor_visual_root = Node2D.new()
	_external_armor_visual_root.name = "ExternalArmorPlates"
	_external_armor_visual_root.z_index = 28
	add_child(_external_armor_visual_root)

	var count: int = maxi(external_armor_plate_count, 0)
	var start_offset: float = -external_armor_spacing * float(count - 1) * 0.5
	for index in range(count):
		var plate_node := Node2D.new()
		plate_node.name = "ArmorPlate_%02d" % (index + 1)
		plate_node.position = external_armor_start + Vector2(start_offset + float(index) * external_armor_spacing, 0.0)
		_external_armor_visual_root.add_child(plate_node)

		var polygon := Polygon2D.new()
		polygon.name = "PlateBody"
		polygon.color = external_armor_color
		polygon.polygon = _make_external_armor_plate_polygon(external_armor_plate_size)
		plate_node.add_child(polygon)

		var outline := Line2D.new()
		outline.name = "PlateOutline"
		outline.points = _make_closed_polyline(_make_external_armor_plate_polygon(external_armor_plate_size))
		outline.width = 1.4
		outline.default_color = external_armor_outline_color
		plate_node.add_child(outline)

		var sprite := Sprite2D.new()
		sprite.name = "ArmorPlateSprite"
		sprite.texture = ARMOR_PLATE_TEXTURE
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.z_index = 1
		plate_node.add_child(sprite)
		polygon.visible = false
		outline.visible = false

		_external_armor_plates.append({
			"base_position": plate_node.position,
			"health": external_armor_plate_health,
			"swing": 0.0,
			"swing_velocity": 0.0,
			"dropped": false,
			"node": plate_node
		})


func _make_external_armor_plate_polygon(size: Vector2) -> PackedVector2Array:
	var half_width: float = size.x * 0.5
	var half_height: float = size.y * 0.5
	var neck_width: float = half_width * 0.48
	var tab_height: float = half_height * 0.34
	return PackedVector2Array([
		Vector2(-neck_width, -half_height),
		Vector2(neck_width, -half_height),
		Vector2(neck_width, -half_height + tab_height),
		Vector2(half_width, -half_height + tab_height),
		Vector2(half_width, half_height),
		Vector2(-half_width, half_height),
		Vector2(-half_width, -half_height + tab_height),
		Vector2(-neck_width, -half_height + tab_height)
	])


func _make_closed_polyline(points: PackedVector2Array) -> PackedVector2Array:
	var line_points := PackedVector2Array()
	for point in points:
		line_points.append(point)
	if points.size() > 0:
		line_points.append(points[0])
	return line_points


func _make_circle_polygon(radius: float, segments: int = 10) -> PackedVector2Array:
	var points := PackedVector2Array()
	var safe_segments: int = maxi(segments, 5)
	for index in range(safe_segments):
		var angle: float = TAU * float(index) / float(safe_segments)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points


func _rebuild_chain_armor() -> void:
	if _chain_armor_visual_root != null and is_instance_valid(_chain_armor_visual_root):
		_chain_armor_visual_root.queue_free()
	_chain_armor_items.clear()
	if not chain_armor_enabled:
		return

	_chain_armor_visual_root = Node2D.new()
	_chain_armor_visual_root.name = "HangingChainArmor"
	_chain_armor_visual_root.z_index = 31
	add_child(_chain_armor_visual_root)

	var count: int = maxi(chain_armor_count, 0)
	var segments: int = maxi(chain_armor_segments, 1)
	var start_offset: float = -chain_armor_spacing * float(count - 1) * 0.5
	for chain_index in range(count):
		var anchor: Vector2 = chain_armor_start + Vector2(start_offset + float(chain_index) * chain_armor_spacing, 0.0)
		var chain_node := Node2D.new()
		chain_node.name = "ChainArmor_%02d" % (chain_index + 1)
		_chain_armor_visual_root.add_child(chain_node)

		var line := Line2D.new()
		line.name = "ChainLine"
		line.width = 1.6
		line.default_color = chain_armor_line_color
		chain_node.add_child(line)

		var link_nodes: Array[Polygon2D] = []
		var positions: Array[Vector2] = []
		var previous_positions: Array[Vector2] = []
		for segment_index in range(segments + 1):
			var point: Vector2 = anchor + Vector2.DOWN * chain_armor_link_length * float(segment_index)
			positions.append(point)
			previous_positions.append(point)
			if segment_index > 0:
				var link := Polygon2D.new()
				link.name = "Link_%02d" % segment_index
				link.color = chain_armor_color
				link.polygon = _make_circle_polygon(chain_armor_link_radius, 10)
				chain_node.add_child(link)
				link_nodes.append(link)

		var bottom_plate := Polygon2D.new()
		bottom_plate.name = "BottomArmorPlate"
		bottom_plate.color = chain_armor_color
		bottom_plate.polygon = _make_external_armor_plate_polygon(chain_armor_bottom_plate_size)
		chain_node.add_child(bottom_plate)

		_chain_armor_items.append({
			"anchor": anchor,
			"positions": positions,
			"previous_positions": previous_positions,
			"health": chain_armor_health,
			"dropped": false,
			"node": chain_node,
			"line": line,
			"link_nodes": link_nodes,
			"bottom_plate": bottom_plate
		})


func _rebuild_suspension_visual_lines() -> void:
	if _suspension_visual_root != null and is_instance_valid(_suspension_visual_root):
		_suspension_visual_root.queue_free()
	_suspension_visual_lines.clear()
	_suspension_visual_outline_lines.clear()
	_suspension_visual_shadow_lines.clear()
	_suspension_visual_noise_dark_lines.clear()
	_suspension_visual_noise_light_lines.clear()

	_suspension_visual_root = Node2D.new()
	_suspension_visual_root.name = "SuspensionVisual"
	_suspension_visual_root.z_as_relative = false
	_suspension_visual_root.z_index = 10
	add_child(_suspension_visual_root)

	for wheel in wheels:
		if wheel.wheel_role != WheelSuspension2D.WheelRole.ROAD:
			continue
		var shadow := Line2D.new()
		shadow.name = "RoadSpringShadow_%02d" % (_suspension_visual_shadow_lines.size() + 1)
		shadow.width = road_spring_width + road_spring_outline_extra_width
		shadow.default_color = road_spring_shadow_color
		shadow.joint_mode = 2
		shadow.z_index = -1
		shadow.visible = road_springs_visible
		_suspension_visual_root.add_child(shadow)
		_suspension_visual_shadow_lines.append(shadow)

		var outline := Line2D.new()
		outline.name = "RoadSpringOutline_%02d" % (_suspension_visual_outline_lines.size() + 1)
		outline.width = road_spring_width + road_spring_outline_extra_width
		outline.default_color = road_spring_outline_color
		outline.joint_mode = 2
		outline.z_index = 0
		outline.visible = road_springs_visible
		_suspension_visual_root.add_child(outline)
		_suspension_visual_outline_lines.append(outline)

		var line := Line2D.new()
		line.name = "RoadSpring_%02d" % (_suspension_visual_lines.size() + 1)
		line.width = road_spring_width
		line.default_color = road_spring_color
		line.joint_mode = 2
		line.z_index = 1
		line.visible = road_springs_visible
		_suspension_visual_root.add_child(line)
		_suspension_visual_lines.append(line)

		var dark_noise := Line2D.new()
		dark_noise.name = "RoadSpringNoiseDark_%02d" % (_suspension_visual_noise_dark_lines.size() + 1)
		dark_noise.width = road_spring_noise_width
		dark_noise.default_color = road_spring_noise_dark_color
		dark_noise.joint_mode = 2
		dark_noise.z_index = 2
		dark_noise.visible = road_springs_visible and road_spring_noise_visible
		_suspension_visual_root.add_child(dark_noise)
		_suspension_visual_noise_dark_lines.append(dark_noise)

		var light_noise := Line2D.new()
		light_noise.name = "RoadSpringNoiseLight_%02d" % (_suspension_visual_noise_light_lines.size() + 1)
		light_noise.width = road_spring_noise_width
		light_noise.default_color = road_spring_noise_light_color
		light_noise.joint_mode = 2
		light_noise.z_index = 3
		light_noise.visible = road_springs_visible and road_spring_noise_visible
		_suspension_visual_root.add_child(light_noise)
		_suspension_visual_noise_light_lines.append(light_noise)


func _update_chain_armor(_delta: float) -> void:
	if not chain_armor_enabled or _chain_armor_items.is_empty():
		return
	if _chain_armor_visual_root == null or not is_instance_valid(_chain_armor_visual_root):
		_rebuild_chain_armor()
		return

	for index in range(_chain_armor_items.size()):
		var chain: Dictionary = _chain_armor_items[index]
		if float(chain["health"]) <= 0.0:
			_set_chain_visible(chain, false)
			continue
		_set_chain_visible(chain, true)
		_reset_chain_armor_static_pose(index)
		_update_chain_armor_visual(_chain_armor_items[index])


func _reset_chain_armor_static_pose(chain_index: int) -> void:
	var chain: Dictionary = _chain_armor_items[chain_index]
	var positions: Array = chain["positions"] as Array
	var previous_positions: Array = chain["previous_positions"] as Array
	var anchor: Vector2 = chain["anchor"] as Vector2
	for point_index in range(positions.size()):
		var point: Vector2 = anchor + Vector2.DOWN * chain_armor_link_length * float(point_index)
		positions[point_index] = point
		previous_positions[point_index] = point
	chain["positions"] = positions
	chain["previous_positions"] = previous_positions
	_chain_armor_items[chain_index] = chain


func _set_chain_visible(chain: Dictionary, visible: bool) -> void:
	var chain_node: Node2D = chain["node"] as Node2D
	if chain_node != null and is_instance_valid(chain_node):
		chain_node.visible = visible


func _solve_chain_armor_constraints() -> void:
	for index in range(_chain_armor_items.size()):
		var chain: Dictionary = _chain_armor_items[index]
		if float(chain["health"]) <= 0.0:
			continue
		var positions: Array = chain["positions"] as Array
		var anchor: Vector2 = chain["anchor"] as Vector2
		positions[0] = anchor
		for point_index in range(1, positions.size()):
			var previous_point: Vector2 = positions[point_index - 1] as Vector2
			var current_point: Vector2 = positions[point_index] as Vector2
			var delta_vector: Vector2 = current_point - previous_point
			var distance: float = delta_vector.length()
			var direction: Vector2 = Vector2.DOWN if distance <= 0.001 else delta_vector / distance
			positions[point_index] = previous_point + direction * chain_armor_link_length
		chain["positions"] = positions
		_chain_armor_items[index] = chain


func _solve_chain_armor_collisions() -> void:
	var radius: float = maxf(chain_armor_collision_radius, 0.5)
	for left_index in range(_chain_armor_items.size()):
		var left_chain: Dictionary = _chain_armor_items[left_index]
		if float(left_chain["health"]) <= 0.0:
			continue
		var left_positions: Array = left_chain["positions"] as Array
		for right_index in range(left_index + 1, _chain_armor_items.size()):
			var right_chain: Dictionary = _chain_armor_items[right_index]
			if float(right_chain["health"]) <= 0.0:
				continue
			var right_positions: Array = right_chain["positions"] as Array
			var left_point_index: int = left_positions.size() - 1
			var right_point_index: int = right_positions.size() - 1
			var delta_vector: Vector2 = (right_positions[right_point_index] as Vector2) - (left_positions[left_point_index] as Vector2)
			var distance: float = delta_vector.length()
			if distance <= 0.001 or distance >= radius * 2.0:
				continue
			var push_direction: Vector2 = delta_vector / distance
			var push_amount: float = (radius * 2.0 - distance) * 0.5
			left_positions[left_point_index] = (left_positions[left_point_index] as Vector2) - push_direction * push_amount
			right_positions[right_point_index] = (right_positions[right_point_index] as Vector2) + push_direction * push_amount
			left_chain["positions"] = left_positions
			right_chain["positions"] = right_positions
			_chain_armor_items[left_index] = left_chain
			_chain_armor_items[right_index] = right_chain


func _update_chain_armor_visual(chain: Dictionary) -> void:
	var positions: Array = chain["positions"] as Array
	var line: Line2D = chain["line"] as Line2D
	if line != null and is_instance_valid(line):
		var line_points := PackedVector2Array()
		for point in positions:
			line_points.append(point as Vector2)
		line.points = line_points

	var link_nodes: Array = chain["link_nodes"] as Array
	for index in range(link_nodes.size()):
		var link: Polygon2D = link_nodes[index] as Polygon2D
		if link != null and is_instance_valid(link):
			link.position = positions[index + 1] as Vector2

	var bottom_plate: Polygon2D = chain["bottom_plate"] as Polygon2D
	if bottom_plate != null and is_instance_valid(bottom_plate):
		var end_index: int = positions.size() - 1
		bottom_plate.position = positions[end_index] as Vector2
		var hang_vector: Vector2 = (positions[end_index] as Vector2) - (positions[maxi(end_index - 1, 0)] as Vector2)
		if hang_vector.length() > 0.001:
			bottom_plate.rotation = hang_vector.angle() - PI * 0.5


func _apply_chain_armor_hit(damage: float, impulse: Vector2, local_hit: Vector2) -> float:
	if not chain_armor_enabled or _chain_armor_items.is_empty():
		return damage

	var best_chain_index: int = -1
	var best_point_index: int = -1
	var best_distance: float = chain_armor_hit_radius
	for chain_index in range(_chain_armor_items.size()):
		var chain: Dictionary = _chain_armor_items[chain_index]
		if float(chain["health"]) <= 0.0:
			continue
		var positions: Array = chain["positions"] as Array
		for point_index in range(1, positions.size()):
			var distance: float = local_hit.distance_to(positions[point_index] as Vector2)
			if distance < best_distance:
				best_distance = distance
				best_chain_index = chain_index
				best_point_index = point_index

	if best_chain_index < 0:
		return damage

	var hit_chain: Dictionary = _chain_armor_items[best_chain_index]
	var chain_health: float = float(hit_chain["health"])
	var absorbed_damage: float = minf(chain_health, damage * chain_armor_damage_absorption)
	hit_chain["health"] = 0.0
	if not bool(hit_chain.get("dropped", false)):
		var positions: Array = hit_chain["positions"] as Array
		var drop_index: int = clampi(best_point_index, 1, positions.size() - 1)
		_spawn_dropped_armor_piece(positions[drop_index] as Vector2, chain_armor_bottom_plate_size, impulse, 0.0)
		hit_chain["dropped"] = true
		_set_chain_visible(hit_chain, false)
	_chain_armor_items[best_chain_index] = hit_chain

	return maxf(damage - absorbed_damage, 0.0)


func _update_external_armor_plates(_delta: float) -> void:
	if not external_armor_enabled or _external_armor_plates.is_empty():
		return
	if _external_armor_visual_root == null or not is_instance_valid(_external_armor_visual_root):
		_rebuild_external_armor_plates()
		return

	for index in range(_external_armor_plates.size()):
		var plate: Dictionary = _external_armor_plates[index]
		var plate_node: Node2D = plate["node"] as Node2D
		if plate_node == null or not is_instance_valid(plate_node):
			continue
		var health: float = float(plate["health"])
		plate_node.visible = health > 0.0
		if health <= 0.0:
			continue

		plate["swing"] = 0.0
		plate["swing_velocity"] = 0.0
		_external_armor_plates[index] = plate

		var base_position: Vector2 = plate["base_position"] as Vector2
		plate_node.position = base_position
		plate_node.rotation = 0.0


func _apply_external_armor_hit(damage: float, impulse: Vector2, local_hit: Vector2) -> float:
	if not external_armor_enabled or _external_armor_plates.is_empty():
		return damage

	var best_index: int = -1
	var best_distance: float = external_armor_hit_radius
	for index in range(_external_armor_plates.size()):
		var plate: Dictionary = _external_armor_plates[index]
		var health: float = float(plate["health"])
		if health <= 0.0:
			continue
		var base_position: Vector2 = plate["base_position"] as Vector2
		var distance: float = local_hit.distance_to(base_position)
		if distance < best_distance:
			best_distance = distance
			best_index = index

	if best_index < 0:
		return damage

	var hit_plate: Dictionary = _external_armor_plates[best_index]
	var plate_health: float = float(hit_plate["health"])
	var absorbed_damage: float = minf(plate_health, damage * external_armor_damage_absorption)
	hit_plate["health"] = 0.0
	if not bool(hit_plate.get("dropped", false)):
		_spawn_dropped_armor_piece(hit_plate["base_position"] as Vector2, external_armor_plate_size, impulse, 0.0)
		hit_plate["dropped"] = true
		var plate_node: Node2D = hit_plate["node"] as Node2D
		if plate_node != null and is_instance_valid(plate_node):
			plate_node.visible = false
	_external_armor_plates[best_index] = hit_plate

	return maxf(damage - absorbed_damage, 0.0)


func _spawn_dropped_armor_piece(local_position: Vector2, size: Vector2, impulse: Vector2, local_rotation: float) -> void:
	if not armor_drop_enabled:
		return
	var world_parent := get_tree().current_scene
	if world_parent == null:
		world_parent = get_parent()
	if world_parent == null:
		return

	var body := RigidBody2D.new()
	body.name = "DroppedArmorPlate"
	body.mass = 8.0
	body.gravity_scale = gravity_scale
	body.linear_damp = 0.25
	body.angular_damp = 0.35
	world_parent.add_child(body)
	body.global_position = to_global(local_position)
	body.global_rotation = global_rotation + local_rotation

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(maxf(size.x, 4.0), maxf(size.y, 4.0))
	collision.shape = shape
	body.add_child(collision)

	var sprite := Sprite2D.new()
	sprite.name = "ArmorPlateSprite"
	sprite.texture = ARMOR_PLATE_TEXTURE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body.add_child(sprite)

	body.linear_velocity = linear_velocity
	body.angular_velocity = angular_velocity + randf_range(-4.0, 4.0)
	body.apply_impulse(impulse * armor_drop_impulse_scale, Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 2.0)))
	await get_tree().create_timer(armor_drop_lifetime).timeout
	if is_instance_valid(body):
		body.queue_free()


func _apply_config() -> void:
	if chassis_config == null:
		return

	mass = maxf(chassis_config.mass + get_total_equipment_mass_kg(), 1.0)
	gravity_scale = chassis_config.gravity_scale
	debug_draw_enabled = chassis_config.debug_draw_enabled

	for wheel in wheels:
		if is_instance_valid(wheel):
			wheel.apply_config(chassis_config)


func _create_wheels_from_config() -> void:
	if chassis_config == null or suspension_points == null:
		return

	for index in range(chassis_config.wheel_count):
		var wheel := Node2D.new()
		wheel.name = "Wheel_%02d" % (index + 1)
		wheel.set_script(WheelSuspensionScript)
		wheel.position = chassis_config.wheel_start_offset + Vector2(chassis_config.wheel_spacing * index, 0.0)
		suspension_points.add_child(wheel)
		wheel.owner = owner

		var raycast := RayCast2D.new()
		raycast.name = "RayCast2D"
		raycast.enabled = true
		raycast.hit_from_inside = true
		wheel.add_child(raycast)
		raycast.owner = owner

		var visual := Sprite2D.new()
		visual.name = "WheelVisual"
		wheel.add_child(visual)
		visual.owner = owner


func _collect_wheels() -> void:
	wheels.clear()
	if suspension_points == null:
		return
	_find_wheels_recursive(suspension_points)
	wheels.sort_custom(func(a: WheelSuspension2D, b: WheelSuspension2D) -> bool: return a.position.x < b.position.x)


func _find_wheels_recursive(node: Node) -> void:
	for child in node.get_children():
		if child is WheelSuspension2D:
			wheels.append(child)
		_find_wheels_recursive(child)


func _update_engine_rpm(delta: float) -> void:
	var throttle_amount: float = absf(throttle_input) if engine_enabled else 0.0
	var driven_rpm: float = lerpf(idle_engine_rpm, drive_engine_rpm, throttle_amount)
	var target_rpm: float = lerpf(driven_rpm, boost_engine_rpm, boost_input * throttle_amount)
	var rate: float = rpm_rise_rate if target_rpm > _engine_rpm else rpm_fall_rate
	_engine_rpm = move_toward(_engine_rpm, target_rpm, rate * delta)
	_engine_rpm = clampf(_engine_rpm, idle_engine_rpm, maxf(boost_engine_rpm, drive_engine_rpm))


func _update_jump_charge(delta: float) -> void:
	if not suspension_jump_enabled:
		_jump_charge_amount = 0.0
		_jump_charge_input = 0.0
		return
	if _jump_cooldown_left > 0.0:
		_jump_charge_amount = move_toward(_jump_charge_amount, 0.0, delta * 4.0)
		return

	var charge_rate: float = 1.0 / maxf(suspension_jump_charge_time, 0.001)
	if _jump_charge_input > 0.0 and not _get_grounded_road_wheels().is_empty():
		_jump_charge_amount = move_toward(_jump_charge_amount, 1.0, charge_rate * delta * _jump_charge_input)
	else:
		_jump_charge_amount = move_toward(_jump_charge_amount, 0.0, charge_rate * delta * 1.6)


func _apply_suspension_jump_preload(delta: float) -> void:
	if not suspension_jump_enabled or _jump_charge_amount <= 0.0 or delta <= 0.0:
		return
	var road_wheels: Array[WheelSuspension2D] = _get_grounded_road_wheels()
	if road_wheels.is_empty():
		return

	var brace_preload_scale := lerpf(1.0, recoil_brace_jump_preload_scale, maxf(_recoil_brace_amount, 0.0))
	var preload_force: float = suspension_jump_preload_force * _jump_charge_amount * brace_preload_scale / float(road_wheels.size())
	for wheel in road_wheels:
		var contact_offset: Vector2 = _get_track_ground_contact_global(wheel) - global_position
		apply_force(-wheel.ground_normal.normalized() * preload_force, contact_offset)


func _update_recoil_brace(delta: float) -> void:
	if not recoil_brace_enabled:
		_recoil_brace_amount = move_toward(_recoil_brace_amount, 0.0, recoil_brace_response * delta)
		return
	_recoil_brace_amount = move_toward(_recoil_brace_amount, _recoil_brace_input, recoil_brace_response * delta)


func _apply_recoil_brace_forces(delta: float) -> void:
	var positive_brace_amount := maxf(_recoil_brace_amount, 0.0)
	if positive_brace_amount <= 0.001 or _grounded_wheels.is_empty() or delta <= 0.0:
		return

	var road_wheels: Array[WheelSuspension2D] = _get_grounded_road_wheels()
	if road_wheels.is_empty():
		road_wheels = _grounded_wheels.duplicate()
	var downforce_per_wheel: float = recoil_brace_downforce * positive_brace_amount / float(maxi(road_wheels.size(), 1))
	for wheel in road_wheels:
		var contact_offset: Vector2 = _get_track_ground_contact_global(wheel) - global_position
		apply_force(-wheel.ground_normal.normalized() * downforce_per_wheel, contact_offset)
	apply_torque(-angular_velocity * recoil_brace_angular_damping * positive_brace_amount)


func _get_grounded_road_wheels() -> Array[WheelSuspension2D]:
	var road_wheels: Array[WheelSuspension2D] = []
	for wheel in _grounded_wheels:
		if wheel.wheel_role == WheelSuspension2D.WheelRole.ROAD:
			road_wheels.append(wheel)
	return road_wheels


func _sample_and_apply_suspension(delta: float) -> void:
	_grounded_wheels.clear()
	var normal_sum := Vector2.ZERO
	var tangent_sum := Vector2.ZERO
	var landing_impact_sum := 0.0
	var landing_contact_count := 0
	var landing_wheels: Array[WheelSuspension2D] = []
	if not _landing_was_grounded:
		_airborne_highest_y = minf(_airborne_highest_y, global_position.y)

	for wheel in wheels:
		wheel.use_track_contact_sample = track_contact_sampling_enabled
		wheel.track_contact_start_ratio = track_contact_start_ratio
		wheel.track_contact_extra_length = track_contact_extra_length
		if not wheel.participates_in_suspension():
			wheel.sample(delta, Vector2.ZERO)
			continue

		var offset := wheel.global_position - global_position
		var point_velocity := linear_velocity + Vector2(-angular_velocity * offset.y, angular_velocity * offset.x)
		wheel.sample(delta, point_velocity)

		if wheel.is_grounded:
			_grounded_wheels.append(wheel)
			normal_sum += wheel.ground_normal
			tangent_sum += wheel.ground_tangent
			apply_force(wheel.get_force_vector(), _get_track_ground_contact_global(wheel) - global_position)
			if landing_effect_enabled and wheel.just_landed:
				landing_impact_sum += maxf(wheel.landing_compression_velocity, 0.0)
				landing_contact_count += 1
				landing_wheels.append(wheel)

	if not _grounded_wheels.is_empty():
		_average_ground_normal = normal_sum.normalized()
		if _average_ground_normal == Vector2.ZERO:
			_average_ground_normal = Vector2.UP
		_average_ground_tangent = tangent_sum.normalized()
		if _average_ground_tangent == Vector2.ZERO:
			_average_ground_tangent = Vector2(_average_ground_normal.y, -_average_ground_normal.x).normalized()
		_average_ground_tangent = _get_screen_aligned_tangent(_average_ground_tangent)
		if landing_impact_sum > 0.0:
			_trigger_landing_impact(landing_impact_sum / float(maxi(landing_contact_count, 1)), landing_wheels)
		_landing_was_grounded = true
	else:
		_average_ground_normal = Vector2.UP
		_average_ground_tangent = Vector2.RIGHT
		if _landing_was_grounded:
			_airborne_highest_y = global_position.y
		_landing_was_grounded = false


func _trigger_landing_impact(impact_speed: float, landing_wheels: Array[WheelSuspension2D]) -> void:
	if not landing_effect_enabled or impact_speed < landing_min_impact_speed:
		return

	var impact_range: float = maxf(landing_min_impact_speed * 2.5, 1.0)
	var impact_amount := clampf((impact_speed - landing_min_impact_speed) / impact_range, 0.0, 1.0)
	if impact_amount <= 0.0:
		return

	_last_landing_drop_distance = maxf(global_position.y - _airborne_highest_y, 0.0)
	var height_bonus := 0.0
	if _last_landing_drop_distance > landing_min_height_for_bonus:
		height_bonus = clampf((_last_landing_drop_distance - landing_min_height_for_bonus) / maxf(landing_height_reference, 1.0), 0.0, landing_max_impact_amount)
	impact_amount *= 1.0 + height_bonus * landing_height_bonus_strength
	impact_amount = minf(impact_amount, landing_max_impact_amount)

	_landing_impact_amount = maxf(_landing_impact_amount, impact_amount)
	_landing_time = 0.0

	# The first physical rebound enters through the track contact patch, then
	# the delayed visual wave passes through body, turret, and main cannon.
	var contact_count := maxi(landing_wheels.size(), 1)
	var rebound_per_contact: Vector2 = _average_ground_normal.normalized() * mass * impact_amount * landing_chassis_impulse_scale / float(contact_count)
	for wheel in landing_wheels:
		apply_impulse(rebound_per_contact, _get_track_ground_contact_global(wheel) - global_position)


func _update_landing_impact(delta: float) -> void:
	if _landing_time > 2.0:
		_landing_body_amount = 0.0
		_landing_turret_amount = 0.0
		_landing_main_amount = 0.0
		_landing_impact_amount = 0.0
		_push_landing_impact_to_turret()
		return

	_landing_time += delta
	_landing_body_amount = _get_landing_wave(_landing_time - landing_body_delay, 1.0)
	_landing_turret_amount = _get_landing_wave(_landing_time - landing_turret_delay, 0.65)
	_landing_main_amount = _get_landing_wave(_landing_time - landing_main_cannon_delay, 0.45)
	_push_landing_impact_to_turret()


func _get_landing_wave(time_offset: float, scale: float) -> float:
	if time_offset < 0.0:
		return 0.0
	var decay := exp(-landing_rebound_decay * time_offset)
	var wave := cos(time_offset * landing_rebound_frequency) * decay
	return _landing_impact_amount * wave * scale


func _get_landing_visual_offset(amount: float, scale: float = 1.0) -> Vector2:
	var y_offset := clampf(amount * landing_visual_strength * scale, -landing_max_visual_offset, landing_max_visual_offset)
	return Vector2(0.0, y_offset)


func _push_landing_impact_to_turret() -> void:
	var turret_system := get_node_or_null("TurretSystem")
	if turret_system == null or not turret_system.has_method("set_landing_visual_impact"):
		return
	var turret_offset := _get_landing_visual_offset(_landing_turret_amount)
	var main_barrel_offset_y := clampf(_landing_main_amount * landing_visual_strength * 0.45, -landing_max_visual_offset, landing_max_visual_offset)
	var rotation_value := _landing_turret_amount * 0.012
	turret_system.call("set_landing_visual_impact", turret_offset, main_barrel_offset_y, rotation_value)


func _apply_drive_and_brakes(delta: float) -> void:
	if engine_stats == null:
		return

	var grounded_drive_weight := 0.0
	for wheel in _grounded_wheels:
		grounded_drive_weight += maxf(0.0, wheel.drive_factor)

	var speed := get_current_speed()
	_commanded_track_speed = _get_commanded_track_speed()
	var speed_ratio := _get_track_power_speed_ratio(speed)
	_update_slip_state(speed, speed_ratio, grounded_drive_weight)
	var brake_lock: float = _get_brake_track_lock()

	if engine_enabled and brake_lock <= 0.0 and absf(smoothed_throttle) > 0.01 and grounded_drive_weight > 0.0:
		var throttle_sign := signf(smoothed_throttle)
		var rpm_boost_ratio: float = _get_rpm_boost_ratio()
		var rpm_power_multiplier := lerpf(1.0, boost_power_multiplier, rpm_boost_ratio)
		var power := engine_stats.get_power_at_speed(speed_ratio)
		power *= engine_stats.acceleration
		power *= absf(smoothed_throttle)
		power *= engine_stats.get_direction_power_scale(smoothed_throttle * _facing_direction)
		power *= rpm_power_multiplier
		power *= _get_equipment_power_scale()
		if _recoil_recovery_left > 0.0:
			power *= lerpf(1.0, 1.45, _recoil_recovery_left / maxf(recoil_recovery_time, 0.001))
		power += engine_stats.idle_power * engine_stats.engine_power * absf(smoothed_throttle)
		power *= lerpf(1.0, 1.0 - slip_force_loss, _slip_amount)
		for wheel in _grounded_wheels:
			if wheel.drive_factor <= 0.0:
				continue
			var share := wheel.drive_factor / grounded_drive_weight
			var force := _get_screen_aligned_tangent(wheel.ground_tangent) * throttle_sign * power * share
			var drive_offset: Vector2 = (_get_track_ground_contact_global(wheel) - global_position) * drive_force_lever_scale
			apply_force(force, drive_offset)

	if brake_input > 0.0 and not _grounded_wheels.is_empty():
		var brake_force: float = minf(engine_stats.brake_force * brake_input, mass * maxf(absf(speed), 20.0) * brake_slide_friction / maxf(delta, 0.0001))
		var brake_dir: float = -signf(speed) if absf(speed) > 1.0 else -signf(smoothed_throttle)
		if brake_dir != 0.0:
			_apply_track_contact_force(_average_ground_tangent * brake_dir * brake_force, mechanical_stop_force_lever_scale)
			_apply_mechanical_stop_pitch_torque(signf(speed), brake_force)

	_apply_mechanical_track_drag(delta, speed)
	_apply_track_overspeed_drag(delta, speed)
	_apply_engine_hold(delta, speed)

	if not _grounded_wheels.is_empty():
		var side_speed := linear_velocity.dot(_average_ground_normal)
		var side_friction: float = chassis_config.side_friction if chassis_config != null else 0.18
		apply_central_force(-_average_ground_normal * side_speed * mass * side_friction)
		_apply_recoil_slide_damping()


func _apply_mechanical_track_drag(delta: float, speed: float) -> void:
	if _grounded_wheels.is_empty() or delta <= 0.0:
		return

	var abs_speed := absf(speed)
	if abs_speed <= 0.05:
		return

	var throttle_amount := absf(throttle_input)
	var throttle_direction := signf(throttle_input)
	var speed_direction := signf(speed)
	var reversing_against_motion := throttle_amount > 0.05 and throttle_direction != 0.0 and speed_direction != 0.0 and throttle_direction != speed_direction
	var recoil_grip_scale := _get_recoil_track_grip_scale()

	var drag_rate := track_rolling_drag_rate * lerpf(1.0, recoil_grip_scale, 0.45)
	if brake_input <= 0.0 and throttle_amount <= 0.04:
		drag_rate += drivetrain_engine_brake_rate * recoil_grip_scale
	if reversing_against_motion:
		drag_rate += drivetrain_reverse_brake_rate * reverse_drive_brake_multiplier
	if abs_speed <= track_static_grip_speed and throttle_amount <= 0.04 and brake_input <= 0.0:
		drag_rate += track_static_grip_rate * recoil_grip_scale

	if drag_rate <= 0.0:
		return

	# Clamp the force so the drag removes velocity without numerically flipping it.
	var desired_force := mass * abs_speed * drag_rate
	var max_stop_force := mass * abs_speed / delta
	var drag_force := minf(desired_force, max_stop_force)
	_apply_track_contact_force(-_average_ground_tangent * speed_direction * drag_force, mechanical_stop_force_lever_scale)
	_apply_mechanical_stop_pitch_torque(speed_direction, drag_force)


func _apply_track_contact_force(force: Vector2, lever_scale: float) -> void:
	if _grounded_wheels.is_empty():
		apply_central_force(force)
		return
	var contact_sum := Vector2.ZERO
	for wheel in _grounded_wheels:
		contact_sum += _get_track_ground_contact_global(wheel)
	var average_contact: Vector2 = contact_sum / float(_grounded_wheels.size())
	var offset: Vector2 = (average_contact - global_position) * clampf(lever_scale, 0.0, 1.5)
	apply_force(force, offset)


func _apply_mechanical_stop_pitch_torque(speed_direction: float, drag_force: float) -> void:
	if is_zero_approx(speed_direction) or mechanical_stop_pitch_torque_scale <= 0.0:
		return
	var brake_like_input: float = maxf(brake_input, 1.0 if absf(throttle_input) <= 0.04 else 0.0)
	var stop_ratio: float = lerpf(0.35, 1.0, clampf(absf(get_current_speed()) / maxf(stopped_posture_speed_threshold, 1.0), 0.0, 1.0))
	var torque: float = speed_direction * drag_force * mechanical_stop_pitch_torque_scale * brake_like_input * stop_ratio
	apply_torque(torque)


func _apply_track_overspeed_drag(delta: float, speed: float) -> void:
	if _grounded_wheels.is_empty() or delta <= 0.0 or track_overspeed_drag_rate <= 0.0:
		return

	var full_track_speed: float = _get_full_track_speed()
	var abs_speed: float = absf(speed)
	if abs_speed <= full_track_speed:
		return

	var overspeed: float = abs_speed - full_track_speed
	var desired_force: float = mass * overspeed * track_overspeed_drag_rate
	var max_stop_force: float = mass * overspeed / delta
	var drag_force: float = minf(desired_force, max_stop_force)
	apply_central_force(-_average_ground_tangent * signf(speed) * drag_force)


func _apply_recoil_slide_damping() -> void:
	if _recoil_recovery_left <= 0.0 or absf(throttle_input) <= 0.05:
		return
	var tangent_speed := linear_velocity.dot(_average_ground_tangent)
	var desired_sign := signf(throttle_input)
	if desired_sign == 0.0 or signf(tangent_speed) == desired_sign:
		return
	var damping_ratio := recoil_slide_damping * (_recoil_recovery_left / maxf(recoil_recovery_time, 0.001))
	linear_velocity -= _average_ground_tangent * tangent_speed * clampf(damping_ratio, 0.0, 1.0)


func _apply_engine_hold(delta: float, speed: float) -> void:
	if not engine_hold_enabled or _grounded_wheels.is_empty():
		return
	if brake_input > 0.0 or absf(throttle_input) > 0.02 or absf(smoothed_throttle) > 0.03:
		return
	if absf(speed) > engine_hold_speed_threshold:
		return

	var recoil_grip_scale := _get_recoil_track_grip_scale()
	var stop_force: float = minf(engine_hold_force * recoil_grip_scale, mass * maxf(absf(speed), engine_hold_min_stop_speed) / maxf(delta, 0.0001))
	if absf(speed) > 0.2:
		apply_central_force(-_average_ground_tangent * signf(speed) * stop_force)
	else:
		linear_velocity -= _average_ground_tangent * linear_velocity.dot(_average_ground_tangent) * recoil_grip_scale
	apply_torque(-angular_velocity * engine_hold_angular_damping)


func _get_recoil_track_grip_scale() -> float:
	if _recoil_track_release_left <= 0.0:
		return 1.0
	var ratio: float = _recoil_track_release_left / maxf(recoil_track_release_time, 0.001)
	return lerpf(1.0, recoil_track_grip_ratio, clampf(ratio, 0.0, 1.0))


func _update_slip_state(speed: float, speed_ratio: float, grounded_drive_weight: float) -> void:
	if not slip_enabled or _grounded_wheels.is_empty() or grounded_drive_weight <= 0.0 or absf(smoothed_throttle) < 0.05:
		_slip_amount = move_toward(_slip_amount, 0.0, 0.08)
		_slip_direction = 0.0
		return

	var grounded_ratio: float = get_grounded_ratio()
	var slope_amount: float = clampf(absf(_average_ground_normal.x) * 1.35, 0.0, 1.0)
	var rpm_boost_ratio: float = _get_rpm_boost_ratio()
	var track_speed_delta: float = absf(_commanded_track_speed - speed) / maxf(track_speed_at_drive_rpm, 1.0)
	var throttle_load: float = absf(smoothed_throttle) * lerpf(1.0, 1.7, rpm_boost_ratio)
	var contact_penalty: float = 1.0 - grounded_ratio
	var launch_penalty: float = clampf(1.0 - absf(speed) / 80.0, 0.0, 1.0) * rpm_boost_ratio
	var reverse_penalty: float = 0.0
	if signf(speed) != 0.0 and signf(smoothed_throttle) != signf(speed) and absf(speed) > direction_change_speed_threshold:
		reverse_penalty = clampf(absf(speed) / maxf(direction_change_speed_threshold * 2.0, 1.0), 0.0, 1.0)
	var slip_signal: float = throttle_load * 0.46 + track_speed_delta * 0.24 + slope_amount * 0.28 + contact_penalty * 0.35 + launch_penalty * 0.28 + speed_ratio * 0.12 + reverse_penalty * 0.55
	var target_slip: float = clampf((slip_signal - slip_threshold) / maxf(1.0 - slip_threshold, 0.01), 0.0, 1.0)

	_slip_amount = lerpf(_slip_amount, target_slip, 0.18)
	_slip_direction = signf(smoothed_throttle)


func _apply_stabilization(delta: float) -> void:
	var max_angular: float = chassis_config.max_angular_velocity if chassis_config != null else 2.2
	var strength: float = chassis_config.stabilization_strength if chassis_config != null else 95000.0

	if _grounded_wheels.is_empty():
		var air_damping: float = chassis_config.air_rotation_damping if chassis_config != null else 0.94
		angular_velocity *= pow(air_damping, delta * 60.0)
		var upright_error := wrapf(-global_rotation, -PI, PI)
		if absf(upright_error) > PI * 0.72:
			angular_velocity = 0.0
			global_rotation = lerp_angle(global_rotation, 0.0, clampf(delta * 3.0, 0.0, 1.0))
		if absf(upright_error) > 0.35:
			var recovery_strength := strength * 0.22
			apply_torque(upright_error * recovery_strength - angular_velocity * recovery_strength * 0.18)
		return

	var desired_rotation := _average_ground_normal.angle() + PI * 0.5
	var angle_error := wrapf(desired_rotation - global_rotation, -PI, PI)
	var damping_ratio := stabilization_angular_damping_ratio
	if stopped_posture_recovery_enabled:
		var stop_ratio := _get_stopped_posture_recovery_ratio()
		if stop_ratio > 0.0:
			strength *= lerpf(1.0, maxf(stopped_posture_strength_multiplier, 1.0), stop_ratio)
			damping_ratio *= lerpf(1.0, maxf(stopped_posture_damping_multiplier, 1.0), stop_ratio)
	var damping_torque := -angular_velocity * strength * damping_ratio
	apply_torque(angle_error * strength + damping_torque)
	angular_velocity = clampf(angular_velocity, -max_angular, max_angular)


func _get_stopped_posture_recovery_ratio() -> float:
	if _grounded_wheels.is_empty():
		return 0.0
	var speed_ratio := 1.0 - clampf(absf(get_current_speed()) / maxf(stopped_posture_speed_threshold, 1.0), 0.0, 1.0)
	if speed_ratio <= 0.0:
		return 0.0
	var driver_is_settling := brake_input > 0.0 or (absf(throttle_input) <= stopped_posture_throttle_threshold and absf(smoothed_throttle) <= stopped_posture_throttle_threshold)
	if not driver_is_settling:
		return 0.0
	return speed_ratio


func _apply_engine_shake(delta: float) -> void:
	if not engine_shake_enabled or not engine_enabled:
		_set_shared_engine_visual_shake(Vector2.ZERO, 0.0)
		return

	var strength: float = _get_engine_shake_strength() * maxf(engine_shake_multiplier, 0.0)
	if strength <= 0.01:
		_set_shared_engine_visual_shake(Vector2.ZERO, 0.0)
		return

	var rpm_ratio: float = _engine_rpm / maxf(drive_engine_rpm, 1.0)
	_engine_shake_time += delta * engine_shake_frequency * clampf(rpm_ratio, 0.65, 2.8)
	var shake_x: float = sin(_engine_shake_time * 1.73) * strength
	var shake_y: float = cos(_engine_shake_time * 2.11) * strength
	var shake_rot: float = sin(_engine_shake_time * 1.17) * strength * 0.006
	var armor_ratio: float = clampf(engine_to_armor_shake_ratio, 0.0, 1.0)
	_push_engine_shake_sample(Vector2(shake_x, shake_y), shake_rot)
	var body_delayed_shake: Dictionary = _get_delayed_engine_shake(engine_to_body_shake_delay)
	var body_shake: Vector2 = body_delayed_shake["offset"] as Vector2
	var body_rot: float = float(body_delayed_shake["rotation"])
	var shared_ratio: float = clampf(engine_shared_visual_shake_ratio, 0.0, 1.0)
	_set_shared_engine_visual_shake(body_shake * shared_ratio, body_rot * shared_ratio)
	var track_delayed_shake: Dictionary = _get_delayed_engine_shake(engine_to_track_shake_delay)
	var track_shake: Vector2 = track_delayed_shake["offset"] as Vector2
	var track_rot: float = float(track_delayed_shake["rotation"])

	_apply_engine_visual_shake(Vector2(shake_x, shake_y), shake_rot)
	if body_visual != null:
		body_visual.position += body_shake * armor_ratio * delta * 18.0
		body_visual.rotation = lerp_angle(body_visual.rotation, body_rot * armor_ratio, clampf(delta * 18.0, 0.0, 1.0))

	var track_visual: Node2D = get_node_or_null("TrackVisual") as Node2D
	if track_visual != null:
		var track_ratio: float = clampf(engine_to_track_shake_ratio, 0.0, 1.0)
		var track_target := Vector2(track_shake.x * track_ratio, track_shake.y * track_ratio * 0.7)
		track_visual.position = track_visual.position.lerp(track_target, clampf(delta * 18.0, 0.0, 1.0))
		track_visual.rotation = lerp_angle(track_visual.rotation, track_rot * track_ratio * 0.35, clampf(delta * 18.0, 0.0, 1.0))

	if not _grounded_wheels.is_empty():
		apply_central_force(body_shake * engine_physics_shake_force * engine_to_physics_shake_ratio)


func _set_shared_engine_visual_shake(offset: Vector2, rotation_value: float) -> void:
	_engine_shared_shake_offset = offset
	_engine_shared_shake_rotation = rotation_value
	var turret_system := get_node_or_null("TurretSystem")
	if turret_system != null and turret_system.has_method("set_engine_visual_shake"):
		turret_system.call("set_engine_visual_shake", offset, rotation_value)


func _push_engine_shake_sample(offset: Vector2, rotation_value: float) -> void:
	_engine_shake_history.append({
		"time": Time.get_ticks_msec() * 0.001,
		"offset": offset,
		"rotation": rotation_value
	})
	var keep_after: float = Time.get_ticks_msec() * 0.001 - maxf(engine_to_body_shake_delay, 0.0) - 0.25
	while _engine_shake_history.size() > 1 and float(_engine_shake_history[0]["time"]) < keep_after:
		_engine_shake_history.remove_at(0)


func _get_delayed_engine_shake(delay: float) -> Dictionary:
	if _engine_shake_history.is_empty():
		return {"offset": Vector2.ZERO, "rotation": 0.0}
	var target_time: float = Time.get_ticks_msec() * 0.001 - maxf(delay, 0.0)
	var selected: Dictionary = _engine_shake_history.front()
	for sample in _engine_shake_history:
		if float(sample["time"]) <= target_time:
			selected = sample
		else:
			break
	return selected


func _apply_engine_visual_shake(offset: Vector2, rotation_value: float) -> void:
	if body_visual == null:
		return
	var visual_offset: Vector2 = offset * 0.22
	for node_name in ["BlueprintEngineModule", "BlueprintEngineCore", "BlueprintExhaustPipe"]:
		var node := body_visual.get_node_or_null(node_name) as Node2D
		if node != null:
			node.position = visual_offset
			node.rotation = rotation_value * 0.5
	for index in range(1, 4):
		var cylinder := body_visual.get_node_or_null("BlueprintEngineCylinder_%02d" % index) as Node2D
		if cylinder != null:
			cylinder.position = visual_offset * (1.0 + float(index) * 0.05)
			cylinder.rotation = rotation_value * 0.5


func _update_g_force(delta: float) -> void:
	if delta <= 0.0:
		return

	var acceleration: Vector2 = (linear_velocity - _last_linear_velocity) / delta
	_last_linear_velocity = linear_velocity
	_g_force_vector = -acceleration / maxf(g_force_reference, 1.0)


func _get_engine_shake_strength() -> float:
	var throttle_amount: float = absf(smoothed_throttle)
	var rpm_ratio: float = clampf((_engine_rpm - idle_engine_rpm) / maxf(boost_engine_rpm - idle_engine_rpm, 1.0), 0.0, 1.0)
	var rpm_boost_ratio: float = _get_rpm_boost_ratio()
	var strength: float = idle_shake_strength
	strength += throttle_amount * throttle_shake_strength * 0.5
	strength += pow(rpm_ratio, 1.35) * rpm_shake_strength
	strength += throttle_amount * rpm_boost_ratio * boost_shake_strength * 0.5
	strength += _slip_amount * slip_shake_strength
	return strength


func _limit_motion() -> void:
	if hard_max_speed_limit_enabled:
		var max_speed: float = _get_full_track_speed()
		var forward_speed := get_current_speed()
		if absf(forward_speed) > max_speed:
			var excess := absf(forward_speed) - max_speed
			linear_velocity -= _average_ground_tangent * signf(forward_speed) * excess

	var max_angular: float = chassis_config.max_angular_velocity if chassis_config != null else 2.2
	angular_velocity = clampf(angular_velocity, -max_angular, max_angular)


func _update_visuals(delta: float) -> void:
	var speed := get_current_speed()
	var brake_lock: float = _get_brake_track_lock()
	var visual_track_speed := _get_visual_track_speed(speed, brake_lock)
	_update_drivetrain_pulse(delta, visual_track_speed)
	var landing_visual_compression := clampf(absf(_landing_body_amount) * landing_wheel_visual_compression, 0.0, 1.0)
	var jump_visual_compression: float = maxf(_jump_charge_amount, landing_visual_compression)
	for wheel in wheels:
		wheel.update_visual(delta, visual_track_speed, brake_lock, jump_visual_compression)
	_update_suspension_visual_lines()

	if lower_track_line != null and (chassis_config == null or chassis_config.track_visual_enabled):
		var points := PackedVector2Array()
		for wheel in _get_bottom_track_wheels():
			points.append(lower_track_line.to_local(_get_bottom_track_visual_point_global(wheel)))
		lower_track_line.points = points
		_update_track_shape()

		# Hook point for animated track textures. Assign a texture to Line2D and
		# use this offset from a shader or material later.
		_track_scroll_offset = fmod(_track_scroll_offset + visual_track_speed * delta, 1024.0)

	if body_visual != null and not _grounded_wheels.is_empty():
		var compression_ratio := 0.0
		var compression_wheel_count := 0
		for wheel in wheels:
			if not wheel.participates_in_suspension():
				continue
			compression_ratio += wheel.compression / maxf(wheel.suspension_length, 1.0)
			compression_wheel_count += 1
		compression_ratio /= maxf(float(compression_wheel_count), 1.0)
		var brace_offset := Vector2(0.0, recoil_brace_visual_drop * maxf(_recoil_brace_amount, 0.0))
		var suspension_offset: Vector2 = Vector2(0.0, -compression_ratio * 2.0) + _get_landing_visual_offset(_landing_body_amount) + brace_offset
		body_visual.position = body_visual.position.lerp(suspension_offset, clampf(delta * 8.0, 0.0, 1.0))

	_apply_shared_engine_visual_shake()
	_push_landing_impact_to_turret()


func _apply_shared_engine_visual_shake() -> void:
	if engine_shared_visual_shake_ratio <= 0.0:
		return
	for wheel in wheels:
		if wheel.wheel_visual != null:
			wheel.wheel_visual.position += _engine_shared_shake_offset
	var chassis_mount := get_node_or_null("BodyVisual/TempChassisMountSprite") as Node2D
	if chassis_mount != null:
		if not chassis_mount.has_meta("engine_shake_base_position"):
			chassis_mount.set_meta("engine_shake_base_position", chassis_mount.position)
		var base_position: Vector2 = chassis_mount.get_meta("engine_shake_base_position") as Vector2
		chassis_mount.position = base_position + _engine_shared_shake_offset
		chassis_mount.rotation = _engine_shared_shake_rotation


func _update_drivetrain_pulse(delta: float, visual_track_speed: float) -> void:
	if drivetrain_pulse_strength <= 0.0:
		return
	var track_speed: float = absf(visual_track_speed)
	if track_speed <= 1.0:
		return
	var spacing: float = maxf(track_teeth_spacing, 2.0)
	_drivetrain_pulse_time += delta * track_speed / spacing * TAU
	var pulse: float = sin(_drivetrain_pulse_time) * clampf(track_speed / maxf(track_speed_at_drive_rpm, 1.0), 0.0, 1.5) * drivetrain_pulse_strength
	var track_visual: Node2D = get_node_or_null("TrackVisual") as Node2D
	if track_visual != null:
		track_visual.position += Vector2(0.0, pulse * 0.35)
	for wheel in wheels:
		if wheel.wheel_role != WheelSuspension2D.WheelRole.DRIVE or wheel.wheel_visual == null:
			continue
		var wire := wheel.wheel_visual.get_node_or_null("WheelWire") as Node2D
		if wire != null:
			wire.position = Vector2(0.0, pulse * 0.25)


func _update_effects(delta: float) -> void:
	_update_particle_list(_exhaust_particles, delta)
	_update_particle_list(_dust_particles, delta)
	_update_particle_list(_gravel_particles, delta)

	if exhaust_enabled and engine_enabled:
		_spawn_exhaust(delta)
	if dust_enabled:
		_spawn_track_ground_effects(delta)


func _update_particle_list(particles: Array[Dictionary], delta: float) -> void:
	for index in range(particles.size() - 1, -1, -1):
		var particle: Dictionary = particles[index]
		particle["age"] = float(particle["age"]) + delta
		if float(particle["age"]) >= float(particle["lifetime"]):
			particles.remove_at(index)
			continue
		var position: Vector2 = particle["position"] as Vector2
		var velocity: Vector2 = particle["velocity"] as Vector2
		particle["position"] = position + velocity * delta
		particle["velocity"] = velocity + Vector2.DOWN * float(particle.get("gravity", 0.0)) * delta
		particles[index] = particle


func _spawn_exhaust(delta: float) -> void:
	var rpm_ratio: float = clampf((_engine_rpm - idle_engine_rpm) / maxf(boost_engine_rpm - idle_engine_rpm, 1.0), 0.0, 1.0)
	var spawn_rate: float = lerpf(exhaust_spawn_rate_idle, exhaust_spawn_rate_high_rpm, pow(rpm_ratio, 0.75))
	_exhaust_spawn_accumulator += spawn_rate * delta
	while _exhaust_spawn_accumulator >= 1.0:
		_exhaust_spawn_accumulator -= 1.0
		var jitter: Vector2 = Vector2(randf_range(-1.5, 1.5), randf_range(-1.0, 1.0))
		var direction: Vector2 = -global_transform.x.normalized()
		var upward: Vector2 = Vector2.UP.rotated(global_rotation)
		var speed: float = lerpf(24.0, 78.0, rpm_ratio)
		var particle: Dictionary = {
			"position": _get_exhaust_port_global_position() + jitter,
			"velocity": direction * speed + upward * randf_range(6.0, 20.0) + Vector2(randf_range(-8.0, 8.0), randf_range(-5.0, 5.0)),
			"age": 0.0,
			"lifetime": exhaust_particle_lifetime * randf_range(0.75, 1.25),
			"size": randf_range(2.0, 4.5) + rpm_ratio * 3.0,
			"gravity": -10.0,
			"color": exhaust_smoke_color
		}
		_exhaust_particles.append(particle)


func _spawn_track_ground_effects(delta: float) -> void:
	if _grounded_wheels.is_empty():
		return

	var track_speed: float = absf(_commanded_track_speed)
	var speed_factor: float = clampf((track_speed - track_effect_speed_threshold) / maxf(track_speed_at_drive_rpm, 1.0), 0.0, 2.2)
	speed_factor = maxf(speed_factor, _slip_amount * 1.35)
	if speed_factor <= 0.01:
		return

	_dust_spawn_accumulator += dust_spawn_rate * speed_factor * delta
	while _dust_spawn_accumulator >= 1.0:
		_dust_spawn_accumulator -= 1.0
		var dust_wheel: WheelSuspension2D = _grounded_wheels[randi() % _grounded_wheels.size()]
		var dust_tangent: Vector2 = dust_wheel.ground_tangent.normalized() * -signf(_commanded_track_speed if absf(_commanded_track_speed) > 1.0 else get_current_speed())
		var dust_normal: Vector2 = dust_wheel.ground_normal.normalized()
		var dust_particle: Dictionary = {
			"position": _get_track_ground_contact_global(dust_wheel) + dust_tangent * randf_range(-3.0, 5.0) + dust_normal * randf_range(0.0, 2.5),
			"velocity": dust_tangent * randf_range(18.0, 70.0) * speed_factor + dust_normal * randf_range(10.0, 38.0),
			"age": 0.0,
			"lifetime": randf_range(0.38, 0.72),
			"size": randf_range(1.6, 4.8) * clampf(speed_factor, 0.6, 1.8),
			"gravity": 34.0,
			"color": dust_color
		}
		_dust_particles.append(dust_particle)

	_gravel_spawn_accumulator += gravel_spawn_rate * speed_factor * delta
	while _gravel_spawn_accumulator >= 1.0:
		_gravel_spawn_accumulator -= 1.0
		var gravel_wheel: WheelSuspension2D = _grounded_wheels[randi() % _grounded_wheels.size()]
		var gravel_tangent: Vector2 = gravel_wheel.ground_tangent.normalized() * -signf(_commanded_track_speed if absf(_commanded_track_speed) > 1.0 else get_current_speed())
		var gravel_normal: Vector2 = gravel_wheel.ground_normal.normalized()
		var gravel_particle: Dictionary = {
			"position": _get_track_ground_contact_global(gravel_wheel) + gravel_tangent * randf_range(-2.0, 4.0),
			"velocity": gravel_tangent * randf_range(38.0, 115.0) * speed_factor + gravel_normal * randf_range(26.0, 70.0),
			"age": 0.0,
			"lifetime": randf_range(0.28, 0.55),
			"size": randf_range(1.0, 2.2),
			"gravity": 170.0,
			"color": gravel_color
		}
		_gravel_particles.append(gravel_particle)


func _update_track_shape() -> void:
	if wheels.size() < 2:
		return

	var first: WheelSuspension2D = wheels.front()
	var last: WheelSuspension2D = wheels.back()
	var top_wheels := _get_top_track_wheels()
	var bottom_wheels := _get_bottom_track_wheels()
	var top_left: Vector2 = _get_wheel_edge_global(first, Vector2(-0.7, -0.7), track_slack * 0.25)
	var top_right: Vector2 = _get_wheel_edge_global(last, Vector2(0.7, -0.7), track_slack * 0.25)

	var outline_points := PackedVector2Array()
	outline_points.append(track_outline.to_local(top_left) if track_outline != null else Vector2.ZERO)
	for wheel in top_wheels:
		outline_points.append(track_outline.to_local(_get_wheel_edge_global(wheel, Vector2.UP, track_slack * 0.18)) if track_outline != null else Vector2.ZERO)
	outline_points.append(track_outline.to_local(top_right) if track_outline != null else Vector2.ZERO)
	for index in range(bottom_wheels.size() - 1, -1, -1):
		outline_points.append(track_outline.to_local(_get_bottom_track_visual_point_global(bottom_wheels[index])) if track_outline != null else Vector2.ZERO)
	outline_points.append(track_outline.to_local(top_left) if track_outline != null else Vector2.ZERO)

	if track_outline != null:
		track_outline.points = outline_points

	if track_fill != null:
		var fill_points := PackedVector2Array()
		fill_points.append(track_fill.to_local(top_left))
		for wheel in top_wheels:
			fill_points.append(track_fill.to_local(_get_wheel_edge_global(wheel, Vector2.UP, track_slack * 0.18)))
		fill_points.append(track_fill.to_local(top_right))
		for index in range(bottom_wheels.size() - 1, -1, -1):
			fill_points.append(track_fill.to_local(_get_bottom_track_visual_point_global(bottom_wheels[index])))
		track_fill.polygon = fill_points


func _get_track_point_global(wheel: WheelSuspension2D, slack: float) -> Vector2:
	var point: Vector2
	if wheel.wheel_visual != null:
		point = wheel.wheel_visual.global_position + Vector2.DOWN * wheel.wheel_radius
	else:
		point = wheel.global_position + Vector2.DOWN * (wheel.suspension_length + wheel.wheel_radius)
	return point + Vector2.DOWN * slack


func _get_wheel_visual_center_global(wheel: WheelSuspension2D) -> Vector2:
	if wheel.wheel_visual != null:
		return wheel.wheel_visual.global_position
	return wheel.global_position + Vector2.DOWN * wheel.suspension_length


func _get_wheel_edge_global(wheel: WheelSuspension2D, direction: Vector2, slack: float = 0.0) -> Vector2:
	var edge_direction: Vector2 = direction.normalized()
	if edge_direction == Vector2.ZERO:
		edge_direction = Vector2.DOWN
	return _get_wheel_visual_center_global(wheel) + edge_direction * (wheel.wheel_radius + slack)


func _get_rpm_boost_ratio() -> float:
	return clampf((_engine_rpm - drive_engine_rpm) / maxf(boost_engine_rpm - drive_engine_rpm, 1.0), 0.0, 1.0)


func _get_equipment_load_ratio() -> float:
	var base_mass: float = chassis_config.mass if chassis_config != null else maxf(mass - get_total_equipment_mass_kg(), 1.0)
	return clampf(get_total_equipment_mass_kg() / maxf(base_mass, 1.0), 0.0, 2.0)


func _get_equipment_power_scale() -> float:
	return clampf(1.0 - _get_equipment_load_ratio() * equipment_load_power_penalty, equipment_load_min_power_scale, 1.0)


func _get_equipment_speed_scale() -> float:
	return clampf(1.0 - _get_equipment_load_ratio() * equipment_load_speed_penalty, equipment_load_min_speed_scale, 1.0)


func _get_equipment_jump_scale() -> float:
	return clampf(1.0 - _get_equipment_load_ratio() * equipment_load_jump_penalty, equipment_load_min_jump_scale, 1.0)


func _get_commanded_track_speed() -> float:
	if not engine_enabled or absf(smoothed_throttle) < 0.01:
		return get_current_speed()
	var rpm_ratio: float = _engine_rpm / maxf(drive_engine_rpm, 1.0)
	return signf(smoothed_throttle) * track_speed_at_drive_rpm * rpm_ratio * absf(smoothed_throttle) * _get_equipment_speed_scale()


func _get_full_track_speed() -> float:
	var rpm_ratio: float = maxf(boost_engine_rpm, drive_engine_rpm) / maxf(drive_engine_rpm, 1.0)
	var configured_speed: float = track_speed_at_drive_rpm
	if engine_stats != null:
		configured_speed = engine_stats.max_speed
	return maxf(track_speed_at_drive_rpm * rpm_ratio, configured_speed) * _get_equipment_speed_scale()


func _get_track_power_speed_ratio(speed: float) -> float:
	var commanded_speed: float = absf(_commanded_track_speed)
	var reference_speed: float = maxf(maxf(commanded_speed, track_speed_at_drive_rpm * 0.35), 1.0)
	var raw_ratio: float = absf(speed) / reference_speed
	return smoothstep(track_power_fade_start_ratio, 1.0, raw_ratio)


func _get_visual_track_speed(current_speed: float, brake_lock: float) -> float:
	if brake_lock > 0.0:
		return 0.0
	var rpm_bias: float = clampf(track_visual_rpm_bias + _slip_amount * 0.18, 0.0, 1.0)
	var visual_speed: float = lerpf(current_speed, _commanded_track_speed, rpm_bias)
	visual_speed += _slip_direction * _slip_amount * slip_track_scroll_boost
	return visual_speed


func _get_exhaust_port_global_position() -> Vector2:
	if exhaust_port == null:
		exhaust_port = get_node_or_null(exhaust_port_path)
	if exhaust_port != null:
		return exhaust_port.to_global(exhaust_spawn_offset)
	return global_position + global_transform.x * -56.0 + global_transform.y * -16.0


func _get_track_ground_contact_global(wheel: WheelSuspension2D) -> Vector2:
	if wheel == null:
		return global_position
	var down_edge: Vector2 = _get_wheel_edge_global(wheel, Vector2.DOWN, track_bottom_slack)
	if wheel.is_grounded:
		return wheel.contact_point
	return down_edge


func _get_bottom_track_path_point_global(wheel: WheelSuspension2D) -> Vector2:
	if wheel == null:
		return global_position
	if wheel.is_grounded:
		return wheel.contact_point
	return _get_wheel_edge_global(wheel, Vector2.DOWN, track_bottom_slack)


func _get_bottom_track_visual_point_global(wheel: WheelSuspension2D) -> Vector2:
	if wheel == null:
		return global_position
	var base_point: Vector2 = _get_wheel_edge_global(wheel, Vector2.DOWN, track_bottom_slack)
	if not wheel.is_grounded:
		return base_point
	var toward_ground: Vector2 = wheel.contact_point - base_point
	var max_follow: float = maxf(track_visual_max_ground_follow, 0.0)
	if toward_ground.length() > max_follow:
		toward_ground = toward_ground.normalized() * max_follow
	return base_point + toward_ground * clampf(track_visual_ground_follow_ratio, 0.0, 1.0)


func _get_suspension_wheel_count() -> int:
	var count := 0
	for wheel in wheels:
		if wheel.participates_in_suspension():
			count += 1
	return count


func _get_top_track_wheels() -> Array[WheelSuspension2D]:
	var top_wheels: Array[WheelSuspension2D] = []
	for wheel in wheels:
		if wheel.wheel_role == WheelSuspension2D.WheelRole.RETURN_ROLLER:
			top_wheels.append(wheel)
	return top_wheels


func _get_bottom_track_wheels() -> Array[WheelSuspension2D]:
	var bottom_wheels: Array[WheelSuspension2D] = []
	for wheel in wheels:
		if wheel.participates_in_suspension():
			bottom_wheels.append(wheel)
	return bottom_wheels


func _get_brake_track_lock() -> float:
	return 1.0 if brake_input >= brake_track_lock_threshold else 0.0


func _draw() -> void:
	if draw_armor_bar:
		_draw_armor_bar()
	if exhaust_enabled:
		_draw_exhaust_particles()
	if dust_enabled:
		_draw_ground_effect_particles()
	if track_teeth_enabled:
		_draw_track_teeth()
	if g_force_marker_enabled:
		_draw_g_force_marker()
	if draw_track_effect_lines and _slip_amount > 0.05:
		_draw_slip_marks()
	if draw_track_effect_lines and _get_brake_track_lock() > 0.0:
		_draw_brake_skid_marks()

	if not debug_draw_enabled and (chassis_config == null or not chassis_config.debug_draw_enabled):
		return

	for wheel in wheels:
		if not wheel.participates_in_suspension():
			continue

		var ray_start_global: Vector2 = wheel.raycast.global_position if wheel.raycast != null else wheel.global_position
		var ray_start := to_local(ray_start_global)
		var ray_end := to_local(wheel.contact_point)
		draw_line(ray_start, ray_end, Color(0.3, 0.65, 1.0, 0.9), 1.0)

		var contact := to_local(_get_track_ground_contact_global(wheel))
		var color: Color = Color(0.2, 1.0, 0.3) if wheel.is_grounded else Color(1.0, 0.25, 0.2)
		draw_circle(contact, 2.5, color)

		if wheel.is_grounded:
			var force_end := to_local(_get_track_ground_contact_global(wheel) + wheel.get_force_vector() * 0.00035)
			draw_line(contact, force_end, Color(1.0, 0.85, 0.15), 2.0)

	draw_string(_debug_font, Vector2(-54.0, -46.0), "Grounded: %d/%d" % [_grounded_wheels.size(), _get_suspension_wheel_count()], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10.0, Color.WHITE)


func _get_armor_value_for_hit(local_hit: Vector2, local_direction: Vector2) -> float:
	if local_hit.x < -42.0 and local_direction.x > 0.0:
		return front_armor
	if local_hit.x > 42.0 and local_direction.x < 0.0:
		return rear_armor
	return side_armor


func _draw_armor_bar() -> void:
	var ratio := get_armor_ratio()
	var origin := Vector2(-66.0, -68.0)
	var size := Vector2(132.0, 6.0)
	var flash_alpha := _last_armor_hit_time / 0.3
	draw_rect(Rect2(origin - Vector2.ONE, size + Vector2(2, 2)), Color(0.02, 0.03, 0.02, 0.86))
	draw_rect(Rect2(origin, Vector2(size.x * ratio, size.y)), Color(0.22, 0.78, 0.35, 0.92).lerp(Color(0.95, 0.15, 0.08, 0.95), 1.0 - ratio))
	draw_rect(Rect2(origin, size), Color(0.88, 0.95, 0.82, 0.7 + flash_alpha * 0.25), false, 1.0)


func _draw_exhaust_particles() -> void:
	for particle in _exhaust_particles:
		var age: float = float(particle["age"])
		var lifetime: float = maxf(float(particle["lifetime"]), 0.001)
		var ratio: float = clampf(age / lifetime, 0.0, 1.0)
		var color: Color = particle["color"] as Color
		color.a *= 1.0 - ratio
		var size: float = float(particle["size"]) * lerpf(0.7, 1.75, ratio)
		var position: Vector2 = particle["position"] as Vector2
		draw_circle(to_local(position), size, color)


func _draw_ground_effect_particles() -> void:
	for dust_particle_data in _dust_particles:
		var dust_age: float = float(dust_particle_data["age"])
		var dust_lifetime: float = maxf(float(dust_particle_data["lifetime"]), 0.001)
		var dust_ratio: float = clampf(dust_age / dust_lifetime, 0.0, 1.0)
		var dust_particle_color: Color = dust_particle_data["color"] as Color
		dust_particle_color.a *= 1.0 - dust_ratio
		var dust_position: Vector2 = dust_particle_data["position"] as Vector2
		draw_circle(to_local(dust_position), float(dust_particle_data["size"]) * lerpf(0.7, 1.45, dust_ratio), dust_particle_color)

	for gravel_particle_data in _gravel_particles:
		var gravel_age: float = float(gravel_particle_data["age"])
		var gravel_lifetime: float = maxf(float(gravel_particle_data["lifetime"]), 0.001)
		var gravel_ratio: float = clampf(gravel_age / gravel_lifetime, 0.0, 1.0)
		var gravel_particle_color: Color = gravel_particle_data["color"] as Color
		gravel_particle_color.a *= 1.0 - gravel_ratio
		var gravel_position: Vector2 = gravel_particle_data["position"] as Vector2
		draw_circle(to_local(gravel_position), float(gravel_particle_data["size"]), gravel_particle_color)


func _draw_g_force_marker() -> void:
	var clamped_g: Vector2 = _g_force_vector.limit_length(4.0)
	var origin: Vector2 = g_force_marker_origin
	var point: Vector2 = origin + clamped_g * g_force_marker_scale
	draw_circle(origin, 2.0, g_force_marker_outline_color)
	draw_line(origin, point, g_force_marker_outline_color, 1.0)
	draw_circle(point, 4.0, g_force_marker_color)
	draw_arc(point, 5.5, 0.0, TAU, 18, g_force_marker_outline_color, 1.2)


func _draw_road_springs() -> void:
	for wheel in wheels:
		if wheel.wheel_role != WheelSuspension2D.WheelRole.ROAD or wheel.wheel_visual == null:
			continue
		var start: Vector2 = to_local(wheel.global_position) + road_spring_top_visual_offset
		var end: Vector2 = to_local(wheel.wheel_visual.global_position - Vector2.DOWN * wheel.wheel_radius * 0.45)
		_draw_spring_line(start, end)


func _draw_spring_line(start: Vector2, end: Vector2) -> void:
	var axis: Vector2 = end - start
	var length: float = axis.length()
	if length < 2.0:
		return

	var direction: Vector2 = axis / length
	var normal := Vector2(-direction.y, direction.x)
	var coils: int = maxi(road_spring_coils, 1)
	var points := PackedVector2Array()
	points.append(start)
	var segment_count := coils * 2
	for index in range(1, segment_count):
		var ratio := float(index) / float(segment_count)
		var side := -1.0 if index % 2 == 0 else 1.0
		points.append(start + axis * ratio + normal * road_spring_radius * side)
	points.append(end)

	for index in range(points.size() - 1):
		draw_line(points[index], points[index + 1], road_spring_color, road_spring_width)


func _update_suspension_visual_lines() -> void:
	if _suspension_visual_root == null or not is_instance_valid(_suspension_visual_root):
		_rebuild_suspension_visual_lines()
		return
	_suspension_visual_root.visible = road_springs_visible
	if not road_springs_visible:
		return

	var line_index := 0
	for wheel in wheels:
		if wheel.wheel_role != WheelSuspension2D.WheelRole.ROAD or wheel.wheel_visual == null:
			continue
		if line_index >= _suspension_visual_lines.size():
			_rebuild_suspension_visual_lines()
			return
		var line: Line2D = _suspension_visual_lines[line_index]
		var outline: Line2D = _suspension_visual_outline_lines[line_index] if line_index < _suspension_visual_outline_lines.size() else null
		var shadow: Line2D = _suspension_visual_shadow_lines[line_index] if line_index < _suspension_visual_shadow_lines.size() else null
		var dark_noise: Line2D = _suspension_visual_noise_dark_lines[line_index] if line_index < _suspension_visual_noise_dark_lines.size() else null
		var light_noise: Line2D = _suspension_visual_noise_light_lines[line_index] if line_index < _suspension_visual_noise_light_lines.size() else null
		var spring_points := _make_spring_points(
			to_local(wheel.global_position) + road_spring_top_visual_offset,
			to_local(wheel.wheel_visual.global_position - Vector2.DOWN * wheel.wheel_radius * 0.45)
		)
		if shadow != null and is_instance_valid(shadow):
			shadow.width = road_spring_width + road_spring_outline_extra_width
			shadow.default_color = road_spring_shadow_color
			shadow.points = _offset_points(spring_points, road_spring_shadow_offset)
		if outline != null and is_instance_valid(outline):
			outline.width = road_spring_width + road_spring_outline_extra_width
			outline.default_color = road_spring_outline_color
			outline.points = spring_points
		if line != null and is_instance_valid(line):
			line.width = road_spring_width
			line.default_color = road_spring_color
			line.points = spring_points
		if dark_noise != null and is_instance_valid(dark_noise):
			dark_noise.width = road_spring_noise_width
			dark_noise.default_color = road_spring_noise_dark_color
			dark_noise.visible = road_spring_noise_visible
			dark_noise.points = _make_spring_noise_points(spring_points, line_index, -1.0)
		if light_noise != null and is_instance_valid(light_noise):
			light_noise.width = road_spring_noise_width
			light_noise.default_color = road_spring_noise_light_color
			light_noise.visible = road_spring_noise_visible
			light_noise.points = _make_spring_noise_points(spring_points, line_index + 17, 1.0)
		line_index += 1

	for index in range(line_index, _suspension_visual_lines.size()):
		var extra_line := _suspension_visual_lines[index]
		if extra_line != null and is_instance_valid(extra_line):
			extra_line.points = PackedVector2Array()
	for index in range(line_index, _suspension_visual_outline_lines.size()):
		var extra_outline := _suspension_visual_outline_lines[index]
		if extra_outline != null and is_instance_valid(extra_outline):
			extra_outline.points = PackedVector2Array()
	for index in range(line_index, _suspension_visual_shadow_lines.size()):
		var extra_shadow := _suspension_visual_shadow_lines[index]
		if extra_shadow != null and is_instance_valid(extra_shadow):
			extra_shadow.points = PackedVector2Array()
	for index in range(line_index, _suspension_visual_noise_dark_lines.size()):
		var extra_dark_noise := _suspension_visual_noise_dark_lines[index]
		if extra_dark_noise != null and is_instance_valid(extra_dark_noise):
			extra_dark_noise.points = PackedVector2Array()
	for index in range(line_index, _suspension_visual_noise_light_lines.size()):
		var extra_light_noise := _suspension_visual_noise_light_lines[index]
		if extra_light_noise != null and is_instance_valid(extra_light_noise):
			extra_light_noise.points = PackedVector2Array()


func _make_spring_points(start: Vector2, end: Vector2) -> PackedVector2Array:
	var axis: Vector2 = end - start
	var length: float = axis.length()
	var points := PackedVector2Array()
	if length < 2.0:
		points.append(start)
		points.append(end)
		return points

	var direction: Vector2 = axis / length
	var normal := Vector2(-direction.y, direction.x)
	var coils: int = maxi(road_spring_coils, 1)
	points.append(start)
	var segment_count := coils * 2
	for index in range(1, segment_count):
		var ratio := float(index) / float(segment_count)
		var side := -1.0 if index % 2 == 0 else 1.0
		points.append(start + axis * ratio + normal * road_spring_radius * side)
	points.append(end)
	return points


func _offset_points(points: PackedVector2Array, offset: Vector2) -> PackedVector2Array:
	var offset_points := PackedVector2Array()
	for point in points:
		offset_points.append(point + offset)
	return offset_points


func _make_spring_noise_points(points: PackedVector2Array, seed_offset: int, side_sign: float) -> PackedVector2Array:
	if points.size() < 2:
		return points

	var noise_points := PackedVector2Array()
	for index in range(points.size()):
		var previous: Vector2 = points[maxi(index - 1, 0)]
		var next: Vector2 = points[mini(index + 1, points.size() - 1)]
		var tangent: Vector2 = next - previous
		var normal := Vector2.ZERO
		if tangent.length_squared() > 0.001:
			var direction: Vector2 = tangent.normalized()
			normal = Vector2(-direction.y, direction.x)
		var noise_step: int = int(abs(sin(float((index + 1) * 12 + seed_offset * 31)) * 1000.0)) % 3
		var noise_amount: float = road_spring_noise_offset * side_sign * (0.45 + float(noise_step) * 0.35)
		noise_points.append(points[index] + normal * noise_amount)
	return noise_points


func _draw_slip_marks() -> void:
	for wheel in _grounded_wheels:
		if wheel.drive_factor <= 0.0:
			continue
		var track_contact := _get_track_ground_contact_global(wheel)
		var contact: Vector2 = to_local(track_contact)
		var tangent: Vector2 = to_local(track_contact + wheel.ground_tangent) - contact
		tangent = tangent.normalized()
		var length: float = lerpf(5.0, 14.0, _slip_amount)
		var offset: float = 4.0
		draw_line(contact - tangent * offset, contact - tangent * (offset + length * _slip_direction), slip_color, 1.5)


func _draw_brake_skid_marks() -> void:
	var speed: float = get_current_speed()
	if absf(speed) < 6.0:
		return
	for wheel in _grounded_wheels:
		var track_contact := _get_track_ground_contact_global(wheel)
		var contact: Vector2 = to_local(track_contact)
		var tangent: Vector2 = to_local(track_contact + wheel.ground_tangent) - contact
		tangent = tangent.normalized() * -signf(speed)
		var length: float = clampf(absf(speed) * 0.08, 8.0, 24.0)
		draw_line(contact, contact + tangent * length, brake_skid_color, 2.0)


func _draw_track_teeth() -> void:
	if wheels.size() < 2:
		return

	var first: WheelSuspension2D = wheels.front()
	var last: WheelSuspension2D = wheels.back()
	var top_track_wheels := _get_top_track_wheels()
	var top_left: Vector2 = to_local(_get_wheel_edge_global(first, Vector2(-0.7, -0.7), track_slack * 0.25))
	var top_right: Vector2 = to_local(_get_wheel_edge_global(last, Vector2(0.7, -0.7), track_slack * 0.25))
	var bottom_points: PackedVector2Array = PackedVector2Array()
	for wheel in _get_bottom_track_wheels():
		bottom_points.append(to_local(_get_bottom_track_visual_point_global(wheel)))

	var top_points: PackedVector2Array = PackedVector2Array()
	top_points.append(top_left)
	for wheel in top_track_wheels:
		top_points.append(to_local(_get_wheel_edge_global(wheel, Vector2.UP, track_slack * 0.18)))
	top_points.append(top_right)

	if track_links_wire_enabled or track_link_texture_enabled:
		var path_points := PackedVector2Array()
		for point in top_points:
			path_points.append(point)
		for index in range(bottom_points.size() - 1, -1, -1):
			path_points.append(bottom_points[index])
		path_points.append(top_left)
		_draw_track_links_on_path(path_points)
		return

	for index in range(top_points.size() - 1):
		_draw_teeth_on_segment(top_points[index], top_points[index + 1], -1.0)

	for index in range(bottom_points.size() - 1):
		_draw_teeth_on_segment(bottom_points[index], bottom_points[index + 1], 1.0)


func _draw_track_links_on_path(path_points: PackedVector2Array) -> void:
	if path_points.size() < 2:
		return

	var spacing: float = maxf(track_teeth_spacing, 2.0)
	var path_length: float = _get_track_path_length(path_points)
	if path_length < 1.0:
		return

	var fixed_link_count: int = maxi(track_link_count, 0)
	if fixed_link_count > 0:
		spacing = path_length / float(fixed_link_count)
		var scroll_offset: float = fposmod(_track_scroll_offset, spacing)
		for link_index in range(fixed_link_count):
			var path_distance: float = fposmod(float(link_index) * spacing + scroll_offset, path_length)
			var sample: Dictionary = _sample_track_path(path_points, path_distance, path_length)
			var center: Vector2 = sample["point"] as Vector2
			var direction: Vector2 = sample["direction"] as Vector2
			_draw_single_track_link(center, direction, spacing)
		return

	var offset: float = fposmod(_track_scroll_offset, spacing)
	for index in range(path_points.size() - 1):
		var start: Vector2 = path_points[index]
		var end: Vector2 = path_points[index + 1]
		var segment: Vector2 = end - start
		var length: float = segment.length()
		if length < 1.0:
			continue
		var direction: Vector2 = segment / length
		var normal: Vector2 = Vector2(-direction.y, direction.x)
		var segment_mid: Vector2 = (start + end) * 0.5
		if normal.dot(segment_mid) < 0.0:
			normal = -normal
		var distance: float = -offset
		while distance < length:
			if distance >= 0.0:
				var center: Vector2 = start + direction * distance
				_draw_single_track_link(center, direction, spacing)
			distance += spacing


func _get_track_path_length(path_points: PackedVector2Array) -> float:
	var length_sum: float = 0.0
	for index in range(path_points.size() - 1):
		length_sum += path_points[index].distance_to(path_points[index + 1])
	return length_sum


func _sample_track_path(path_points: PackedVector2Array, path_distance: float, path_length: float) -> Dictionary:
	var remaining_distance: float = fposmod(path_distance, maxf(path_length, 1.0))
	for index in range(path_points.size() - 1):
		var start: Vector2 = path_points[index]
		var end: Vector2 = path_points[index + 1]
		var segment: Vector2 = end - start
		var segment_length: float = segment.length()
		if segment_length < 0.001:
			continue
		if remaining_distance <= segment_length:
			var direction: Vector2 = segment / segment_length
			return {
				"point": start + direction * remaining_distance,
				"direction": direction
			}
		remaining_distance -= segment_length

	var fallback_start: Vector2 = path_points[path_points.size() - 2]
	var fallback_end: Vector2 = path_points[path_points.size() - 1]
	var fallback_segment: Vector2 = fallback_end - fallback_start
	var fallback_direction: Vector2 = fallback_segment.normalized() if fallback_segment.length() > 0.001 else Vector2.RIGHT
	return {
		"point": fallback_end,
		"direction": fallback_direction
	}


func _draw_single_track_link(center: Vector2, direction: Vector2, spacing: float) -> void:
	if direction == Vector2.ZERO:
		return
	var link_direction: Vector2 = direction.normalized()
	var normal: Vector2 = Vector2(-link_direction.y, link_direction.x)
	if normal.dot(center) < 0.0:
		normal = -normal
	if track_link_texture_enabled:
		var texture_size: Vector2 = TRACK_LINK_TEXTURE.get_size()
		var draw_center: Vector2 = center + link_direction * track_link_texture_offset.x + normal * track_link_texture_offset.y
		draw_set_transform(draw_center, link_direction.angle(), Vector2.ONE)
		draw_texture(TRACK_LINK_TEXTURE, -texture_size * 0.5, track_link_texture_tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var half_link: float = minf(spacing * 0.42, 5.0)
	var depth: float = track_teeth_length
	var a: Vector2 = center - link_direction * half_link
	var b: Vector2 = center + link_direction * half_link
	var c: Vector2 = b + normal * depth
	var d: Vector2 = a + normal * depth
	draw_line(a, b, track_teeth_color, track_link_wire_width)
	draw_line(b, c, track_teeth_color, track_link_wire_width)
	draw_line(c, d, track_teeth_color, track_link_wire_width)
	draw_line(d, a, track_teeth_color, track_link_wire_width)


func _draw_teeth_on_segment(start: Vector2, end: Vector2, normal_sign: float) -> void:
	var segment: Vector2 = end - start
	var length: float = segment.length()
	if length < 1.0:
		return

	var direction: Vector2 = segment / length
	var normal: Vector2 = Vector2(-direction.y, direction.x) * normal_sign
	var spacing: float = maxf(track_teeth_spacing, 2.0)
	var offset: float = fposmod(_track_scroll_offset, spacing)
	var distance: float = -offset

	while distance < length:
		if distance >= 0.0:
			var center: Vector2 = start + direction * distance
			var a: Vector2 = center - direction * 2.5
			var b: Vector2 = center + direction * 2.5
			var c: Vector2 = b + normal * track_teeth_length
			var d: Vector2 = a + normal * track_teeth_length
			if track_links_wire_enabled:
				draw_line(a, b, track_teeth_color, track_link_wire_width)
				draw_line(b, c, track_teeth_color, track_link_wire_width)
				draw_line(c, d, track_teeth_color, track_link_wire_width)
				draw_line(d, a, track_teeth_color, track_link_wire_width)
			else:
				draw_colored_polygon(PackedVector2Array([a, b, c, d]), track_teeth_color)
		distance += spacing
