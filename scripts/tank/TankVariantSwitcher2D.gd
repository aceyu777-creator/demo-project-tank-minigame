class_name TankVariantSwitcher2D
extends Node

## Runtime tank variant switcher for the test chassis.
## Press [ and ] to cycle stronger chassis, engines, and weapon layouts.

const WheelSuspensionScript := preload("res://scripts/tank/WheelSuspension2D.gd")
const KEY_LEFT_BRACKET_CODE := 91
const KEY_RIGHT_BRACKET_CODE := 93
const SPRING_END_MARKER_COLOR := Color(77.0 / 255.0, 64.0 / 255.0, 40.0 / 255.0, 1.0)

@export var chassis_path: NodePath = NodePath("..")
@export var turret_path: NodePath = NodePath("../TurretSystem")
@export var suspension_points_path: NodePath = NodePath("../SuspensionPoints")
@export var collision_shape_path: NodePath = NodePath("../CollisionShape2D")
@export var body_visual_path: NodePath = NodePath("../BodyVisual")
@export var apply_first_variant_on_ready: bool = true
@export var switch_cooldown: float = 0.18
@export_range(0.0, 1.0, 0.01) var wireframe_alpha: float = 0.3
@export var program_wireframes_visible: bool = false

var _variant_index: int = 0
var _switch_cooldown_left: float = 0.0
var _variants: Array[Dictionary] = []

@onready var chassis: TankChassis2D = get_node_or_null(chassis_path) as TankChassis2D
@onready var turret: TankTurret2D = get_node_or_null(turret_path) as TankTurret2D
@onready var suspension_points: Node2D = get_node_or_null(suspension_points_path) as Node2D
@onready var collision_shape: CollisionShape2D = get_node_or_null(collision_shape_path) as CollisionShape2D
@onready var body_visual: Node2D = get_node_or_null(body_visual_path) as Node2D


func _ready() -> void:
	_variants = _build_variants()
	if apply_first_variant_on_ready and not _variants.is_empty():
		_variant_index = _find_variant_index("Pocket Assault Wireframe")
		_apply_variant(_variant_index)


func _physics_process(delta: float) -> void:
	_switch_cooldown_left = maxf(_switch_cooldown_left - delta, 0.0)


func _unhandled_input(event: InputEvent) -> void:
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	if _switch_cooldown_left > 0.0:
		return

	var physical_key := int(key_event.physical_keycode)
	if physical_key == KEY_LEFT_BRACKET_CODE:
		_cycle_variant(-1)
	elif physical_key == KEY_RIGHT_BRACKET_CODE:
		_cycle_variant(1)


func _cycle_variant(direction: int) -> void:
	if _variants.is_empty():
		return
	_variant_index = wrapi(_variant_index + direction, 0, _variants.size())
	_apply_variant(_variant_index)
	_switch_cooldown_left = switch_cooldown


func _apply_variant(index: int) -> void:
	if chassis == null:
		return
	var variant: Dictionary = _variants[index]

	_apply_engine(variant)
	_apply_chassis(variant)
	_rebuild_wheels(variant)
	chassis.refresh_wheels()
	_apply_current_config_to_wheels()
	_apply_hull_visual(variant)
	_apply_turret(variant)
	if turret != null and turret.has_method("recapture_manual_mount_bases"):
		turret.call("recapture_manual_mount_bases")
	if turret != null and turret.has_method("apply_manual_mount_offsets"):
		turret.call("apply_manual_mount_offsets")
	if turret != null and turret.has_method("refresh_current_main_cannon_weight"):
		turret.call("refresh_current_main_cannon_weight")
	_apply_program_wire_visibility()

	chassis.set_boost(0.0)
	chassis.set_throttle(0.0)
	if turret != null:
		turret.set_aim_input(0.0)


func _find_variant_index(variant_name: String) -> int:
	for i in range(_variants.size()):
		if String(_variants[i].get("name", "")) == variant_name:
			return i
	return 0


func _is_leopard_style(variant: Dictionary) -> bool:
	return bool(variant.get("leopard_visual", false)) or bool(variant.get("leopard_clean_visual", false))


func _is_wire_style(variant: Dictionary) -> bool:
	return bool(variant.get("leopard_clean_visual", false)) or bool(variant.get("blueprint_wire_visual", false))


func _get_wire_wheel_color(role: int) -> Color:
	if role == WheelSuspension2D.WheelRole.DRIVE:
		return _with_wire_alpha(Color(0.0, 0.784, 0.0, 1.0))
	if role == WheelSuspension2D.WheelRole.IDLER:
		return _with_wire_alpha(Color(0.6, 1.0, 0.0, 1.0))
	if role == WheelSuspension2D.WheelRole.RETURN_ROLLER:
		return _with_wire_alpha(Color(0.6, 0.0, 1.0, 1.0))
	return _with_wire_alpha(SPRING_END_MARKER_COLOR)


func _with_wire_alpha(color: Color) -> Color:
	color.a = wireframe_alpha if program_wireframes_visible else 0.0
	return color


func _apply_engine(variant: Dictionary) -> void:
	var engine := TankEngineStats.new()
	engine.engine_power = float(variant["engine_power"])
	engine.max_speed = float(variant["max_speed"])
	engine.acceleration = float(variant["acceleration"])
	engine.brake_force = float(variant["brake_force"])
	engine.reverse_power = float(variant["reverse_power"])
	engine.engine_response = float(variant["engine_response"])
	engine.idle_power = float(variant["idle_power"])
	chassis.engine_stats = engine

	chassis.boost_power_multiplier = float(variant["boost_power_multiplier"])
	chassis.boost_max_speed_multiplier = float(variant["boost_max_speed_multiplier"])
	chassis.drive_engine_rpm = float(variant["drive_engine_rpm"])
	chassis.boost_engine_rpm = float(variant["boost_engine_rpm"])
	chassis.track_speed_at_drive_rpm = float(variant["track_speed_at_drive_rpm"])
	chassis.hard_max_speed_limit_enabled = bool(variant.get("hard_max_speed_limit_enabled", false))
	chassis.track_power_fade_start_ratio = float(variant.get("track_power_fade_start_ratio", 0.86))
	chassis.track_overspeed_drag_rate = float(variant.get("track_overspeed_drag_rate", 0.95))
	chassis.engine_hold_force = float(variant["engine_hold_force"])
	chassis.track_rolling_drag_rate = float(variant["track_rolling_drag_rate"])
	chassis.drivetrain_engine_brake_rate = float(variant["drivetrain_engine_brake_rate"])
	chassis.drivetrain_reverse_brake_rate = float(variant["drivetrain_reverse_brake_rate"])
	chassis.track_static_grip_speed = float(variant["track_static_grip_speed"])
	chassis.track_static_grip_rate = float(variant["track_static_grip_rate"])
	chassis.armor_max_health = float(variant["armor_max_health"])
	chassis.front_armor = float(variant["front_armor"])
	chassis.side_armor = float(variant["side_armor"])
	chassis.rear_armor = float(variant["rear_armor"])
	chassis.track_teeth_spacing = float(variant["track_teeth_spacing"])
	chassis.track_teeth_length = float(variant.get("track_teeth_length", 7.0))
	chassis.track_teeth_color = variant.get("track_teeth_color", Color(0.133, 0.133, 0.133, 1.0)) as Color
	chassis.track_links_wire_enabled = bool(variant.get("track_links_wire_enabled", false))
	chassis.track_link_texture_enabled = bool(variant.get("track_link_texture_enabled", true))
	chassis.track_link_texture_tint = variant.get("track_link_texture_tint", Color.WHITE) as Color
	chassis.track_link_texture_offset = variant.get("track_link_texture_offset", Vector2.ZERO) as Vector2
	chassis.track_link_count = int(variant.get("track_link_count", 0))
	chassis.track_link_wire_width = float(variant.get("track_link_wire_width", 1.2))
	chassis.track_contact_sampling_enabled = bool(variant.get("track_contact_sampling_enabled", true))
	chassis.track_contact_start_ratio = float(variant.get("track_contact_start_ratio", 0.92))
	chassis.track_contact_extra_length = float(variant.get("track_contact_extra_length", 10.0))
	chassis.track_visual_ground_follow_ratio = float(variant.get("track_visual_ground_follow_ratio", 0.22))
	chassis.track_visual_max_ground_follow = float(variant.get("track_visual_max_ground_follow", 5.0))
	chassis.track_slack = float(variant.get("track_slack", 5.0))
	chassis.track_bottom_slack = float(variant.get("track_bottom_slack", 2.0))
	chassis.engine_to_armor_shake_ratio = float(variant.get("engine_to_armor_shake_ratio", 0.5))
	chassis.engine_shake_multiplier = float(variant.get("engine_shake_multiplier", 1.0))
	chassis.engine_to_body_shake_delay = float(variant.get("engine_to_body_shake_delay", 0.2))
	chassis.engine_to_track_shake_delay = float(variant.get("engine_to_track_shake_delay", 0.08))
	chassis.engine_to_track_shake_ratio = float(variant.get("engine_to_track_shake_ratio", 0.35))
	chassis.engine_to_physics_shake_ratio = float(variant.get("engine_to_physics_shake_ratio", 0.22))
	chassis.drivetrain_pulse_strength = float(variant.get("drivetrain_pulse_strength", 1.0))
	chassis.g_force_marker_enabled = bool(variant.get("g_force_marker_enabled", true))


func _apply_chassis(variant: Dictionary) -> void:
	var visual_scale: float = float(variant.get("tank_scale", 1.0))
	chassis.equipment_mass_kg = 0.0
	chassis.mass = float(variant["mass"])
	chassis.gravity_scale = float(variant["gravity_scale"])
	chassis.linear_damp = float(variant["linear_damp"])
	chassis.angular_damp = float(variant["angular_damp"])
	chassis.draw_armor_bar = bool(variant.get("draw_armor_bar", false))
	chassis.recoil_torque_scale = float(variant.get("recoil_torque_scale", 4.5))
	chassis.max_recoil_torque_impulse = float(variant.get("max_recoil_torque_impulse", 0.0))
	chassis.stabilization_angular_damping_ratio = float(variant.get("stabilization_angular_damping_ratio", 0.18))
	chassis.external_armor_enabled = bool(variant.get("external_armor_enabled", false))
	chassis.external_armor_plate_count = int(variant.get("external_armor_plate_count", 9))
	chassis.external_armor_plate_health = float(variant.get("external_armor_plate_health", 180.0))
	chassis.external_armor_plate_size = variant.get("external_armor_plate_size", Vector2(18.0, 24.0)) as Vector2
	chassis.external_armor_start = variant.get("external_armor_start", Vector2(0.0, 7.0)) as Vector2
	chassis.external_armor_spacing = float(variant.get("external_armor_spacing", 19.0))
	chassis.external_armor_color = variant.get("external_armor_color", Color(0.47, 0.28, 0.13, 1.0)) as Color
	chassis.external_armor_hit_radius = float(variant.get("external_armor_hit_radius", 18.0))
	chassis.chain_armor_enabled = bool(variant.get("chain_armor_enabled", false))
	chassis.chain_armor_count = int(variant.get("chain_armor_count", 9))
	chassis.chain_armor_segments = int(variant.get("chain_armor_segments", 4))
	chassis.chain_armor_health = float(variant.get("chain_armor_health", 90.0))
	chassis.chain_armor_start = variant.get("chain_armor_start", Vector2(0.0, 17.0)) as Vector2
	chassis.chain_armor_spacing = float(variant.get("chain_armor_spacing", 18.0))
	chassis.chain_armor_link_length = float(variant.get("chain_armor_link_length", 8.0))
	chassis.chain_armor_link_radius = float(variant.get("chain_armor_link_radius", 2.7))
	chassis.chain_armor_bottom_plate_size = variant.get("chain_armor_bottom_plate_size", Vector2(10.0, 8.0)) as Vector2
	chassis.chain_armor_collision_radius = float(variant.get("chain_armor_collision_radius", 7.0))
	chassis.chain_armor_hit_radius = float(variant.get("chain_armor_hit_radius", 13.0))
	chassis.chain_armor_color = variant.get("chain_armor_color", Color(0.36, 0.22, 0.1, 1.0)) as Color

	var config := TankChassisConfig.new()
	config.mass = float(variant["mass"])
	config.gravity_scale = float(variant["gravity_scale"])
	config.suspension_length = float(variant["suspension_length"])
	config.default_spring_strength = float(variant["spring_strength"])
	config.default_damping = float(variant["damping"])
	config.max_angular_velocity = float(variant["max_angular_velocity"])
	config.stabilization_strength = float(variant["stabilization_strength"])
	config.air_rotation_damping = 0.94
	config.side_friction = float(variant["side_friction"])
	config.wheel_count = int(variant["road_wheels"])
	config.wheel_spacing = float(variant["wheel_spacing"])
	config.wheel_start_offset = Vector2(-float(variant["body_half_width"]) + 36.0 * visual_scale, 18.0 * visual_scale)
	config.chassis_size = Vector2(float(variant["body_half_width"]) * 2.0, float(variant["body_height"]))
	config.track_visual_enabled = true
	config.debug_draw_enabled = false
	chassis.chassis_config = config

	if collision_shape != null and collision_shape.shape is RectangleShape2D:
		var rect := collision_shape.shape as RectangleShape2D
		rect.size = config.chassis_size
	chassis.call_deferred("_rebuild_external_armor_plates")
	chassis.call_deferred("_rebuild_chain_armor")


func _apply_current_config_to_wheels() -> void:
	if chassis == null or chassis.chassis_config == null:
		return
	for wheel in chassis.wheels:
		if is_instance_valid(wheel):
			wheel.apply_config(chassis.chassis_config)


func _apply_program_wire_visibility() -> void:
	if chassis == null:
		return

	# Hide generated measuring/wireframe lines, but keep the physical road-wheel springs.
	_set_generated_line_visibility(chassis, program_wireframes_visible)
	_set_generated_marker_visibility(chassis, program_wireframes_visible)
	var suspension_visual := chassis.get_node_or_null("SuspensionVisual") as Node
	if suspension_visual != null:
		_set_generated_line_visibility(suspension_visual, true)

	chassis.debug_draw_enabled = false
	chassis.g_force_marker_enabled = false
	chassis.track_links_wire_enabled = false
	chassis.draw_track_effect_lines = false
	chassis.road_springs_visible = true
	chassis.queue_redraw()


func _set_generated_line_visibility(root: Node, visible: bool) -> void:
	for child in root.get_children():
		var line := child as Line2D
		if line != null:
			line.visible = visible
		_set_generated_line_visibility(child, visible)


func _set_generated_marker_visibility(root: Node, visible: bool) -> void:
	for child in root.get_children():
		var canvas_item := child as CanvasItem
		if canvas_item != null and _is_generated_wire_marker_name(String(child.name)):
			canvas_item.visible = visible
		_set_generated_marker_visibility(child, visible)


func _is_generated_wire_marker_name(node_name: String) -> bool:
	return (
		node_name.contains("Blueprint")
		or node_name.contains("Wire")
		or node_name.contains("Marker")
		or node_name == "WheelSpoke"
		or node_name == "RaycastStartMarker"
	)


func _rebuild_wheels(variant: Dictionary) -> void:
	if suspension_points == null:
		return
	for child in suspension_points.get_children():
		suspension_points.remove_child(child)
		child.free()

	var road_count := int(variant["road_wheels"])
	var visual_scale: float = float(variant.get("tank_scale", 1.0))
	var spacing := float(variant["wheel_spacing"])
	var half_width := float(variant["body_half_width"])
	var start_x := -spacing * float(road_count - 1) * 0.5
	var road_y := float(variant["road_y"])
	var road_radius := float(variant.get("road_wheel_radius", 9.0))
	var idler_radius := float(variant.get("idler_radius", 14.0))
	var drive_radius := float(variant.get("drive_radius", 15.0))
	var return_radius := float(variant.get("return_roller_radius", 5.0))

	_create_wheel("IdlerWheel", Vector2(start_x - spacing * 0.95, road_y - 2.0 * visual_scale), WheelSuspension2D.WheelRole.IDLER, idler_radius, 0.15, 1.05, 0.88, 0.0, 18.0 * visual_scale, 32.0 * visual_scale, 0)
	for i in range(road_count):
		var compression_scale := 1.0 + (0.08 if i % 2 == 0 else 0.0)
		_create_wheel("RoadWheel_%02d" % (i + 1), Vector2(start_x + spacing * i, road_y), WheelSuspension2D.WheelRole.ROAD, road_radius, 0.55, compression_scale, 0.92, 0.0, 16.0 * visual_scale, 32.0 * visual_scale, 0)

	var return_count := int(variant.get("return_rollers", maxi(2, int(ceil(float(road_count) / 3.0)))))
	for i in range(return_count):
		var t := 0.0 if return_count == 1 else float(i) / float(return_count - 1)
		var x := lerpf(start_x - spacing * 0.25, start_x + spacing * float(road_count - 1) + spacing * 0.25, t)
		_create_wheel("ReturnRoller_%02d" % (i + 1), Vector2(x, road_y - 10.0 * visual_scale), WheelSuspension2D.WheelRole.RETURN_ROLLER, return_radius, 0.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0)

	_create_wheel("DriveSprocket", Vector2(start_x + spacing * float(road_count - 1) + spacing * 0.98, road_y - 2.0 * visual_scale), WheelSuspension2D.WheelRole.DRIVE, drive_radius, 1.0, 1.02, 0.9, 0.0, 21.0 * visual_scale, 34.0 * visual_scale, int(variant["drive_teeth"]))

	# The wider hull keeps the upper track visually contained after rebuilding.
	if body_visual != null:
		body_visual.position.x = clampf(body_visual.position.x, -half_width, half_width)


func _create_wheel(wheel_name: String, wheel_position: Vector2, role: int, radius: float, drive_factor: float, suspension_scale: float, spring_scale: float, visual_offset: float, min_extension: float, max_extension: float, tooth_count: int) -> void:
	var wheel := Node2D.new()
	wheel.name = wheel_name
	wheel.position = wheel_position
	wheel.set_script(WheelSuspensionScript)
	wheel.set("wheel_role", role)
	wheel.set("wheel_radius", radius)
	wheel.set("drive_factor", drive_factor)
	wheel.set("suspension_length_scale", suspension_scale)
	wheel.set("spring_strength_scale", spring_scale)
	wheel.set("damping_scale", 1.0)
	wheel.set("visual_height_offset", visual_offset)
	wheel.set("min_visual_extension", min_extension)
	wheel.set("max_visual_extension", max_extension)
	wheel.set("visual_compression_scale", 1.08)

	if role != WheelSuspension2D.WheelRole.RETURN_ROLLER:
		var raycast := RayCast2D.new()
		raycast.name = "RayCast2D"
		raycast.enabled = true
		raycast.hit_from_inside = true
		raycast.target_position = Vector2(0.0, 64.0)
		wheel.add_child(raycast)

	var visual := Polygon2D.new()
	visual.name = "WheelVisual"
	if _is_wire_style(_variants[_variant_index]):
		visual.color = Color(0.0, 0.0, 0.0, 0.0)
	elif _is_leopard_style(_variants[_variant_index]):
		if role == WheelSuspension2D.WheelRole.IDLER:
			visual.color = Color(0.82, 0.47, 0.03, 1.0)
		elif role == WheelSuspension2D.WheelRole.DRIVE:
			visual.color = Color(0.06, 0.36, 0.3, 1.0)
		elif role == WheelSuspension2D.WheelRole.RETURN_ROLLER:
			visual.color = Color(0.45, 0.46, 0.44, 1.0)
		else:
			visual.color = Color(0.28, 0.8, 0.22, 1.0)
	else:
		visual.color = Color(0.05, 0.22, 0.12, 1.0)
	visual.polygon = _make_wheel_polygon(radius, tooth_count)
	wheel.add_child(visual)

	if _is_wire_style(_variants[_variant_index]):
		var outline := Line2D.new()
		outline.name = "WheelWire"
		if tooth_count > 0:
			outline.points = _make_closed_polyline(_make_wheel_polygon(radius, tooth_count))
		else:
			outline.points = _make_circle_polyline(radius)
		outline.width = 2.0
		outline.default_color = _get_wire_wheel_color(role)
		visual.add_child(outline)

	var spoke := Line2D.new()
	spoke.name = "WheelSpoke"
	spoke.points = PackedVector2Array([Vector2(-radius * 0.78, 0.0), Vector2(radius * 0.78, 0.0)])
	spoke.width = 3.0 if role == WheelSuspension2D.WheelRole.DRIVE else 2.0
	spoke.default_color = _get_wire_wheel_color(role) if _is_wire_style(_variants[_variant_index]) else Color(0.55, 0.72, 0.36, 1.0)
	visual.add_child(spoke)

	if bool(_variants[_variant_index].get("blueprint_wire_visual", false)) and role == WheelSuspension2D.WheelRole.ROAD:
		var ray_marker := Line2D.new()
		ray_marker.name = "RaycastStartMarker"
		ray_marker.points = _make_circle_polyline(3.5, 16)
		ray_marker.width = 2.0
		ray_marker.default_color = SPRING_END_MARKER_COLOR
		wheel.add_child(ray_marker)

	if role == WheelSuspension2D.WheelRole.ROAD and _is_leopard_style(_variants[_variant_index]):
		var hub := Polygon2D.new()
		hub.name = "WheelHub"
		hub.color = Color(0.0, 0.0, 0.0, 0.0) if _is_wire_style(_variants[_variant_index]) else Color(0.1, 0.45, 0.12, 1.0)
		hub.polygon = _make_wheel_polygon(radius * 0.42, 0)
		visual.add_child(hub)

	suspension_points.add_child(wheel)


func _apply_hull_visual(variant: Dictionary) -> void:
	if body_visual == null:
		return
	if bool(variant.get("blueprint_wire_visual", false)):
		_clear_leopard_hull_details()
		_apply_blueprint_wire_hull_visual(variant)
		return
	if bool(variant.get("leopard_clean_visual", false)):
		_clear_leopard_hull_details()
		_apply_leopard_clean_hull_visual(variant)
		return
	if bool(variant.get("leopard_visual", false)):
		_apply_leopard_hull_visual(variant)
		return
	_clear_leopard_hull_details()
	_set_body_color("BodyBlock", Color(0.22, 0.35, 0.22, 1.0))
	_set_body_color("BodyHighlight", Color(0.35, 0.48, 0.28, 1.0))
	_set_body_color("ArmorPlate", Color(0.14, 0.22, 0.15, 1.0))
	_set_body_color("SideArmorSkirt", Color(0.12, 0.19, 0.13, 1.0))
	var half_width := float(variant["body_half_width"])
	var body_top := -float(variant["body_height"]) * 0.62
	var body_bottom := 9.0

	_set_polygon("BodyBlock", PackedVector2Array([
		Vector2(-half_width, body_top + 3.0),
		Vector2(half_width - 14.0, body_top),
		Vector2(half_width, -8.0),
		Vector2(half_width - 6.0, body_bottom),
		Vector2(-half_width + 8.0, body_bottom),
		Vector2(-half_width - 5.0, -4.0)
	]))
	_set_polygon("BodyHighlight", PackedVector2Array([
		Vector2(-half_width + 12.0, body_top + 7.0),
		Vector2(half_width - 26.0, body_top + 5.0),
		Vector2(half_width - 12.0, -9.0),
		Vector2(-half_width + 8.0, -7.0)
	]))
	_set_polygon("SideArmorSkirt", PackedVector2Array([
		Vector2(-half_width + 8.0, -2.0),
		Vector2(half_width - 8.0, -2.0),
		Vector2(half_width - 3.0, body_bottom),
		Vector2(-half_width + 3.0, body_bottom)
	]))


func _apply_blueprint_wire_hull_visual(variant: Dictionary) -> void:
	var half_width := float(variant["body_half_width"])
	var s: float = float(variant.get("tank_scale", 1.0))
	var chassis_color := Color(0.0, 0.4, 1.0, 1.0)
	var engine_color := Color(1.0, 0.831, 0.0, 1.0)
	var exhaust_color := Color(0.0, 0.0, 0.0, 1.0)
	var track_color := Color(0.133, 0.133, 0.133, 1.0)
	var ground_color := Color(0.0, 1.0, 0.4, 1.0)
	var transparent := Color(0.0, 0.0, 0.0, 0.0)

	_set_body_color("BodyBlock", transparent)
	_set_body_color("BodyHighlight", transparent)
	_set_body_color("ArmorPlate", transparent)
	_set_body_color("SideArmorSkirt", transparent)

	var hull_points := PackedVector2Array([
		Vector2(-half_width + 10.0 * s, 18.0 * s),
		Vector2(-half_width + 28.0 * s, -18.0 * s),
		Vector2(half_width - 20.0 * s, -18.0 * s),
		Vector2(half_width - 6.0 * s, 18.0 * s)
	])
	_set_polygon("BodyBlock", hull_points)
	_set_polygon("SideArmorSkirt", PackedVector2Array([
		Vector2(-half_width + 20.0 * s, -3.0 * s),
		Vector2(half_width - 20.0 * s, -3.0 * s),
		Vector2(half_width - 8.0 * s, 25.0 * s),
		Vector2(-half_width + 12.0 * s, 25.0 * s)
	]))

	var engine := _ensure_body_polygon("LeopardRearStorageBox", 7)
	engine.color = transparent
	engine.polygon = PackedVector2Array([
		Vector2(-half_width + 8.0 * s, 1.0 * s),
		Vector2(-half_width + 40.0 * s, 1.0 * s),
		Vector2(-half_width + 40.0 * s, 23.0 * s),
		Vector2(-half_width + 8.0 * s, 23.0 * s)
	])

	_set_body_wire("LeopardWireHull", hull_points, chassis_color, 2.5 * s)
	_set_body_wire("LeopardWireSideSkirt", PackedVector2Array([
		Vector2(-half_width + 16.0 * s, 10.0 * s),
		Vector2(half_width - 14.0 * s, 10.0 * s),
		Vector2(half_width - 6.0 * s, 29.0 * s),
		Vector2(-half_width + 10.0 * s, 29.0 * s)
	]), chassis_color, 2.0 * s)
	_set_body_wire("LeopardWireTrackEnvelope", PackedVector2Array([
		Vector2(-half_width + 3.0 * s, 23.0 * s),
		Vector2(-half_width + 30.0 * s, 43.0 * s),
		Vector2(half_width - 28.0 * s, 43.0 * s),
		Vector2(half_width - 3.0 * s, 24.0 * s),
		Vector2(half_width - 26.0 * s, 14.0 * s),
		Vector2(-half_width + 30.0 * s, 14.0 * s)
	]), track_color, 3.0 * s)
	var contact := _ensure_body_line("BlueprintGroundContact", 3.0 * s)
	contact.default_color = ground_color
	contact.points = PackedVector2Array([
		Vector2(-half_width + 32.0 * s, 43.0 * s),
		Vector2(half_width - 30.0 * s, 43.0 * s)
	])
	_set_body_wire("BlueprintEngineModule", PackedVector2Array([
		Vector2(-half_width + 8.0 * s, 1.0 * s),
		Vector2(-half_width + 40.0 * s, 1.0 * s),
		Vector2(-half_width + 40.0 * s, 23.0 * s),
		Vector2(-half_width + 8.0 * s, 23.0 * s)
	]), engine_color, 2.2 * s)
	_set_body_wire("BlueprintEngineCore", PackedVector2Array([
		Vector2(-half_width + 13.0 * s, 6.0 * s),
		Vector2(-half_width + 35.0 * s, 6.0 * s),
		Vector2(-half_width + 35.0 * s, 18.0 * s),
		Vector2(-half_width + 13.0 * s, 18.0 * s)
	]), engine_color, 1.5 * s)
	for cylinder_index in range(3):
		var cylinder_x := -half_width + 14.0 * s + float(cylinder_index) * 8.0 * s
		_set_body_wire("BlueprintEngineCylinder_%02d" % (cylinder_index + 1), PackedVector2Array([
			Vector2(cylinder_x, 8.0 * s),
			Vector2(cylinder_x + 4.0 * s, 8.0 * s),
			Vector2(cylinder_x + 4.0 * s, 16.0 * s),
			Vector2(cylinder_x, 16.0 * s)
		]), engine_color, 1.2 * s)
	var default_pipe_points: Array[Vector2] = [
		Vector2(-half_width + 10.0 * s, 6.0 * s),
		Vector2(-half_width - 3.0 * s, -2.0 * s),
		Vector2(-half_width - 16.0 * s, -2.0 * s)
	]
	var pipe_points: Array = variant.get("blueprint_exhaust_pipe_points", default_pipe_points) as Array
	if pipe_points.is_empty():
		pipe_points = default_pipe_points
	var exhaust_exit: Vector2 = pipe_points.back() as Vector2
	var exhaust_polyline := PackedVector2Array()
	for pipe_point in pipe_points:
		exhaust_polyline.append(pipe_point as Vector2)
	var exhaust_pipe := _ensure_body_line("BlueprintExhaustPipe", 2.0 * s)
	exhaust_pipe.default_color = exhaust_color
	exhaust_pipe.points = exhaust_polyline
	var exhaust_port_node := body_visual.get_node_or_null("ExhaustPort") as Node2D
	if exhaust_port_node == null:
		exhaust_port_node = Node2D.new()
		exhaust_port_node.name = "ExhaustPort"
		body_visual.add_child(exhaust_port_node)
	exhaust_port_node.position = exhaust_exit
	_set_body_marker("BlueprintExhaustPort", exhaust_exit, 2.5 * s, Color(0.0, 0.0, 0.0, 0.0), engine_color)
	_set_body_marker("BlueprintCenterOfMass", Vector2.ZERO, 4.0 * s, Color.WHITE, Color(1.0, 0.0, 0.0, 1.0))


func _apply_leopard_clean_hull_visual(variant: Dictionary) -> void:
	var half_width := float(variant.get("wire_hull_half_width", variant["body_half_width"]))
	var hull_top := float(variant.get("wire_hull_top_y", -28.0))
	var hull_bottom := float(variant.get("wire_hull_bottom_y", 29.0))
	var hull_front_slope := float(variant.get("wire_hull_front_slope", 34.0))
	var hull_rear_slope := float(variant.get("wire_hull_rear_slope", 34.0))
	var hull_rear_tip := float(variant.get("wire_hull_rear_tip", 8.0))
	var deck_front := float(variant.get("wire_deck_front_x", -92.0))
	var deck_rear := float(variant.get("wire_deck_rear_x", 84.0))
	var deck_top := float(variant.get("wire_deck_top_y", -25.0))
	var deck_bottom := float(variant.get("wire_deck_bottom_y", 13.0))
	var skirt_front := float(variant.get("wire_skirt_front_x", -138.0))
	var skirt_rear := float(variant.get("wire_skirt_rear_x", 132.0))
	var skirt_top := float(variant.get("wire_skirt_top_y", -2.0))
	var skirt_bottom := float(variant.get("wire_skirt_bottom_y", 26.0))
	var track_front := float(variant.get("wire_track_front_x", -168.0))
	var track_rear := float(variant.get("wire_track_rear_x", 164.0))
	var track_top := float(variant.get("wire_track_top_y", 22.0))
	var track_bottom := float(variant.get("wire_track_bottom_y", 58.0))
	var wire_color := Color(0.66, 0.98, 0.78, 1.0)
	var secondary_wire := Color(0.48, 0.76, 0.95, 1.0)
	var transparent := Color(0.0, 0.0, 0.0, 0.0)
	_set_body_color("BodyBlock", transparent)
	_set_body_color("BodyHighlight", transparent)
	_set_body_color("SideArmorSkirt", transparent)
	_set_body_color("ArmorPlate", transparent)

	_set_polygon("BodyBlock", PackedVector2Array([
		Vector2(-half_width, hull_bottom - 23.0),
		Vector2(-half_width + hull_front_slope, hull_top),
		Vector2(half_width - hull_rear_slope, hull_top),
		Vector2(half_width + hull_rear_tip, hull_top + 19.0),
		Vector2(half_width - 4.0, hull_bottom),
		Vector2(-half_width + 12.0, hull_bottom)
	]))
	_set_polygon("BodyHighlight", PackedVector2Array([
		Vector2(-half_width + 110.0, -25.0),
		Vector2(half_width - 84.0, -25.0),
		Vector2(half_width - 28.0, -13.0),
		Vector2(half_width - 48.0, 13.0),
		Vector2(-half_width + 120.0, 13.0),
		Vector2(-half_width + 90.0, -4.0)
	]))
	_set_polygon("ArmorPlate", PackedVector2Array([
		Vector2(-half_width - 5.0, 5.0),
		Vector2(-half_width + 38.0, -25.0),
		Vector2(-half_width + 72.0, -19.0),
		Vector2(-half_width + 62.0, 24.0),
		Vector2(-half_width + 5.0, 29.0)
	]))
	_set_polygon("SideArmorSkirt", PackedVector2Array([
		Vector2(skirt_front, skirt_top),
		Vector2(skirt_rear, skirt_top),
		Vector2(skirt_rear + 18.0, skirt_bottom),
		Vector2(skirt_front - 14.0, skirt_bottom)
	]))

	var lower_track_guard := _ensure_body_polygon("LeopardTrackGuard", 3)
	lower_track_guard.color = transparent
	lower_track_guard.polygon = PackedVector2Array([
		Vector2(-half_width + 20.0, 24.0),
		Vector2(half_width - 20.0, 24.0),
		Vector2(half_width - 36.0, 43.0),
		Vector2(-half_width + 36.0, 43.0)
	])

	var engine_deck := _ensure_body_polygon("LeopardRearStorageBox", 7)
	engine_deck.color = transparent
	engine_deck.polygon = PackedVector2Array([
		Vector2(half_width - 92.0, -29.0),
		Vector2(half_width - 14.0, -27.0),
		Vector2(half_width + 6.0, -10.0),
		Vector2(half_width - 3.0, 6.0),
		Vector2(half_width - 94.0, 1.0)
	])

	var rear_teal := _ensure_body_polygon("LeopardRearTealArmor", 7)
	rear_teal.color = transparent
	rear_teal.polygon = PackedVector2Array([
		Vector2(half_width - 78.0, -2.0),
		Vector2(half_width - 10.0, -6.0),
		Vector2(half_width + 6.0, 8.0),
		Vector2(half_width - 10.0, 34.0),
		Vector2(half_width - 88.0, 33.0),
		Vector2(half_width - 108.0, 10.0)
	])

	var engine_blue := _ensure_body_polygon("LeopardEngineDeckBlue", 8)
	engine_blue.color = transparent
	engine_blue.polygon = PackedVector2Array([
		Vector2(-half_width + 76.0, -2.0),
		Vector2(-half_width + 128.0, -7.0),
		Vector2(-half_width + 146.0, 5.0),
		Vector2(-half_width + 132.0, 25.0),
		Vector2(-half_width + 74.0, 25.0)
	])

	var rear_rack := _ensure_body_polygon("LeopardRearRackPink", 9)
	rear_rack.color = transparent
	rear_rack.polygon = PackedVector2Array([
		Vector2(half_width + 4.0, -24.0),
		Vector2(half_width + 14.0, -22.0),
		Vector2(half_width + 10.0, 37.0),
		Vector2(half_width + 1.0, 37.0)
	])

	var skirt_line := _ensure_body_line("LeopardSkirtSegments", 3.0)
	skirt_line.default_color = secondary_wire
	var segment_points := PackedVector2Array()
	for i in range(9):
		var x := lerpf(skirt_front + 44.0, skirt_rear - 38.0, float(i) / 8.0)
		segment_points.append(Vector2(x, skirt_top))
		segment_points.append(Vector2(x, skirt_bottom))
	skirt_line.points = segment_points

	var truss_line := _ensure_body_line("LeopardSideTruss", 3.0)
	truss_line.default_color = secondary_wire
	var truss_points := PackedVector2Array()
	for i in range(7):
		var x0 := lerpf(skirt_front + 58.0, skirt_rear - 58.0, float(i) / 7.0)
		var x1 := lerpf(skirt_front + 58.0, skirt_rear - 58.0, float(i + 1) / 7.0)
		truss_points.append(Vector2(x0, skirt_top))
		truss_points.append(Vector2(x1, skirt_bottom))
		truss_points.append(Vector2(x1, skirt_top))
		truss_points.append(Vector2(x0, skirt_bottom))
	truss_line.points = truss_points

	var front_hook := _ensure_body_line("LeopardTowHook", 2.0)
	front_hook.default_color = secondary_wire
	front_hook.points = PackedVector2Array([
		Vector2(-half_width + 18.0, -17.0),
		Vector2(-half_width + 18.0, -35.0),
		Vector2(-half_width + 26.0, -35.0),
		Vector2(-half_width + 26.0, -17.0)
	])

	var rear_grille := _ensure_body_line("LeopardRearGrille", 1.4)
	rear_grille.default_color = secondary_wire
	rear_grille.points = PackedVector2Array([
		Vector2(half_width - 40.0, -24.0), Vector2(half_width - 10.0, -24.0),
		Vector2(half_width - 40.0, -19.0), Vector2(half_width - 10.0, -19.0),
		Vector2(half_width - 40.0, -14.0), Vector2(half_width - 10.0, -14.0)
	])

	var rear_tools := _ensure_body_line("LeopardRearTools", 2.0)
	rear_tools.default_color = secondary_wire
	rear_tools.points = PackedVector2Array([
		Vector2(half_width + 7.0, -28.0), Vector2(half_width + 16.0, 34.0),
		Vector2(half_width + 13.0, -20.0), Vector2(half_width + 23.0, 29.0)
	])

	_set_body_wire("LeopardWireHull", PackedVector2Array([
		Vector2(-half_width, hull_bottom - 23.0),
		Vector2(-half_width + hull_front_slope, hull_top),
		Vector2(half_width - hull_rear_slope, hull_top),
		Vector2(half_width + hull_rear_tip, hull_top + 19.0),
		Vector2(half_width - 4.0, hull_bottom),
		Vector2(-half_width + 12.0, hull_bottom)
	]), wire_color, 2.5)
	_set_body_wire("LeopardWireUpperDeck", PackedVector2Array([
		Vector2(deck_front, deck_top),
		Vector2(deck_rear, deck_top),
		Vector2(deck_rear + 50.0, deck_top + 13.0),
		Vector2(deck_rear + 34.0, deck_bottom),
		Vector2(deck_front + 12.0, deck_bottom)
	]), secondary_wire, 1.8)
	_set_body_wire("LeopardWireSideSkirt", PackedVector2Array([
		Vector2(skirt_front, skirt_top),
		Vector2(skirt_rear, skirt_top),
		Vector2(skirt_rear + 18.0, skirt_bottom),
		Vector2(skirt_front - 14.0, skirt_bottom)
	]), wire_color, 2.2)
	_set_body_wire("LeopardWireTrackEnvelope", PackedVector2Array([
		Vector2(track_front, track_top + 11.0),
		Vector2(track_front + 36.0, track_bottom),
		Vector2(track_rear - 36.0, track_bottom),
		Vector2(track_rear, track_top + 12.0),
		Vector2(track_rear - 34.0, track_top),
		Vector2(track_front + 38.0, track_top)
	]), Color(0.34, 0.34, 0.34, 1.0), 2.4)


func _apply_leopard_hull_visual(variant: Dictionary) -> void:
	var half_width := float(variant["body_half_width"])
	_set_body_color("BodyBlock", Color(0.02, 0.025, 0.022, 1.0))
	_set_body_color("BodyHighlight", Color(0.0, 0.47, 0.36, 1.0))
	_set_body_color("SideArmorSkirt", Color(0.47, 0.22, 0.66, 1.0))
	_set_body_color("ArmorPlate", Color(0.86, 0.66, 0.02, 1.0))

	_set_polygon("BodyBlock", PackedVector2Array([
		Vector2(-half_width - 6.0, -3.0),
		Vector2(-half_width + 38.0, -45.0),
		Vector2(half_width - 28.0, -48.0),
		Vector2(half_width + 18.0, -24.0),
		Vector2(half_width + 8.0, 18.0),
		Vector2(-half_width + 4.0, 18.0)
	]))
	_set_polygon("BodyHighlight", PackedVector2Array([
		Vector2(-half_width + 112.0, -42.0),
		Vector2(half_width - 108.0, -43.0),
		Vector2(half_width - 34.0, -27.0),
		Vector2(half_width - 58.0, 8.0),
		Vector2(-half_width + 126.0, 8.0),
		Vector2(-half_width + 92.0, -8.0)
	]))
	_set_polygon("ArmorPlate", PackedVector2Array([
		Vector2(-half_width - 10.0, -2.0),
		Vector2(-half_width + 38.0, -42.0),
		Vector2(-half_width + 82.0, -32.0),
		Vector2(-half_width + 72.0, 15.0),
		Vector2(-half_width + 8.0, 20.0)
	]))
	_set_polygon("SideArmorSkirt", PackedVector2Array([
		Vector2(-half_width + 28.0, -4.0),
		Vector2(half_width - 34.0, -3.0),
		Vector2(half_width - 12.0, 30.0),
		Vector2(-half_width + 10.0, 30.0)
	]))

	var engine_deck := _ensure_body_polygon("LeopardEngineDeckBlue", 8)
	engine_deck.color = Color(0.0, 0.47, 0.86, 1.0)
	engine_deck.polygon = PackedVector2Array([
		Vector2(-half_width + 92.0, -2.0),
		Vector2(-half_width + 148.0, -11.0),
		Vector2(-half_width + 170.0, 3.0),
		Vector2(-half_width + 152.0, 29.0),
		Vector2(-half_width + 86.0, 28.0)
	])

	var rear_rack := _ensure_body_polygon("LeopardRearRackPink", 9)
	rear_rack.color = Color(0.82, 0.12, 0.38, 1.0)
	rear_rack.polygon = PackedVector2Array([
		Vector2(half_width + 7.0, -36.0),
		Vector2(half_width + 20.0, -34.0),
		Vector2(half_width + 15.0, 36.0),
		Vector2(half_width + 2.0, 36.0)
	])

	var lower_track_guard := _ensure_body_polygon("LeopardTrackGuard", 3)
	lower_track_guard.color = Color(0.03, 0.035, 0.03, 1.0)
	lower_track_guard.polygon = PackedVector2Array([
		Vector2(-half_width + 4.0, 26.0),
		Vector2(half_width - 10.0, 26.0),
		Vector2(half_width - 18.0, 47.0),
		Vector2(-half_width + 18.0, 47.0)
	])

	var rear_teal := _ensure_body_polygon("LeopardRearTealArmor", 7)
	rear_teal.color = Color(0.0, 0.58, 0.45, 1.0)
	rear_teal.polygon = PackedVector2Array([
		Vector2(half_width - 92.0, -5.0),
		Vector2(half_width - 12.0, -10.0),
		Vector2(half_width + 11.0, 8.0),
		Vector2(half_width - 5.0, 46.0),
		Vector2(half_width - 104.0, 44.0),
		Vector2(half_width - 126.0, 11.0)
	])

	var skirt_line := _ensure_body_line("LeopardSkirtSegments", 4)
	skirt_line.default_color = Color(0.08, 0.1, 0.075, 0.95)
	var segment_points := PackedVector2Array()
	for i in range(10):
		var x := lerpf(-half_width + 64.0, half_width - 64.0, float(i) / 9.0)
		segment_points.append(Vector2(x, -3.0))
		segment_points.append(Vector2(x - 3.0, 30.0))
	skirt_line.points = segment_points

	var truss_line := _ensure_body_line("LeopardSideTruss", 4)
	truss_line.default_color = Color(0.035, 0.035, 0.035, 1.0)
	var truss_points := PackedVector2Array()
	for i in range(7):
		var x0 := lerpf(-half_width + 132.0, half_width - 132.0, float(i) / 7.0)
		var x1 := lerpf(-half_width + 132.0, half_width - 132.0, float(i + 1) / 7.0)
		truss_points.append(Vector2(x0, -3.0))
		truss_points.append(Vector2(x1, 30.0))
		truss_points.append(Vector2(x1, -3.0))
		truss_points.append(Vector2(x0, 30.0))
	truss_line.points = truss_points

	var driver_hatch := _ensure_body_polygon("LeopardDriverHatch", 6)
	driver_hatch.color = Color(0.09, 0.12, 0.09, 1.0)
	driver_hatch.polygon = PackedVector2Array([
		Vector2(-half_width + 100.0, -50.0),
		Vector2(-half_width + 138.0, -47.0),
		Vector2(-half_width + 148.0, -35.0),
		Vector2(-half_width + 116.0, -29.0),
		Vector2(-half_width + 91.0, -37.0)
	])

	var rear_box := _ensure_body_polygon("LeopardRearStorageBox", 7)
	rear_box.color = Color(0.9, 0.48, 0.0, 1.0)
	rear_box.polygon = PackedVector2Array([
		Vector2(half_width - 116.0, -50.0),
		Vector2(half_width - 10.0, -45.0),
		Vector2(half_width + 14.0, -23.0),
		Vector2(half_width + 5.0, -3.0),
		Vector2(half_width - 108.0, -12.0)
	])

	var exhaust_grille := _ensure_body_line("LeopardRearGrille", 1.5)
	exhaust_grille.default_color = Color(0.06, 0.075, 0.055, 1.0)
	exhaust_grille.points = PackedVector2Array([
		Vector2(half_width - 42.0, -42.0), Vector2(half_width - 6.0, -40.0),
		Vector2(half_width - 42.0, -36.0), Vector2(half_width - 6.0, -34.0),
		Vector2(half_width - 42.0, -30.0), Vector2(half_width - 6.0, -28.0),
		Vector2(half_width - 42.0, -24.0), Vector2(half_width - 6.0, -22.0)
	])

	var tow_hook := _ensure_body_line("LeopardTowHook", 2.2)
	tow_hook.default_color = Color(0.86, 0.72, 0.0, 1.0)
	tow_hook.points = PackedVector2Array([
		Vector2(-half_width + 8.0, -21.0),
		Vector2(-half_width + 8.0, -38.0),
		Vector2(-half_width + 14.0, -38.0),
		Vector2(-half_width + 14.0, -21.0)
	])

	var rear_tool_line := _ensure_body_line("LeopardRearTools", 2.0)
	rear_tool_line.default_color = Color(0.12, 0.07, 0.03, 1.0)
	rear_tool_line.points = PackedVector2Array([
		Vector2(half_width + 8.0, -48.0), Vector2(half_width + 18.0, 50.0),
		Vector2(half_width + 15.0, -40.0), Vector2(half_width + 25.0, 42.0)
	])


func _clear_leopard_hull_details() -> void:
	for node_name in [
		"LeopardSkirtSegments", "LeopardSideTruss", "LeopardDriverHatch", "LeopardRearStorageBox",
		"LeopardRearGrille", "LeopardTowHook", "LeopardRearTools", "LeopardEngineDeckBlue",
		"LeopardRearRackPink", "LeopardTrackGuard", "LeopardRearTealArmor", "LeopardWireHull",
		"LeopardWireUpperDeck", "LeopardWireSideSkirt", "LeopardWireTrackEnvelope",
		"BlueprintGroundContact", "BlueprintEngineModule", "BlueprintEngineCore",
		"BlueprintEngineCylinder_01", "BlueprintEngineCylinder_02", "BlueprintEngineCylinder_03",
		"BlueprintExhaustPipe", "BlueprintExhaustPort", "BlueprintCenterOfMass"
	]:
		var node := body_visual.get_node_or_null(node_name) as CanvasItem
		if node != null:
			node.visible = false


func _apply_turret(variant: Dictionary) -> void:
	if turret == null:
		return
	var turret_visual := turret.get_node_or_null("TurretVisual") as Node2D
	if turret_visual == null:
		return

	var turret_half_width := float(variant["turret_half_width"])
	var barrel_length := float(variant["barrel_length"])
	var machine_length := float(variant["machine_length"])
	var secondary_size := float(variant["secondary_size"])

	turret.main_projectile_mass = float(variant["main_mass"])
	turret.main_projectile_speed = float(variant["main_speed"])
	turret.main_cannon_cooldown = float(variant["main_cooldown"])
	turret.main_mass_scale = float(variant["main_mass_scale"])
	turret.main_speed_scale = float(variant["main_speed_scale"])
	turret.machine_projectile_mass = float(variant["machine_mass"])
	turret.machine_projectile_speed = float(variant["machine_speed"])
	turret.machine_gun_cooldown = float(variant["machine_cooldown"])
	turret.machine_mass_scale = float(variant["machine_mass_scale"])
	turret.machine_speed_scale = float(variant["machine_speed_scale"])
	turret.missile_projectile_mass = float(variant["missile_mass"])
	turret.missile_projectile_speed = float(variant["missile_speed"])
	turret.secondary_cooldown = float(variant["secondary_cooldown"])
	turret.secondary_salvo_count = int(variant["secondary_salvo_count"])
	turret.secondary_mass_scale = float(variant["secondary_mass_scale"])
	turret.secondary_speed_scale = float(variant["secondary_speed_scale"])
	turret.recoil_momentum_scale = float(variant["recoil_scale"]) * 2.0
	turret.recoil_game_unit_scale = float(variant.get("recoil_game_unit_scale", 6.0))
	turret.barrel_recoil_absorption = float(variant.get("barrel_recoil_absorption", 0.72))
	turret.turret_mount_absorption = float(variant.get("turret_mount_absorption", 0.16))
	turret.chassis_recoil_transfer_ratio = float(variant.get("chassis_recoil_transfer_ratio", 0.12))
	turret.chassis_recoil_vertical_transfer_ratio = float(variant.get("chassis_recoil_vertical_transfer_ratio", 0.0))
	turret.chassis_recoil_horizontal_multiplier = float(variant.get("chassis_recoil_horizontal_multiplier", 8.0))
	turret.main_chassis_recoil_multiplier = float(variant.get("main_chassis_recoil_multiplier", 4.0))
	turret.recoil_transfer_time = float(variant.get("recoil_transfer_time", 0.08))
	turret.turret_recoil_shake_scale = float(variant.get("turret_recoil_shake_scale", 0.018))
	turret.vertical_stabilizer_enabled = bool(variant.get("vertical_stabilizer_enabled", false))
	turret.vertical_stabilizer_strength = float(variant.get("vertical_stabilizer_strength", 0.0))
	turret.vertical_stabilizer_response = float(variant.get("vertical_stabilizer_response", 18.0))
	turret.set_main_stabilizer_enabled(turret.vertical_stabilizer_enabled)
	turret.secondary_launcher_enabled = bool(variant.get("secondary_launcher_enabled", true))

	if bool(variant.get("blueprint_wire_visual", false)):
		_clear_leopard_turret_details(turret_visual)
		_apply_blueprint_wire_turret_visual(turret_visual, turret_half_width, barrel_length, machine_length, secondary_size, variant)
		return
	if bool(variant.get("leopard_clean_visual", false)):
		_clear_leopard_turret_details(turret_visual)
		_apply_leopard_clean_turret_visual(turret_visual, turret_half_width, barrel_length, machine_length, secondary_size, variant)
		return
	if bool(variant.get("leopard_visual", false)):
		_apply_leopard_turret_visual(turret_visual, turret_half_width, barrel_length, machine_length, secondary_size, variant)
		return
	_clear_leopard_turret_details(turret_visual)
	_set_turret_color("TurretBody", Color(0.48, 0.68, 0.38, 1.0))
	_set_turret_color("TurretHighlight", Color(0.64, 0.82, 0.48, 1.0))
	_set_turret_color("MainCannonPivot/MainBarrel/MainTube", Color(0.84, 0.9, 0.9, 1.0))
	_set_turret_color("MainCannonPivot/MainBarrel/MainShadow", Color(0.44, 0.5, 0.48, 1.0))
	_set_turret_color("MainCannonPivot/MainBarrel/MainBore", Color(0.02, 0.025, 0.02, 1.0))

	_set_turret_polygon("TurretBody", PackedVector2Array([
		Vector2(-turret_half_width, 9.0),
		Vector2(-turret_half_width + 5.0, -13.0),
		Vector2(turret_half_width - 10.0, -14.0),
		Vector2(turret_half_width + 7.0, -3.0),
		Vector2(turret_half_width + 2.0, 10.0),
		Vector2(-turret_half_width + 4.0, 11.0)
	]))
	_set_turret_polygon("TurretHighlight", PackedVector2Array([
		Vector2(-turret_half_width + 8.0, -9.0),
		Vector2(turret_half_width - 16.0, -10.0),
		Vector2(turret_half_width - 4.0, -4.0),
		Vector2(-turret_half_width + 4.0, 0.0)
	]))

	var main_pivot := turret_visual.get_node_or_null("MainCannonPivot") as Node2D
	if main_pivot != null:
		main_pivot.position = Vector2(turret_half_width + 6.0, -5.0)
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainTube", PackedVector2Array([
		Vector2(-3.0, -3.8),
		Vector2(barrel_length - 2.5, -3.8),
		Vector2(barrel_length, 0.0),
		Vector2(barrel_length - 2.5, 3.8),
		Vector2(-3.0, 3.8)
	]))
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainShadow", PackedVector2Array([
		Vector2(-3.0, 1.5),
		Vector2(barrel_length - 3.0, 1.5),
		Vector2(barrel_length - 1.0, 3.8),
		Vector2(-3.0, 3.8)
	]))
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainBore", PackedVector2Array([
		Vector2(barrel_length - 2.0, -4.8),
		Vector2(barrel_length + 2.8, -3.6),
		Vector2(barrel_length + 3.6, 0.0),
		Vector2(barrel_length + 2.8, 3.6),
		Vector2(barrel_length - 2.0, 4.8)
	]))
	_set_node_position(turret_visual, "MainCannonPivot/MainBarrel/MainMuzzle", Vector2(barrel_length + 3.6, 0.0))

	var machine_pivot := turret_visual.get_node_or_null("MachineGunPivot") as Node2D
	if machine_pivot != null:
		machine_pivot.position = Vector2(turret_half_width * 0.08, -17.0)
	_set_turret_polygon("MachineGunPivot/MachineGun/MachineTube", PackedVector2Array([
		Vector2(-2.0, -2.0),
		Vector2(machine_length, -2.0),
		Vector2(machine_length, 2.0),
		Vector2(-2.0, 2.0)
	]))
	_set_node_position(turret_visual, "MachineGunPivot/MachineGun/MachineMuzzle", Vector2(machine_length + 1.0, 0.0))

	var secondary := turret_visual.get_node_or_null("SecondaryLauncher") as Node2D
	if secondary != null:
		secondary.position = Vector2(-turret_half_width + 2.0, -18.0)
		secondary.visible = bool(variant.get("secondary_visual_enabled", true))
	_set_turret_polygon("SecondaryLauncher/LauncherTube", PackedVector2Array([
		Vector2(-secondary_size, -secondary_size),
		Vector2(secondary_size, -secondary_size),
		Vector2(secondary_size, secondary_size),
		Vector2(-secondary_size, secondary_size)
	]))
	_set_turret_color("SecondaryLauncher/LauncherTube", variant.get("secondary_color", Color(0.42, 0.04, 0.05, 1.0)) as Color)
	_set_turret_polygon("SecondaryLauncher/LauncherHighlight", PackedVector2Array([
		Vector2(-secondary_size + 3.0, -secondary_size + 3.0),
		Vector2(secondary_size - 3.0, -secondary_size + 3.0),
		Vector2(secondary_size - 3.0, -1.0),
		Vector2(-secondary_size + 3.0, -1.0)
	]))
	_set_turret_color("SecondaryLauncher/LauncherHighlight", variant.get("secondary_highlight_color", Color(0.68, 0.12, 0.1, 1.0)) as Color)
	_set_node_position(turret_visual, "SecondaryLauncher/SecondaryMuzzle", Vector2(secondary_size + 2.0, 0.0))
	_update_coaxial_machine_gun(turret_visual, turret_half_width, barrel_length, bool(variant.get("coax_machine_visible", false)))


func _apply_blueprint_wire_turret_visual(turret_visual: Node2D, turret_half_width: float, barrel_length: float, machine_length: float, secondary_size: float, variant: Dictionary) -> void:
	var s: float = float(variant.get("tank_scale", 1.0))
	var turret_color := Color(0.0, 0.847, 1.0, 1.0)
	var pivot_color := Color(0.0, 0.118, 1.0, 1.0)
	var gun_axis_color := Color(1.0, 0.6, 0.0, 1.0)
	var muzzle_color := Color(1.0, 0.0, 0.0, 1.0)
	var transparent := Color(0.0, 0.0, 0.0, 0.0)
	var turret_half_height := float(variant.get("blueprint_turret_half_height", 18.0))
	var gun_root := Vector2(turret_half_width - float(variant.get("blueprint_gun_root_inset", 6.0)), 0.0)

	_set_turret_color("TurretBody", transparent)
	_set_turret_color("TurretHighlight", transparent)
	_set_turret_color("MainCannonPivot/MainBarrel/MainTube", transparent)
	_set_turret_color("MainCannonPivot/MainBarrel/MainShadow", transparent)
	_set_turret_color("MainCannonPivot/MainBarrel/MainBore", transparent)

	_set_turret_polygon("TurretBody", PackedVector2Array([
		Vector2(-turret_half_width, -turret_half_height),
		Vector2(turret_half_width, -turret_half_height),
		Vector2(turret_half_width, turret_half_height),
		Vector2(-turret_half_width, turret_half_height)
	]))
	_set_turret_wire("BlueprintTurretCollision", PackedVector2Array([
		Vector2(-turret_half_width, -turret_half_height),
		Vector2(turret_half_width, -turret_half_height),
		Vector2(turret_half_width, turret_half_height),
		Vector2(-turret_half_width, turret_half_height)
	]), turret_color, 2.4 * s)

	var main_pivot := turret_visual.get_node_or_null("MainCannonPivot") as Node2D
	if main_pivot != null:
		main_pivot.position = gun_root
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainTube", PackedVector2Array([
		Vector2(-4.0 * s, -3.0 * s),
		Vector2(barrel_length, -3.0 * s),
		Vector2(barrel_length, 3.0 * s),
		Vector2(-4.0 * s, 3.0 * s)
	]))
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainShadow", PackedVector2Array([
		Vector2(-4.0 * s, 1.0 * s),
		Vector2(barrel_length, 1.0 * s),
		Vector2(barrel_length, 3.0 * s),
		Vector2(-4.0 * s, 3.0 * s)
	]))
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainBore", PackedVector2Array([
		Vector2(barrel_length - 2.0 * s, -4.0 * s),
		Vector2(barrel_length + 4.0 * s, 0.0),
		Vector2(barrel_length - 2.0 * s, 4.0 * s)
	]))
	_set_node_position(turret_visual, "MainCannonPivot/MainBarrel/MainMuzzle", Vector2(barrel_length + 4.0 * s, 0.0))
	_set_main_barrel_wire(main_pivot, "BlueprintMainGunAxis", PackedVector2Array([
		Vector2(-4.0 * s, -3.0 * s),
		Vector2(barrel_length + 4.0 * s, -3.0 * s),
		Vector2(barrel_length + 4.0 * s, 3.0 * s),
		Vector2(-4.0 * s, 3.0 * s)
	]), turret_color, 2.0 * s)
	_set_main_barrel_wire(main_pivot, "BlueprintRecoilRails", PackedVector2Array([
		Vector2(-10.0 * s, -7.0 * s),
		Vector2(18.0 * s, -7.0 * s),
		Vector2(-10.0 * s, 7.0 * s),
		Vector2(18.0 * s, 7.0 * s)
	]), gun_axis_color, 1.6 * s)

	var machine_pivot := turret_visual.get_node_or_null("MachineGunPivot") as Node2D
	if machine_pivot != null:
		machine_pivot.position = Vector2(2.0 * s, -30.0 * s)
	_set_turret_color("MachineGunPivot/MachineGun/MachineTube", transparent)
	_set_turret_color("MachineGunPivot/MachineGun/MachineMount", transparent)

	var secondary := turret_visual.get_node_or_null("SecondaryLauncher") as Node2D
	if secondary != null:
		secondary.visible = false
	_update_coaxial_machine_gun(turret_visual, turret_half_width, barrel_length, false)

	_set_turret_marker("BlueprintTurretPivot", Vector2.ZERO, 4.0 * s, pivot_color, pivot_color)
	_set_turret_marker("BlueprintGunRoot", gun_root, 4.0 * s, gun_axis_color, gun_axis_color)
	_set_main_barrel_marker(main_pivot, "BlueprintMuzzle", Vector2(barrel_length + 4.0 * s, 0.0), 4.0 * s, muzzle_color, muzzle_color)


func _apply_leopard_clean_turret_visual(turret_visual: Node2D, turret_half_width: float, barrel_length: float, machine_length: float, secondary_size: float, variant: Dictionary) -> void:
	var turret_front_length := float(variant.get("wire_turret_front_length", 34.0))
	var turret_rear_length := float(variant.get("wire_turret_rear_length", 42.0))
	var turret_top_y := float(variant.get("wire_turret_top_y", -22.0))
	var turret_bottom_y := float(variant.get("wire_turret_bottom_y", 11.0))
	var turret_nose_y := float(variant.get("wire_turret_nose_y", -7.0))
	var gun_mount_x := float(variant.get("wire_gun_mount_x", turret_half_width + 20.0))
	var gun_mount_y := float(variant.get("wire_gun_mount_y", -7.0))
	var mantlet_width := float(variant.get("wire_mantlet_width", 24.0))
	var mantlet_height := float(variant.get("wire_mantlet_height", 20.0))
	var barrel_height := float(variant.get("wire_barrel_height", 6.4))
	var machine_mount_x := float(variant.get("wire_machine_mount_x", 2.0))
	var machine_mount_y := float(variant.get("wire_machine_mount_y", -29.0))
	var antenna_x := float(variant.get("wire_antenna_x", -turret_half_width - 53.0))
	var antenna_top_y := float(variant.get("wire_antenna_top_y", -72.0))
	var wire_color := Color(0.78, 0.96, 1.0, 1.0)
	var secondary_wire := Color(0.56, 0.76, 1.0, 1.0)
	var transparent := Color(0.0, 0.0, 0.0, 0.0)
	_set_turret_color("TurretBody", transparent)
	_set_turret_color("TurretHighlight", transparent)
	_set_turret_color("MainCannonPivot/MainBarrel/MainTube", transparent)
	_set_turret_color("MainCannonPivot/MainBarrel/MainShadow", transparent)
	_set_turret_color("MainCannonPivot/MainBarrel/MainBore", transparent)

	_set_turret_polygon("TurretBody", PackedVector2Array([
		Vector2(-turret_half_width - turret_rear_length, turret_bottom_y - 3.0),
		Vector2(-turret_half_width - turret_rear_length * 0.35, turret_top_y + 7.0),
		Vector2(-turret_half_width + 26.0, turret_top_y),
		Vector2(turret_half_width + turret_front_length, turret_top_y + 1.0),
		Vector2(turret_half_width + turret_front_length + 10.0, turret_nose_y),
		Vector2(turret_half_width + turret_front_length - 6.0, turret_bottom_y - 2.0),
		Vector2(-turret_half_width - 8.0, turret_bottom_y)
	]))
	_set_turret_polygon("TurretHighlight", PackedVector2Array([
		Vector2(-turret_half_width + 24.0, -17.0),
		Vector2(turret_half_width + 42.0, -16.0),
		Vector2(turret_half_width + 50.0, -8.0),
		Vector2(turret_half_width + 22.0, -1.0),
		Vector2(-turret_half_width + 4.0, -1.0)
	]))

	var turret_front := _ensure_turret_polygon("LeopardTurretFrontRed", 7)
	turret_front.color = transparent
	turret_front.polygon = PackedVector2Array([
		Vector2(turret_half_width - 24.0, -20.0),
		Vector2(turret_half_width + 18.0, -13.0),
		Vector2(turret_half_width + 22.0, 3.0),
		Vector2(turret_half_width - 2.0, 12.0),
		Vector2(turret_half_width - 36.0, 0.0)
	])

	var bustle := _ensure_turret_polygon("LeopardTurretBustle", 6)
	bustle.color = transparent
	bustle.polygon = PackedVector2Array([
		Vector2(-turret_half_width - 68.0, -19.0),
		Vector2(-turret_half_width - 22.0, -20.0),
		Vector2(-turret_half_width - 18.0, 8.0),
		Vector2(-turret_half_width - 60.0, 7.0),
		Vector2(-turret_half_width - 76.0, -6.0)
	])

	var commander_sight := _ensure_turret_polygon("LeopardCommanderSight", 8)
	commander_sight.color = transparent
	commander_sight.polygon = PackedVector2Array([
		Vector2(2.0, -35.0),
		Vector2(22.0, -35.0),
		Vector2(24.0, -23.0),
		Vector2(0.0, -23.0)
	])

	var roof_machine_mount := _ensure_turret_polygon("LeopardRoofMachineMount", 10)
	roof_machine_mount.color = transparent
	roof_machine_mount.polygon = PackedVector2Array([
		Vector2(-13.0, -29.0),
		Vector2(32.0, -30.0),
		Vector2(34.0, -26.0),
		Vector2(-15.0, -25.0)
	])

	var antenna := _ensure_turret_line("LeopardAntenna", 2.0)
	antenna.default_color = secondary_wire
	antenna.points = PackedVector2Array([
		Vector2(antenna_x, turret_top_y + 1.0),
		Vector2(antenna_x + 8.0, antenna_top_y)
	])

	var cross_panel := _ensure_turret_polygon("LeopardMarkPanel", 9)
	cross_panel.color = transparent
	cross_panel.polygon = PackedVector2Array([
		Vector2(-turret_half_width - 26.0, -4.0),
		Vector2(-turret_half_width - 12.0, -4.0),
		Vector2(-turret_half_width - 12.0, 8.0),
		Vector2(-turret_half_width - 26.0, 8.0)
	])
	var cross_line := _ensure_turret_line("LeopardCross", 2.0)
	cross_line.default_color = secondary_wire
	cross_line.points = PackedVector2Array([
		Vector2(-turret_half_width - 19.0, -3.0), Vector2(-turret_half_width - 19.0, 7.0),
		Vector2(-turret_half_width - 25.0, 2.0), Vector2(-turret_half_width - 13.0, 2.0)
	])

	var main_pivot := turret_visual.get_node_or_null("MainCannonPivot") as Node2D
	if main_pivot != null:
		main_pivot.position = Vector2(gun_mount_x, gun_mount_y)
	var mantlet := _ensure_turret_polygon("LeopardGunMantlet", 7)
	mantlet.color = transparent
	mantlet.polygon = PackedVector2Array([
		Vector2(gun_mount_x - 15.0, gun_mount_y - mantlet_height * 0.5),
		Vector2(gun_mount_x + mantlet_width * 0.55, gun_mount_y - mantlet_height * 0.35),
		Vector2(gun_mount_x + mantlet_width, gun_mount_y + 4.0),
		Vector2(gun_mount_x - 2.0, gun_mount_y + mantlet_height * 0.5),
		Vector2(gun_mount_x - 18.0, gun_mount_y + 2.0)
	])

	_set_turret_polygon("MainCannonPivot/MainBarrel/MainTube", PackedVector2Array([
		Vector2(-4.0, -barrel_height * 0.5),
		Vector2(barrel_length - 18.0, -barrel_height * 0.5),
		Vector2(barrel_length - 6.0, -barrel_height * 0.34),
		Vector2(barrel_length - 6.0, barrel_height * 0.34),
		Vector2(barrel_length - 18.0, barrel_height * 0.5),
		Vector2(-4.0, barrel_height * 0.5)
	]))
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainShadow", PackedVector2Array([
		Vector2(-4.0, 1.1),
		Vector2(barrel_length - 8.0, 1.1),
		Vector2(barrel_length - 6.0, 3.2),
		Vector2(-4.0, 3.2)
	]))
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainBore", PackedVector2Array([
		Vector2(barrel_length - 6.0, -3.7),
		Vector2(barrel_length + 4.0, -2.8),
		Vector2(barrel_length + 5.0, 0.0),
		Vector2(barrel_length + 4.0, 2.8),
		Vector2(barrel_length - 6.0, 3.7)
	]))
	_set_node_position(turret_visual, "MainCannonPivot/MainBarrel/MainMuzzle", Vector2(barrel_length + 5.0, 0.0))

	var fume_extractor := _ensure_main_barrel_polygon(main_pivot, "LeopardFumeExtractor", 5)
	fume_extractor.color = transparent
	fume_extractor.polygon = PackedVector2Array([
		Vector2(barrel_length * 0.43, -5.0),
		Vector2(barrel_length * 0.58, -5.0),
		Vector2(barrel_length * 0.60, 5.0),
		Vector2(barrel_length * 0.41, 5.0)
	])
	var muzzle_band := _ensure_main_barrel_polygon(main_pivot, "LeopardMuzzleBand", 6)
	muzzle_band.color = transparent
	muzzle_band.polygon = PackedVector2Array([
		Vector2(barrel_length - 2.0, -4.0),
		Vector2(barrel_length + 5.0, -3.0),
		Vector2(barrel_length + 5.0, 3.0),
		Vector2(barrel_length - 2.0, 4.0)
	])

	var machine_pivot := turret_visual.get_node_or_null("MachineGunPivot") as Node2D
	if machine_pivot != null:
		machine_pivot.position = Vector2(machine_mount_x, machine_mount_y)
	_set_turret_polygon("MachineGunPivot/MachineGun/MachineTube", PackedVector2Array([
		Vector2(-machine_length * 0.65, -1.8),
		Vector2(machine_length * 0.22, -1.8),
		Vector2(machine_length * 0.22, 1.8),
		Vector2(-machine_length * 0.65, 1.8)
	]))
	_set_node_position(turret_visual, "MachineGunPivot/MachineGun/MachineMuzzle", Vector2(-machine_length * 0.65, 0.0))
	_set_turret_color("MachineGunPivot/MachineGun/MachineTube", transparent)

	var secondary := turret_visual.get_node_or_null("SecondaryLauncher") as Node2D
	if secondary != null:
		secondary.position = Vector2(10.0, -22.0)
		secondary.visible = bool(variant.get("secondary_visual_enabled", true))
	_set_turret_polygon("SecondaryLauncher/LauncherTube", PackedVector2Array([
		Vector2(-secondary_size, -secondary_size * 0.8),
		Vector2(secondary_size * 1.5, -secondary_size * 0.8),
		Vector2(secondary_size * 1.5, secondary_size * 0.8),
		Vector2(-secondary_size, secondary_size * 0.8)
	]))
	_set_turret_color("SecondaryLauncher/LauncherTube", variant.get("secondary_color", Color(0.09, 0.095, 0.09, 1.0)) as Color)
	_set_turret_polygon("SecondaryLauncher/LauncherHighlight", PackedVector2Array([
		Vector2(-secondary_size + 2.0, -secondary_size * 0.45),
		Vector2(secondary_size * 1.15, -secondary_size * 0.45),
		Vector2(secondary_size * 1.15, 0.0),
		Vector2(-secondary_size + 2.0, 0.0)
	]))
	_set_turret_color("SecondaryLauncher/LauncherTube", transparent)
	_set_turret_color("SecondaryLauncher/LauncherHighlight", transparent)
	_set_node_position(turret_visual, "SecondaryLauncher/SecondaryMuzzle", Vector2(secondary_size * 1.7, 0.0))
	_update_coaxial_machine_gun(turret_visual, turret_half_width, barrel_length, true)
	_set_turret_color("CoaxMachineGun", transparent)
	_set_turret_color("MachineGunPivot/MachineGun/MachineMount", transparent)
	_set_turret_wire("LeopardWireTurret", PackedVector2Array([
		Vector2(-turret_half_width - turret_rear_length, turret_bottom_y - 3.0),
		Vector2(-turret_half_width - turret_rear_length * 0.35, turret_top_y + 7.0),
		Vector2(-turret_half_width + 26.0, turret_top_y),
		Vector2(turret_half_width + turret_front_length, turret_top_y + 1.0),
		Vector2(turret_half_width + turret_front_length + 10.0, turret_nose_y),
		Vector2(turret_half_width + turret_front_length - 6.0, turret_bottom_y - 2.0),
		Vector2(-turret_half_width - 8.0, turret_bottom_y)
	]), wire_color, 2.2)
	_set_turret_wire("LeopardWireMantlet", PackedVector2Array([
		Vector2(gun_mount_x - 15.0, gun_mount_y - mantlet_height * 0.5),
		Vector2(gun_mount_x + mantlet_width * 0.55, gun_mount_y - mantlet_height * 0.35),
		Vector2(gun_mount_x + mantlet_width, gun_mount_y + 4.0),
		Vector2(gun_mount_x - 2.0, gun_mount_y + mantlet_height * 0.5),
		Vector2(gun_mount_x - 18.0, gun_mount_y + 2.0)
	]), secondary_wire, 1.8)
	_set_turret_wire("LeopardWireBustle", PackedVector2Array([
		Vector2(-turret_half_width - turret_rear_length, turret_top_y + 3.0),
		Vector2(-turret_half_width - 12.0, turret_top_y + 2.0),
		Vector2(-turret_half_width - 10.0, turret_bottom_y - 3.0),
		Vector2(-turret_half_width - turret_rear_length * 0.85, turret_bottom_y - 4.0),
		Vector2(-turret_half_width - turret_rear_length - 8.0, turret_nose_y)
	]), secondary_wire, 1.8)
	_set_main_barrel_wire(main_pivot, "LeopardWireMainGun", PackedVector2Array([
		Vector2(-4.0, -barrel_height * 0.5),
		Vector2(barrel_length + 5.0, -barrel_height * 0.5),
		Vector2(barrel_length + 5.0, barrel_height * 0.5),
		Vector2(-4.0, barrel_height * 0.5)
	]), wire_color, 2.0)
	_set_main_barrel_wire(main_pivot, "LeopardWireFumeExtractor", PackedVector2Array([
		Vector2(barrel_length * 0.43, -5.0),
		Vector2(barrel_length * 0.58, -5.0),
		Vector2(barrel_length * 0.60, 5.0),
		Vector2(barrel_length * 0.41, 5.0)
	]), secondary_wire, 1.5)


func _apply_leopard_turret_visual(turret_visual: Node2D, turret_half_width: float, barrel_length: float, machine_length: float, secondary_size: float, variant: Dictionary) -> void:
	_set_turret_color("TurretBody", Color(0.0, 0.65, 0.52, 1.0))
	_set_turret_color("TurretHighlight", Color(0.0, 0.47, 0.38, 1.0))
	_set_turret_color("MainCannonPivot/MainBarrel/MainTube", Color(0.17, 0.72, 0.16, 1.0))
	_set_turret_color("MainCannonPivot/MainBarrel/MainShadow", Color(0.02, 0.25, 0.04, 1.0))
	_set_turret_color("MainCannonPivot/MainBarrel/MainBore", Color(0.025, 0.08, 0.025, 1.0))
	_set_turret_polygon("TurretBody", PackedVector2Array([
		Vector2(-turret_half_width - 36.0, 10.0),
		Vector2(-turret_half_width - 24.0, -16.0),
		Vector2(-turret_half_width + 4.0, -24.0),
		Vector2(turret_half_width + 38.0, -24.0),
		Vector2(turret_half_width + 48.0, -8.0),
		Vector2(turret_half_width + 37.0, 10.0),
		Vector2(-turret_half_width - 20.0, 13.0)
	]))
	_set_turret_polygon("TurretHighlight", PackedVector2Array([
		Vector2(-turret_half_width + 6.0, -17.0),
		Vector2(turret_half_width + 31.0, -17.0),
		Vector2(turret_half_width + 39.0, -8.0),
		Vector2(turret_half_width + 16.0, -1.0),
		Vector2(-turret_half_width - 12.0, -1.0)
	]))

	var bustle := _ensure_turret_polygon("LeopardTurretBustle", 6)
	bustle.color = Color(0.86, 0.45, 0.0, 1.0)
	bustle.polygon = PackedVector2Array([
		Vector2(-turret_half_width - 78.0, -21.0),
		Vector2(-turret_half_width - 32.0, -24.0),
		Vector2(-turret_half_width - 35.0, 8.0),
		Vector2(-turret_half_width - 70.0, 8.0),
		Vector2(-turret_half_width - 86.0, -6.0)
	])

	var commander_sight := _ensure_turret_polygon("LeopardCommanderSight", 8)
	commander_sight.color = Color(0.43, 0.16, 0.74, 1.0)
	commander_sight.polygon = PackedVector2Array([
		Vector2(9.0, -38.0),
		Vector2(29.0, -38.0),
		Vector2(32.0, -24.0),
		Vector2(7.0, -24.0)
	])

	var roof_machine_mount := _ensure_turret_polygon("LeopardRoofMachineMount", 10)
	roof_machine_mount.color = Color(0.02, 0.025, 0.02, 1.0)
	roof_machine_mount.polygon = PackedVector2Array([
		Vector2(-9.0, -31.0),
		Vector2(24.0, -32.0),
		Vector2(28.0, -28.0),
		Vector2(-12.0, -27.0)
	])

	var antenna := _ensure_turret_line("LeopardAntenna", 2.0)
	antenna.default_color = Color(0.02, 0.03, 0.02, 1.0)
	antenna.points = PackedVector2Array([
		Vector2(-turret_half_width - 58.0, -24.0),
		Vector2(-turret_half_width - 64.0, -82.0)
	])

	var turret_front := _ensure_turret_polygon("LeopardTurretFrontRed", 7)
	turret_front.color = Color(0.86, 0.18, 0.18, 1.0)
	turret_front.polygon = PackedVector2Array([
		Vector2(turret_half_width + 37.0, -16.0),
		Vector2(turret_half_width + 12.0, -23.0),
		Vector2(turret_half_width - 12.0, -8.0),
		Vector2(turret_half_width + 0.0, 10.0),
		Vector2(turret_half_width + 29.0, 10.0)
	])

	var cross_panel := _ensure_turret_polygon("LeopardMarkPanel", 9)
	cross_panel.color = Color(0.9, 0.9, 0.82, 1.0)
	cross_panel.polygon = PackedVector2Array([
		Vector2(-turret_half_width - 31.0, -5.0),
		Vector2(-turret_half_width - 16.0, -5.0),
		Vector2(-turret_half_width - 16.0, 8.0),
		Vector2(-turret_half_width - 31.0, 8.0)
	])
	var cross_line := _ensure_turret_line("LeopardCross", 2.0)
	cross_line.default_color = Color(0.02, 0.025, 0.02, 1.0)
	cross_line.points = PackedVector2Array([
		Vector2(-turret_half_width - 23.0, -4.0), Vector2(-turret_half_width - 23.0, 7.0),
		Vector2(-turret_half_width - 30.0, 2.0), Vector2(-turret_half_width - 17.0, 2.0)
	])

	var main_pivot := turret_visual.get_node_or_null("MainCannonPivot") as Node2D
	if main_pivot != null:
		main_pivot.position = Vector2(turret_half_width + 38.0, -7.0)
	var mantlet := _ensure_turret_polygon("LeopardGunMantlet", 7)
	mantlet.color = Color(0.56, 0.62, 0.5, 1.0)
	mantlet.polygon = PackedVector2Array([
		Vector2(turret_half_width + 50.0, -13.0),
		Vector2(turret_half_width + 33.0, -18.0),
		Vector2(turret_half_width + 25.0, -6.0),
		Vector2(turret_half_width + 34.0, 8.0),
		Vector2(turret_half_width + 50.0, 4.0)
	])
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainTube", PackedVector2Array([
		Vector2(-8.0, -4.0),
		Vector2(barrel_length - 7.0, -4.0),
		Vector2(barrel_length - 2.0, -2.6),
		Vector2(barrel_length - 2.0, 2.6),
		Vector2(barrel_length - 7.0, 4.0),
		Vector2(-8.0, 4.0)
	]))
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainShadow", PackedVector2Array([
		Vector2(-6.0, 1.2),
		Vector2(barrel_length - 3.0, 1.2),
		Vector2(barrel_length - 1.0, 3.0),
		Vector2(-6.0, 3.0)
	]))
	_set_turret_polygon("MainCannonPivot/MainBarrel/MainBore", PackedVector2Array([
		Vector2(barrel_length - 1.5, -4.0),
		Vector2(barrel_length + 5.5, -3.0),
		Vector2(barrel_length + 6.5, 0.0),
		Vector2(barrel_length + 5.5, 3.0),
		Vector2(barrel_length - 1.5, 4.0)
	]))
	_set_node_position(turret_visual, "MainCannonPivot/MainBarrel/MainMuzzle", Vector2(barrel_length + 6.5, 0.0))

	var fume_extractor := _ensure_main_barrel_polygon(main_pivot, "LeopardFumeExtractor", 5)
	fume_extractor.color = Color(0.36, 0.78, 0.28, 1.0)
	fume_extractor.polygon = PackedVector2Array([
		Vector2(barrel_length * 0.42, -5.0),
		Vector2(barrel_length * 0.58, -5.0),
		Vector2(barrel_length * 0.6, 5.0),
		Vector2(barrel_length * 0.4, 5.0)
	])
	var muzzle_band := _ensure_main_barrel_polygon(main_pivot, "LeopardMuzzleBand", 6)
	muzzle_band.color = Color(0.12, 0.13, 0.12, 1.0)
	muzzle_band.polygon = PackedVector2Array([
		Vector2(barrel_length - 6.0, -4.4),
		Vector2(barrel_length - 1.0, -4.4),
		Vector2(barrel_length - 1.0, 4.4),
		Vector2(barrel_length - 6.0, 4.4)
	])

	var machine_pivot := turret_visual.get_node_or_null("MachineGunPivot") as Node2D
	if machine_pivot != null:
		machine_pivot.position = Vector2(0.0, -30.0)
	_set_turret_polygon("MachineGunPivot/MachineGun/MachineTube", PackedVector2Array([
		Vector2(-machine_length * 0.7, -2.0),
		Vector2(machine_length * 0.25, -2.0),
		Vector2(machine_length * 0.25, 2.0),
		Vector2(-machine_length * 0.7, 2.0)
	]))
	_set_node_position(turret_visual, "MachineGunPivot/MachineGun/MachineMuzzle", Vector2(-machine_length * 0.7, 0.0))

	var secondary := turret_visual.get_node_or_null("SecondaryLauncher") as Node2D
	if secondary != null:
		secondary.position = Vector2(8.0, -22.0)
		secondary.visible = bool(variant.get("secondary_visual_enabled", true))
	_set_turret_polygon("SecondaryLauncher/LauncherTube", PackedVector2Array([
		Vector2(-secondary_size, -secondary_size * 0.8),
		Vector2(secondary_size * 1.7, -secondary_size * 0.8),
		Vector2(secondary_size * 1.7, secondary_size * 0.8),
		Vector2(-secondary_size, secondary_size * 0.8)
	]))
	_set_turret_color("SecondaryLauncher/LauncherTube", variant.get("secondary_color", Color(0.09, 0.095, 0.09, 1.0)) as Color)
	_set_turret_polygon("SecondaryLauncher/LauncherHighlight", PackedVector2Array([
		Vector2(-secondary_size + 2.0, -secondary_size * 0.45),
		Vector2(secondary_size * 1.35, -secondary_size * 0.45),
		Vector2(secondary_size * 1.35, 0.0),
		Vector2(-secondary_size + 2.0, 0.0)
	]))
	_set_turret_color("SecondaryLauncher/LauncherHighlight", variant.get("secondary_highlight_color", Color(0.18, 0.2, 0.17, 1.0)) as Color)
	_set_node_position(turret_visual, "SecondaryLauncher/SecondaryMuzzle", Vector2(secondary_size * 1.9, 0.0))
	_update_coaxial_machine_gun(turret_visual, turret_half_width, barrel_length, true)


func _clear_leopard_turret_details(turret_visual: Node2D) -> void:
	for node_name in ["LeopardTurretBustle", "LeopardCommanderSight", "LeopardMarkPanel", "LeopardCross", "LeopardGunMantlet", "LeopardTurretFrontRed", "LeopardRoofMachineMount", "LeopardAntenna", "LeopardWireTurret", "LeopardWireMantlet", "LeopardWireBustle", "BlueprintTurretCollision", "BlueprintTurretPivot", "BlueprintGunRoot", "BlueprintMuzzle"]:
		var node := turret_visual.get_node_or_null(node_name) as CanvasItem
		if node != null:
			node.visible = false
	var main_pivot := turret_visual.get_node_or_null("MainCannonPivot") as Node2D
	if main_pivot != null:
		var main_barrel := main_pivot.get_node_or_null("MainBarrel") as Node2D
		if main_barrel != null:
			for node_name in ["LeopardFumeExtractor", "LeopardMuzzleBand", "LeopardWireMainGun", "LeopardWireFumeExtractor", "BlueprintMainGunAxis", "BlueprintRecoilRails", "BlueprintMuzzle"]:
				var barrel_node := main_barrel.get_node_or_null(node_name) as CanvasItem
				if barrel_node != null:
					barrel_node.visible = false


func _set_polygon(node_name: String, polygon: PackedVector2Array) -> void:
	var poly := body_visual.get_node_or_null(node_name) as Polygon2D
	if poly != null:
		poly.visible = true
		poly.polygon = polygon


func _set_body_color(node_name: String, color: Color) -> void:
	var poly := body_visual.get_node_or_null(node_name) as Polygon2D
	if poly != null:
		poly.color = color


func _ensure_body_polygon(node_name: String, z: int) -> Polygon2D:
	var poly := body_visual.get_node_or_null(node_name) as Polygon2D
	if poly == null:
		poly = Polygon2D.new()
		poly.name = node_name
		body_visual.add_child(poly)
	poly.visible = true
	poly.z_index = z
	return poly


func _ensure_body_line(node_name: String, width: float) -> Line2D:
	var line := body_visual.get_node_or_null(node_name) as Line2D
	if line == null:
		line = Line2D.new()
		line.name = node_name
		body_visual.add_child(line)
	line.visible = true
	line.width = width
	line.joint_mode = 0
	return line


func _set_body_wire(node_name: String, points: PackedVector2Array, color: Color, width: float) -> void:
	var line := _ensure_body_line(node_name, width)
	line.default_color = _with_wire_alpha(color)
	line.points = _make_closed_polyline(points)


func _set_body_marker(node_name: String, position: Vector2, radius: float, fill: Color, outline: Color) -> void:
	var marker := _ensure_body_polygon(node_name, 20)
	marker.position = position
	marker.color = fill
	marker.polygon = _make_wheel_polygon(radius, 0)
	var ring := marker.get_node_or_null("Outline") as Line2D
	if ring == null:
		ring = Line2D.new()
		ring.name = "Outline"
		marker.add_child(ring)
	ring.visible = true
	ring.width = 1.5
	ring.default_color = outline
	ring.points = _make_circle_polyline(radius + 1.0, 24)


func _set_turret_polygon(node_path: String, polygon: PackedVector2Array) -> void:
	var node := turret.get_node_or_null("TurretVisual/" + node_path) as Polygon2D
	if node != null:
		node.visible = true
		node.polygon = polygon


func _set_turret_color(node_path: String, color: Color) -> void:
	var node := turret.get_node_or_null("TurretVisual/" + node_path) as Polygon2D
	if node != null:
		node.color = color


func _ensure_turret_polygon(node_name: String, z: int) -> Polygon2D:
	var turret_visual := turret.get_node_or_null("TurretVisual") as Node2D
	var poly := turret_visual.get_node_or_null(node_name) as Polygon2D
	if poly == null:
		poly = Polygon2D.new()
		poly.name = node_name
		turret_visual.add_child(poly)
	poly.visible = true
	poly.z_index = z
	return poly


func _ensure_turret_line(node_name: String, width: float) -> Line2D:
	var turret_visual := turret.get_node_or_null("TurretVisual") as Node2D
	var line := turret_visual.get_node_or_null(node_name) as Line2D
	if line == null:
		line = Line2D.new()
		line.name = node_name
		turret_visual.add_child(line)
	line.visible = true
	line.width = width
	line.joint_mode = 0
	return line


func _set_turret_wire(node_name: String, points: PackedVector2Array, color: Color, width: float) -> void:
	var line := _ensure_turret_line(node_name, width)
	line.default_color = _with_wire_alpha(color)
	line.points = _make_closed_polyline(points)


func _set_turret_marker(node_name: String, position: Vector2, radius: float, fill: Color, outline: Color) -> void:
	var marker := _ensure_turret_polygon(node_name, 20)
	marker.position = position
	marker.color = fill
	marker.polygon = _make_wheel_polygon(radius, 0)
	var ring := marker.get_node_or_null("Outline") as Line2D
	if ring == null:
		ring = Line2D.new()
		ring.name = "Outline"
		marker.add_child(ring)
	ring.visible = true
	ring.width = 1.4
	ring.default_color = outline
	ring.points = _make_circle_polyline(radius + 0.8, 20)


func _ensure_main_barrel_polygon(main_pivot: Node2D, node_name: String, z: int) -> Polygon2D:
	if main_pivot == null:
		return Polygon2D.new()
	var main_barrel := main_pivot.get_node_or_null("MainBarrel") as Node2D
	if main_barrel == null:
		return Polygon2D.new()
	var poly := main_barrel.get_node_or_null(node_name) as Polygon2D
	if poly == null:
		poly = Polygon2D.new()
		poly.name = node_name
		main_barrel.add_child(poly)
	poly.visible = true
	poly.z_index = z
	return poly


func _ensure_main_barrel_line(main_pivot: Node2D, node_name: String, width: float) -> Line2D:
	if main_pivot == null:
		return Line2D.new()
	var main_barrel := main_pivot.get_node_or_null("MainBarrel") as Node2D
	if main_barrel == null:
		return Line2D.new()
	var line := main_barrel.get_node_or_null(node_name) as Line2D
	if line == null:
		line = Line2D.new()
		line.name = node_name
		main_barrel.add_child(line)
	line.visible = true
	line.width = width
	line.joint_mode = 0
	return line


func _set_main_barrel_wire(main_pivot: Node2D, node_name: String, points: PackedVector2Array, color: Color, width: float) -> void:
	var line := _ensure_main_barrel_line(main_pivot, node_name, width)
	line.default_color = _with_wire_alpha(color)
	line.points = _make_closed_polyline(points)


func _set_main_barrel_marker(main_pivot: Node2D, node_name: String, position: Vector2, radius: float, fill: Color, outline: Color) -> void:
	var marker := _ensure_main_barrel_polygon(main_pivot, node_name, 20)
	marker.position = position
	marker.color = fill
	marker.polygon = _make_wheel_polygon(radius, 0)
	var ring := marker.get_node_or_null("Outline") as Line2D
	if ring == null:
		ring = Line2D.new()
		ring.name = "Outline"
		marker.add_child(ring)
	ring.visible = true
	ring.width = 1.4
	ring.default_color = outline
	ring.points = _make_circle_polyline(radius + 0.8, 20)


func _set_node_position(root: Node, node_path: String, position: Vector2) -> void:
	var node := root.get_node_or_null(node_path) as Node2D
	if node != null:
		node.position = position


func _update_coaxial_machine_gun(turret_visual: Node2D, turret_half_width: float, barrel_length: float, visible: bool) -> void:
	if turret_visual == null:
		return
	var coax := turret_visual.get_node_or_null("CoaxMachineGun") as Polygon2D
	if coax == null:
		coax = Polygon2D.new()
		coax.name = "CoaxMachineGun"
		coax.color = Color(0.015, 0.015, 0.014, 1.0)
		coax.z_index = 2
		turret_visual.add_child(coax)
	coax.visible = visible
	coax.polygon = PackedVector2Array([
		Vector2(turret_half_width + 7.0, -3.0),
		Vector2(turret_half_width + barrel_length * 0.68, -3.0),
		Vector2(turret_half_width + barrel_length * 0.68, -1.4),
		Vector2(turret_half_width + 7.0, -1.4)
	])


func _make_wheel_polygon(radius: float, tooth_count: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	var segments := maxi(tooth_count * 2, 16) if tooth_count > 0 else 16
	for i in range(segments):
		var angle := TAU * float(i) / float(segments)
		var r := radius
		if tooth_count > 0 and i % 2 == 0:
			r += 2.2
		points.append(Vector2(cos(angle), sin(angle)) * r)
	return points


func _make_closed_polyline(points: PackedVector2Array) -> PackedVector2Array:
	var closed := PackedVector2Array()
	for point in points:
		closed.append(point)
	if not closed.is_empty():
		closed.append(closed[0])
	return closed


func _make_circle_polyline(radius: float, segments: int = 32) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(maxi(segments, 8) + 1):
		var angle := TAU * float(i) / float(maxi(segments, 8))
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points


func _build_variants() -> Array[Dictionary]:
	return [
		{
			"name": "Assault 5",
			"road_wheels": 5,
			"body_half_width": 76.0,
			"body_height": 38.0,
			"wheel_spacing": 24.0,
			"road_y": 18.0,
			"mass": 18400.0,
			"gravity_scale": 1.35,
			"linear_damp": 0.018,
			"angular_damp": 3.4,
			"suspension_length": 38.0,
			"spring_strength": 185000.0,
			"damping": 36000.0,
			"max_angular_velocity": 0.95,
			"stabilization_strength": 120000.0,
			"side_friction": 0.075,
			"engine_power": 18000000.0,
			"max_speed": 315.0,
			"acceleration": 1.35,
			"brake_force": 1100000.0,
			"reverse_power": 0.58,
			"engine_response": 16.0,
			"idle_power": 0.09,
			"boost_power_multiplier": 2.15,
			"boost_max_speed_multiplier": 2.45,
			"drive_engine_rpm": 7000.0,
			"boost_engine_rpm": 27000.0,
			"track_speed_at_drive_rpm": 390.0,
			"engine_hold_force": 780000.0,
			"track_rolling_drag_rate": 0.92,
			"drivetrain_engine_brake_rate": 4.4,
			"drivetrain_reverse_brake_rate": 3.2,
			"track_static_grip_speed": 12.0,
			"track_static_grip_rate": 10.0,
			"armor_max_health": 1750.0,
			"front_armor": 260.0,
			"side_armor": 145.0,
			"rear_armor": 95.0,
			"turret_half_width": 34.0,
			"barrel_length": 36.0,
			"machine_length": 54.0,
			"secondary_size": 11.0,
			"main_mass": 105.0,
			"main_speed": 1780.0,
			"main_mass_scale": 1.22,
			"main_speed_scale": 1.04,
			"main_cooldown": 1.25,
			"machine_mass": 0.55,
			"machine_speed": 1260.0,
			"machine_mass_scale": 1.35,
			"machine_speed_scale": 1.08,
			"machine_cooldown": 0.065,
			"missile_mass": 26.0,
			"missile_speed": 610.0,
			"secondary_mass_scale": 1.25,
			"secondary_speed_scale": 1.1,
			"secondary_cooldown": 2.1,
			"secondary_salvo_count": 8,
			"recoil_scale": 2.1,
			"drive_teeth": 8,
			"track_teeth_spacing": 11.0
		},
		{
			"name": "Breaker 7",
			"road_wheels": 7,
			"body_half_width": 102.0,
			"body_height": 42.0,
			"wheel_spacing": 23.0,
			"road_y": 19.0,
			"mass": 38000.0,
			"gravity_scale": 1.38,
			"linear_damp": 0.016,
			"angular_damp": 4.2,
			"suspension_length": 41.0,
			"spring_strength": 285000.0,
			"damping": 60000.0,
			"max_angular_velocity": 0.82,
			"stabilization_strength": 230000.0,
			"side_friction": 0.085,
			"engine_power": 32000000.0,
			"max_speed": 335.0,
			"acceleration": 1.25,
			"brake_force": 1850000.0,
			"reverse_power": 0.6,
			"engine_response": 17.0,
			"idle_power": 0.1,
			"boost_power_multiplier": 2.25,
			"boost_max_speed_multiplier": 2.55,
			"drive_engine_rpm": 7600.0,
			"boost_engine_rpm": 29500.0,
			"track_speed_at_drive_rpm": 430.0,
			"engine_hold_force": 1500000.0,
			"track_rolling_drag_rate": 1.02,
			"drivetrain_engine_brake_rate": 4.8,
			"drivetrain_reverse_brake_rate": 3.6,
			"track_static_grip_speed": 13.0,
			"track_static_grip_rate": 11.5,
			"armor_max_health": 2350.0,
			"front_armor": 340.0,
			"side_armor": 195.0,
			"rear_armor": 130.0,
			"turret_half_width": 43.0,
			"barrel_length": 48.0,
			"machine_length": 64.0,
			"secondary_size": 13.0,
			"main_mass": 145.0,
			"main_speed": 1720.0,
			"main_mass_scale": 1.65,
			"main_speed_scale": 1.08,
			"main_cooldown": 1.65,
			"machine_mass": 0.85,
			"machine_speed": 1320.0,
			"machine_mass_scale": 1.9,
			"machine_speed_scale": 1.12,
			"machine_cooldown": 0.072,
			"missile_mass": 38.0,
			"missile_speed": 660.0,
			"secondary_mass_scale": 1.75,
			"secondary_speed_scale": 1.16,
			"secondary_cooldown": 2.45,
			"secondary_salvo_count": 10,
			"recoil_scale": 2.25,
			"drive_teeth": 9,
			"track_teeth_spacing": 10.5
		},
		{
			"name": "Fortress 9",
			"road_wheels": 9,
			"body_half_width": 128.0,
			"body_height": 46.0,
			"wheel_spacing": 22.0,
			"road_y": 20.0,
			"mass": 69800.0,
			"gravity_scale": 1.42,
			"linear_damp": 0.014,
			"angular_damp": 5.1,
			"suspension_length": 44.0,
			"spring_strength": 455000.0,
			"damping": 98000.0,
			"max_angular_velocity": 0.68,
			"stabilization_strength": 380000.0,
			"side_friction": 0.095,
			"engine_power": 52000000.0,
			"max_speed": 350.0,
			"acceleration": 1.12,
			"brake_force": 3150000.0,
			"reverse_power": 0.62,
			"engine_response": 18.0,
			"idle_power": 0.11,
			"boost_power_multiplier": 2.35,
			"boost_max_speed_multiplier": 2.7,
			"drive_engine_rpm": 8200.0,
			"boost_engine_rpm": 32000.0,
			"track_speed_at_drive_rpm": 470.0,
			"engine_hold_force": 2800000.0,
			"track_rolling_drag_rate": 1.15,
			"drivetrain_engine_brake_rate": 5.5,
			"drivetrain_reverse_brake_rate": 4.2,
			"track_static_grip_speed": 14.0,
			"track_static_grip_rate": 13.0,
			"armor_max_health": 3200.0,
			"front_armor": 470.0,
			"side_armor": 260.0,
			"rear_armor": 170.0,
			"turret_half_width": 54.0,
			"barrel_length": 62.0,
			"machine_length": 76.0,
			"secondary_size": 15.0,
			"main_mass": 210.0,
			"main_speed": 1680.0,
			"main_mass_scale": 2.35,
			"main_speed_scale": 1.12,
			"main_cooldown": 2.05,
			"machine_mass": 1.25,
			"machine_speed": 1380.0,
			"machine_mass_scale": 2.65,
			"machine_speed_scale": 1.18,
			"machine_cooldown": 0.085,
			"missile_mass": 58.0,
			"missile_speed": 700.0,
			"secondary_mass_scale": 2.45,
			"secondary_speed_scale": 1.22,
			"secondary_cooldown": 2.9,
			"secondary_salvo_count": 12,
			"recoil_scale": 2.45,
			"drive_teeth": 10,
			"track_teeth_spacing": 10.0
		},
		{
			"name": "Leopard 2A7 Clean Rebuild",
			"leopard_clean_visual": true,
			"road_wheels": 7,
			"return_rollers": 4,
			"road_wheel_radius": 18.0,
			"idler_radius": 18.0,
			"drive_radius": 20.0,
			"return_roller_radius": 7.0,
			"body_half_width": 180.0,
			"body_height": 60.0,
			"wheel_spacing": 34.0,
			"road_y": 34.0,
			"mass": 66500.0,
			"gravity_scale": 1.38,
			"linear_damp": 0.015,
			"angular_damp": 4.7,
			"suspension_length": 48.0,
			"spring_strength": 455000.0,
			"damping": 92000.0,
			"max_angular_velocity": 0.72,
			"stabilization_strength": 360000.0,
			"side_friction": 0.09,
			"engine_power": 50000000.0,
			"max_speed": 360.0,
			"acceleration": 1.18,
			"brake_force": 3000000.0,
			"reverse_power": 0.66,
			"engine_response": 19.0,
			"idle_power": 0.1,
			"boost_power_multiplier": 2.25,
			"boost_max_speed_multiplier": 2.6,
			"drive_engine_rpm": 7600.0,
			"boost_engine_rpm": 30000.0,
			"track_speed_at_drive_rpm": 455.0,
			"engine_hold_force": 2600000.0,
			"track_rolling_drag_rate": 1.08,
			"drivetrain_engine_brake_rate": 5.0,
			"drivetrain_reverse_brake_rate": 3.8,
			"track_static_grip_speed": 14.0,
			"track_static_grip_rate": 12.5,
			"armor_max_health": 3400.0,
			"front_armor": 520.0,
			"side_armor": 290.0,
			"rear_armor": 175.0,
			"turret_half_width": 56.0,
			"barrel_length": 154.0,
			"machine_length": 56.0,
			"secondary_size": 8.0,
			# Clean wireframe art template. Copy these fields for future tanks.
			"wire_hull_half_width": 180.0,
			"wire_hull_top_y": -28.0,
			"wire_hull_bottom_y": 29.0,
			"wire_hull_front_slope": 34.0,
			"wire_hull_rear_slope": 34.0,
			"wire_hull_rear_tip": 8.0,
			"wire_deck_front_x": -100.0,
			"wire_deck_rear_x": 98.0,
			"wire_deck_top_y": -25.0,
			"wire_deck_bottom_y": 13.0,
			"wire_skirt_front_x": -138.0,
			"wire_skirt_rear_x": 132.0,
			"wire_skirt_top_y": -2.0,
			"wire_skirt_bottom_y": 26.0,
			"wire_track_front_x": -168.0,
			"wire_track_rear_x": 164.0,
			"wire_track_top_y": 22.0,
			"wire_track_bottom_y": 58.0,
			"wire_turret_front_length": 34.0,
			"wire_turret_rear_length": 42.0,
			"wire_turret_top_y": -22.0,
			"wire_turret_bottom_y": 11.0,
			"wire_turret_nose_y": -7.0,
			"wire_gun_mount_x": 76.0,
			"wire_gun_mount_y": -7.0,
			"wire_mantlet_width": 24.0,
			"wire_mantlet_height": 20.0,
			"wire_barrel_height": 6.4,
			"wire_machine_mount_x": 2.0,
			"wire_machine_mount_y": -29.0,
			"wire_antenna_x": -109.0,
			"wire_antenna_top_y": -72.0,
			"main_mass": 120.0,
			"main_speed": 1750.0,
			"main_mass_scale": 1.41,
			"main_speed_scale": 1.06,
			"main_cooldown": 1.55,
			"machine_mass": 0.011,
			"machine_speed": 1220.0,
			"machine_mass_scale": 0.031,
			"machine_speed_scale": 1.09,
			"machine_cooldown": 0.075,
			"missile_mass": 0.0,
			"missile_speed": 0.0,
			"secondary_mass_scale": 1.0,
			"secondary_speed_scale": 1.0,
			"secondary_cooldown": 3.0,
			"secondary_salvo_count": 1,
			"secondary_launcher_enabled": false,
			"secondary_visual_enabled": true,
			"secondary_color": Color(0.09, 0.095, 0.09, 1.0),
			"secondary_highlight_color": Color(0.18, 0.2, 0.17, 1.0),
			"vertical_stabilizer_enabled": true,
			"vertical_stabilizer_strength": 1.0,
			"vertical_stabilizer_response": 26.0,
			"coax_machine_visible": true,
			"recoil_scale": 1.85,
			"drive_teeth": 9,
			"track_teeth_spacing": 10.5
		},
		{
			"name": "Pocket Assault Wireframe",
			"blueprint_wire_visual": true,
			"road_wheels": 5,
			"return_rollers": 2,
			"road_wheel_radius": 10.0,
			"idler_radius": 15.0,
			"drive_radius": 16.0,
			"return_roller_radius": 5.0,
			"body_half_width": 92.0,
			"body_height": 52.0,
			"wheel_spacing": 25.0,
			"road_y": 27.0,
			"mass": 36000.0,
			"gravity_scale": 1.32,
			"linear_damp": 0.035,
			"angular_damp": 7.2,
			"external_armor_enabled": false,
			"external_armor_plate_count": 0,
			"external_armor_plate_health": 180.0,
			"external_armor_plate_size": Vector2(18.0, 24.0),
			"external_armor_start": Vector2(0.0, 7.0),
			"external_armor_spacing": 19.0,
			"external_armor_hit_radius": 18.0,
			"external_armor_color": Color(0.47, 0.28, 0.13, 1.0),
			"chain_armor_enabled": false,
			"chain_armor_count": 0,
			"chain_armor_segments": 4,
			"chain_armor_health": 90.0,
			"chain_armor_start": Vector2(0.0, 22.0),
			"chain_armor_spacing": 18.0,
			"chain_armor_link_length": 7.5,
			"chain_armor_link_radius": 2.7,
			"chain_armor_bottom_plate_size": Vector2(10.0, 8.0),
			"chain_armor_collision_radius": 7.0,
			"chain_armor_hit_radius": 13.0,
			"chain_armor_color": Color(0.36, 0.22, 0.1, 1.0),
			"suspension_length": 38.0,
			"spring_strength": 430000.0,
			"damping": 125000.0,
			"max_angular_velocity": 0.48,
			"stabilization_strength": 420000.0,
			"side_friction": 0.11,
			"engine_power": 26000000.0,
			"max_speed": 300.0,
			"acceleration": 1.08,
			"brake_force": 2100000.0,
			"reverse_power": 0.62,
			"engine_response": 16.0,
			"idle_power": 0.1,
			"boost_power_multiplier": 2.1,
			"boost_max_speed_multiplier": 2.25,
			"drive_engine_rpm": 6500.0,
			"boost_engine_rpm": 22000.0,
			"track_speed_at_drive_rpm": 360.0,
			"hard_max_speed_limit_enabled": false,
			"track_power_fade_start_ratio": 0.88,
			"track_overspeed_drag_rate": 0.85,
			"engine_hold_force": 1700000.0,
			"track_rolling_drag_rate": 1.2,
			"drivetrain_engine_brake_rate": 5.2,
			"drivetrain_reverse_brake_rate": 4.0,
			"track_static_grip_speed": 12.0,
			"track_static_grip_rate": 12.0,
			"armor_max_health": 1900.0,
			"front_armor": 270.0,
			"side_armor": 150.0,
			"rear_armor": 100.0,
			"turret_half_width": 22.0,
			"blueprint_turret_half_height": 18.0,
			"barrel_length": 62.0,
			"machine_length": 32.0,
			"secondary_size": 6.0,
			"main_mass": 70.0,
			"main_speed": 1280.0,
			"main_mass_scale": 1.0,
			"main_speed_scale": 1.0,
			"main_cooldown": 1.25,
			"machine_mass": 0.18,
			"machine_speed": 950.0,
			"machine_mass_scale": 1.0,
			"machine_speed_scale": 1.0,
			"machine_cooldown": 0.09,
			"missile_mass": 0.0,
			"missile_speed": 0.0,
			"secondary_mass_scale": 1.0,
			"secondary_speed_scale": 1.0,
			"secondary_cooldown": 2.0,
			"secondary_salvo_count": 1,
			"secondary_launcher_enabled": false,
			"secondary_visual_enabled": false,
			"secondary_color": Color(0.09, 0.095, 0.09, 1.0),
			"secondary_highlight_color": Color(0.18, 0.2, 0.17, 1.0),
			"vertical_stabilizer_enabled": true,
			"vertical_stabilizer_strength": 1.0,
			"vertical_stabilizer_response": 32.0,
			"coax_machine_visible": false,
			"recoil_scale": 1.25,
			"recoil_game_unit_scale": 9.0,
			"barrel_recoil_absorption": 0.74,
			"turret_mount_absorption": 0.16,
			"chassis_recoil_transfer_ratio": 0.10,
			"recoil_transfer_time": 0.09,
			"turret_recoil_shake_scale": 0.02,
			"recoil_torque_scale": 6.5,
			"stabilization_angular_damping_ratio": 0.32,
			"drive_teeth": 12,
			"track_teeth_spacing": 8.0,
			"track_teeth_length": 7.0,
			"track_links_wire_enabled": true,
			"track_link_count": 56,
			"track_link_wire_width": 1.1,
			"track_slack": 5.0,
			"track_bottom_slack": 2.0,
			"track_contact_sampling_enabled": true,
			"track_contact_start_ratio": 0.92,
			"track_contact_extra_length": 10.0,
			"track_visual_ground_follow_ratio": 0.12,
			"track_visual_max_ground_follow": 4.0,
			"engine_to_armor_shake_ratio": 0.5,
			"engine_shake_multiplier": 2.0,
			"engine_to_body_shake_delay": 0.2,
			"engine_to_track_shake_delay": 0.08,
			"engine_to_track_shake_ratio": 0.34,
			"engine_to_physics_shake_ratio": 0.18,
			"drivetrain_pulse_strength": 1.2,
			"blueprint_exhaust_pipe_points": [
				Vector2(-82.0, 6.0),
				Vector2(-95.0, -2.0),
				Vector2(-108.0, -2.0)
			],
			"blueprint_gun_root_inset": 7.0,
			"g_force_marker_enabled": true
		}
	]
