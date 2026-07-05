class_name TankProjectile2D
extends Node2D

enum ProjectileKind { SHELL, BULLET, MISSILE }

const SHELL_TEXTURE := preload("res://assets/effects/shell.png")
const BULLET_TEXTURE := preload("res://assets/effects/bullet.png")
const MISSILE_TEXTURE := preload("res://assets/effects/missile.png")

@export var projectile_kind: int = ProjectileKind.SHELL
@export var projectile_mass: float = 1.0
@export var velocity: Vector2 = Vector2.RIGHT * 700.0
@export var lifetime: float = 1.5
@export var gravity: float = 0.0
@export var drag: float = 0.0
@export var quadratic_drag_scale: float = 0.001
@export var color: Color = Color(1.0, 0.76, 0.34, 1.0)
@export var trail_color: Color = Color(0.24, 0.22, 0.18, 0.45)
@export var damage_energy_scale: float = 0.0009
@export var damage_multiplier: float = 1.0
@export var visual_scale: float = 1.0
@export var impact_impulse_scale: float = 0.08
@export var pierce_count: int = 0
@export_range(0.0, 1.0, 0.01) var pierce_damage_falloff: float = 0.72
@export var homing_enabled: bool = false
@export var homing_turn_rate: float = 3.6
@export var homing_acceleration: float = 260.0

var age: float = 0.0
var trail_points: PackedVector2Array = PackedVector2Array()
var _has_impacted: bool = false
var _source_body: CollisionObject2D
var _homing_target: Node2D
var _sprite: Sprite2D
var _pierced_rids: Array[RID] = []


func configure(kind: int, start_position: Vector2, start_velocity: Vector2, start_lifetime: float, mass_value: float = 1.0, source_body: CollisionObject2D = null, homing_target: Node2D = null, damage_scale: float = 1.0, projectile_visual_scale: float = 1.0, projectile_pierce_count: int = 0, gravity_override: float = -1.0, drag_override: float = -1.0) -> void:
	projectile_kind = kind
	projectile_mass = maxf(mass_value, 0.001)
	damage_multiplier = maxf(damage_scale, 0.0)
	visual_scale = maxf(projectile_visual_scale, 0.1)
	pierce_count = maxi(projectile_pierce_count, 0)
	_source_body = source_body
	_homing_target = homing_target
	global_position = start_position
	velocity = start_velocity
	lifetime = start_lifetime
	rotation = velocity.angle()
	z_index = 40

	match projectile_kind:
		ProjectileKind.SHELL:
			color = Color(1.0, 0.7, 0.28, 1.0)
			trail_color = Color(0.3, 0.28, 0.22, 0.45)
			gravity = 760.0
			drag = 0.18
			_set_projectile_sprite(SHELL_TEXTURE)
		ProjectileKind.BULLET:
			color = Color(1.0, 0.9, 0.48, 1.0)
			trail_color = Color(1.0, 0.82, 0.28, 0.45)
			gravity = 18.0
			drag = 0.01
			if _sprite != null:
				_sprite.visible = false
		ProjectileKind.MISSILE:
			color = Color(0.86, 0.9, 0.78, 1.0)
			trail_color = Color(0.38, 0.37, 0.33, 0.58)
			gravity = -18.0
			drag = 0.0
			homing_enabled = true
			_set_projectile_sprite(MISSILE_TEXTURE)
	if gravity_override >= 0.0:
		gravity = gravity_override
	if drag_override >= 0.0:
		drag = drag_override
	if _sprite != null:
		_sprite.scale = Vector2.ONE * visual_scale


func _physics_process(delta: float) -> void:
	if _has_impacted:
		return
	age += delta
	if age >= lifetime:
		queue_free()
		return

	trail_points.append(global_position)
	while trail_points.size() > 12:
		trail_points.remove_at(0)

	_update_homing(delta)
	velocity += Vector2.DOWN * gravity * delta
	_apply_physical_drag(delta)
	var previous_position := global_position
	var next_position := global_position + velocity * delta
	if _check_impact(previous_position, next_position):
		return
	global_position = next_position
	rotation = velocity.angle()
	queue_redraw()


func _apply_physical_drag(delta: float) -> void:
	if drag <= 0.0 or delta <= 0.0:
		return
	var speed := velocity.length()
	if speed <= 0.01:
		return
	# Quadratic drag makes fast shells lose speed strongly at first, then coast more slowly.
	var drag_delta := speed * speed * drag * quadratic_drag_scale * delta
	velocity = velocity.move_toward(Vector2.ZERO, drag_delta)


func _check_impact(from_position: Vector2, to_position: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(from_position, to_position)
	query.collide_with_bodies = true
	query.collide_with_areas = false
	if _source_body != null:
		query.exclude = [_source_body.get_rid()]
	for rid in _pierced_rids:
		query.exclude.append(rid)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false

	global_position = hit["position"] as Vector2
	var collider: Object = hit["collider"]
	var speed: float = velocity.length()
	var damage: float = 0.5 * projectile_mass * speed * speed * damage_energy_scale * damage_multiplier
	var impulse: Vector2 = velocity.normalized() * projectile_mass * speed * impact_impulse_scale
	if collider != null and collider.has_method("apply_projectile_hit"):
		collider.call("apply_projectile_hit", damage, impulse, global_position, projectile_kind)
	elif collider is RigidBody2D:
		var body := collider as RigidBody2D
		body.apply_impulse(impulse, global_position - body.global_position)
	if pierce_count > 0 and collider is CollisionObject2D:
		pierce_count -= 1
		damage_multiplier *= pierce_damage_falloff
		_pierced_rids.append((collider as CollisionObject2D).get_rid())
		return false
	_has_impacted = true
	queue_free()
	return true


func _update_homing(delta: float) -> void:
	if not homing_enabled or projectile_kind != ProjectileKind.MISSILE or not is_instance_valid(_homing_target):
		return
	var to_target := (_homing_target.global_position - global_position).normalized()
	if to_target == Vector2.ZERO or velocity.length() <= 1.0:
		return
	var speed := velocity.length()
	var desired_velocity := to_target * speed
	velocity = velocity.lerp(desired_velocity, clampf(homing_turn_rate * delta, 0.0, 1.0))
	velocity += to_target * homing_acceleration * delta


func _draw() -> void:
	var shell_power_ratio := clampf((damage_multiplier - 1.0) / 9.0, 0.0, 1.0) if projectile_kind == ProjectileKind.SHELL else 0.0
	for index in range(trail_points.size() - 1):
		var ratio: float = float(index) / maxf(float(trail_points.size() - 1), 1.0)
		var local_a: Vector2 = to_local(trail_points[index])
		var local_b: Vector2 = to_local(trail_points[index + 1])
		var trail: Color = trail_color
		if shell_power_ratio > 0.0:
			trail = trail.lerp(Color(0.95, 0.56, 0.18, 0.62), shell_power_ratio)
		trail.a *= ratio
		draw_line(local_a, local_b, trail, lerpf(1.0, 3.0 + shell_power_ratio * 5.0, ratio))

	if _sprite != null and _sprite.visible:
		return

	match projectile_kind:
		ProjectileKind.SHELL:
			draw_colored_polygon(PackedVector2Array([
				Vector2(7, 0) * visual_scale,
				Vector2(-4, -3) * visual_scale,
				Vector2(-7, 0) * visual_scale,
				Vector2(-4, 3) * visual_scale
			]), color)
		ProjectileKind.BULLET:
			draw_line(Vector2(-9, 0), Vector2(4, 0), Color(0.1, 0.08, 0.035, 0.85), 2.2)
			draw_line(Vector2(-8, 0), Vector2(3, 0), color, 1.0)
		ProjectileKind.MISSILE:
			draw_colored_polygon(PackedVector2Array([
				Vector2(10, 0),
				Vector2(2, -4),
				Vector2(-8, -3),
				Vector2(-10, 3),
				Vector2(2, 4)
			]), color)
			draw_line(Vector2(-11, 0), Vector2(-18, 0), Color(1.0, 0.45, 0.15, 0.85), 3.0)


func _set_projectile_sprite(texture: Texture2D) -> void:
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "TempProjectileSprite"
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.z_index = 2
		add_child(_sprite)
	_sprite.texture = texture
	_sprite.visible = true
