class_name WheelSuspension2D
extends Node2D

## Single raycast wheel used as one suspension sample point.

enum WheelRole { IDLER, ROAD, RETURN_ROLLER, DRIVE }

@export_enum("Idler", "Road", "Return Roller", "Drive") var wheel_role: int = WheelRole.ROAD
@export var suspension_length: float = 22.0:
	set(value):
		suspension_length = maxf(value, 1.0)
		_update_raycast_length()
@export var spring_strength: float = 26000.0
@export var damping: float = 4200.0
@export var suspension_length_scale: float = 1.0
@export var spring_strength_scale: float = 1.0
@export var damping_scale: float = 1.0
@export var visual_compression_scale: float = 1.0
@export var wheel_radius: float = 7.0:
	set(value):
		wheel_radius = maxf(value, 0.0)
		_update_raycast_length()
@export_range(0.0, 1.0, 0.01) var drive_factor: float = 1.0
@export var visual_height_offset: float = 0.0
@export var min_visual_extension: float = 8.0
@export var max_visual_extension: float = 32.0
@export var visual_follow_speed: float = 18.0
@export var visual_compress_speed: float = 180.0
@export var visual_extend_speed: float = 120.0
@export var wheel_spin_scale: float = 1.0
@export var use_track_contact_sample: bool = true
@export_range(0.0, 1.5, 0.01) var track_contact_start_ratio: float = 0.9
@export var track_contact_extra_length: float = 8.0
@export var track_visual_clearance: float = 2.0
@export var max_compression_velocity: float = 520.0
@export_range(0.05, 1.0, 0.01) var landing_compression_velocity_scale: float = 0.35
@export var landing_force_limit_multiplier: float = 2.8
@export var raycast_path: NodePath = NodePath("RayCast2D")
@export var wheel_visual_path: NodePath = NodePath("WheelVisual")

var is_grounded: bool = false
var current_distance: float = 0.0
var compression: float = 0.0
var previous_compression: float = 0.0
var compression_velocity: float = 0.0
var suspension_force: float = 0.0
var ground_normal: Vector2 = Vector2.UP
var ground_tangent: Vector2 = Vector2.RIGHT
var contact_point: Vector2 = Vector2.ZERO
var just_landed: bool = false
var landing_compression_velocity: float = 0.0

@onready var raycast: RayCast2D = get_node_or_null(raycast_path)
@onready var wheel_visual: Node2D = get_node_or_null(wheel_visual_path)


func _ready() -> void:
	_update_raycast_length()


func apply_config(config: TankChassisConfig) -> void:
	suspension_length = config.suspension_length * suspension_length_scale
	spring_strength = config.default_spring_strength * spring_strength_scale
	damping = config.default_damping * damping_scale
	_update_raycast_length()


func sample(delta: float, chassis_velocity_at_point: Vector2) -> void:
	just_landed = false
	landing_compression_velocity = 0.0
	if not participates_in_suspension():
		_clear_ground_state(delta)
		return

	var was_grounded: bool = is_grounded
	previous_compression = compression

	if raycast == null:
		_clear_ground_state(delta)
		return

	# Suspension sampling is world-down, not chassis-down. In tracked mode the
	# ray starts near the lower track run, so the contact patch belongs to the
	# track segment under this station rather than to the wheel center itself.
	var contact_start_offset: float = wheel_radius * track_contact_start_ratio if use_track_contact_sample else 0.0
	var ray_total_length: float = suspension_length + wheel_radius + (track_contact_extra_length if use_track_contact_sample else 0.0)
	var ray_start := global_position + Vector2.DOWN * contact_start_offset
	var ray_end := global_position + Vector2.DOWN * ray_total_length
	raycast.position = Vector2.DOWN * contact_start_offset
	raycast.target_position = raycast.to_local(ray_end)
	raycast.force_raycast_update()

	if raycast.is_colliding():
		is_grounded = true
		contact_point = raycast.get_collision_point()
		ground_normal = raycast.get_collision_normal().normalized()
		if ground_normal == Vector2.ZERO:
			ground_normal = Vector2.UP
		elif ground_normal.dot(Vector2.UP) < 0.0:
			# Some CollisionPolygon2D windings can report the underside normal.
			# The tank suspension should always support away from gravity.
			ground_normal = -ground_normal

		var track_contact_allowance: float = track_contact_extra_length if use_track_contact_sample else 0.0
		var hit_distance: float = maxf(0.0, global_position.distance_to(contact_point) - wheel_radius - track_contact_allowance)
		current_distance = clampf(hit_distance, 0.0, suspension_length)
		compression = clampf(suspension_length - current_distance, 0.0, suspension_length)

		# Positive velocity means the spring is being compressed this frame.
		var raw_compression_velocity: float = (compression - previous_compression) / maxf(delta, 0.0001)
		compression_velocity = clampf(raw_compression_velocity, -max_compression_velocity, max_compression_velocity)
		if not was_grounded and compression_velocity > 0.0:
			# The first contact after falling should load the suspension quickly,
			# but not create an infinite damping spike from the raycast jump.
			just_landed = true
			landing_compression_velocity = compression_velocity
			compression_velocity *= landing_compression_velocity_scale
		var spring_force := compression * spring_strength
		var damping_force := compression_velocity * damping

		# Velocity along the ground normal adds extra damping against bounce.
		var point_axis_speed := chassis_velocity_at_point.dot(ground_normal)
		var anti_bounce_force := -point_axis_speed * damping * 0.35

		suspension_force = maxf(0.0, spring_force + damping_force + anti_bounce_force)
		var force_limit: float = spring_strength * suspension_length * maxf(landing_force_limit_multiplier, 1.0)
		suspension_force = minf(suspension_force, force_limit)
		ground_tangent = Vector2(ground_normal.y, -ground_normal.x).normalized()
		if ground_tangent.dot(global_transform.x) < 0.0:
			ground_tangent = -ground_tangent
	else:
		_clear_ground_state(delta)


func update_visual(delta: float, chassis_speed: float, brake_lock: float = 0.0, forced_compression_ratio: float = 0.0) -> void:
	if wheel_visual == null:
		return

	if wheel_role == WheelRole.RETURN_ROLLER:
		wheel_visual.position = wheel_visual.position.lerp(Vector2.ZERO, clampf(delta * visual_follow_speed, 0.0, 1.0))
		if wheel_radius > 0.0 and brake_lock < 0.95:
			wheel_visual.rotation += (chassis_speed / wheel_radius) * delta * wheel_spin_scale * (1.0 - brake_lock)
		return

	var visual_y: float = 0.0
	if wheel_role == WheelRole.ROAD:
		var compression_ratio := clampf(compression / maxf(suspension_length, 1.0), 0.0, 1.0)
		compression_ratio = clampf(compression_ratio * visual_compression_scale, 0.0, 1.0)
		compression_ratio = maxf(compression_ratio, clampf(forced_compression_ratio, 0.0, 1.0))
		visual_y = lerpf(max_visual_extension, min_visual_extension, compression_ratio)
		if not is_grounded:
			visual_y = max_visual_extension
		visual_y = clampf(visual_y, min_visual_extension, maxf(min_visual_extension, max_visual_extension))

	var target_position := Vector2(0.0, visual_y + visual_height_offset)
	if use_track_contact_sample and is_grounded:
		var local_contact: Vector2 = to_local(contact_point)
		var max_center_y: float = local_contact.y - wheel_radius - track_visual_clearance
		target_position.y = minf(target_position.y, max_center_y)
	if wheel_role == WheelRole.ROAD:
		var current_position: Vector2 = wheel_visual.position
		current_position.x = lerpf(current_position.x, target_position.x, clampf(delta * visual_follow_speed, 0.0, 1.0))
		var travel_speed: float = visual_compress_speed if target_position.y < current_position.y else visual_extend_speed
		current_position.y = move_toward(current_position.y, target_position.y, maxf(travel_speed, 1.0) * delta)
		wheel_visual.position = current_position
	else:
		wheel_visual.position = target_position
	if use_track_contact_sample and is_grounded:
		var local_contact_after: Vector2 = to_local(contact_point)
		var hard_max_center_y: float = local_contact_after.y - wheel_radius - track_visual_clearance
		if wheel_visual.position.y > hard_max_center_y:
			wheel_visual.position.y = hard_max_center_y

	if wheel_radius > 0.0 and brake_lock < 0.95:
		wheel_visual.rotation += (chassis_speed / wheel_radius) * delta * wheel_spin_scale * (1.0 - brake_lock)


func get_track_point_local(owner_node: Node2D) -> Vector2:
	var ray_total_length: float = suspension_length + wheel_radius + (track_contact_extra_length if use_track_contact_sample else 0.0)
	var point: Vector2 = contact_point if is_grounded else global_position + Vector2.DOWN * ray_total_length
	return owner_node.to_local(point)


func get_force_vector() -> Vector2:
	return ground_normal * suspension_force


func participates_in_suspension() -> bool:
	return wheel_role != WheelRole.RETURN_ROLLER


func _clear_ground_state(delta: float) -> void:
	just_landed = false
	landing_compression_velocity = 0.0
	is_grounded = false
	current_distance = suspension_length
	compression = 0.0
	compression_velocity = (compression - previous_compression) / maxf(delta, 0.0001)
	suspension_force = 0.0
	ground_normal = Vector2.UP
	ground_tangent = global_transform.x.normalized()
	var ray_total_length: float = suspension_length + wheel_radius + (track_contact_extra_length if use_track_contact_sample else 0.0)
	contact_point = global_position + Vector2.DOWN * ray_total_length


func _update_raycast_length() -> void:
	if not is_inside_tree():
		return
	if raycast == null:
		raycast = get_node_or_null(raycast_path)
	if raycast != null:
		raycast.enabled = true
		raycast.hit_from_inside = true
		var contact_start_offset: float = wheel_radius * track_contact_start_ratio if use_track_contact_sample else 0.0
		var ray_total_length: float = suspension_length + wheel_radius + (track_contact_extra_length if use_track_contact_sample else 0.0)
		raycast.position = Vector2.DOWN * contact_start_offset
		raycast.target_position = raycast.to_local(global_position + Vector2.DOWN * ray_total_length)
