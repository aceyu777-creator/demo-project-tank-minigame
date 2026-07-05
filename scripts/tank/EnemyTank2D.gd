class_name EnemyTank2D
extends RigidBody2D

const ProjectileScript := preload("res://scripts/tank/TankProjectile2D.gd")
const ENEMY_LIGHT_BODY := preload("res://assets/tank/enemy/light_body.png")
const ENEMY_MEDIUM_BODY := preload("res://assets/tank/enemy/medium_body.png")
const ENEMY_HEAVY_BODY := preload("res://assets/tank/enemy/heavy_body.png")
const ENEMY_TURRET := preload("res://assets/tank/enemy/enemy_turret.png")
const ENEMY_WHEEL := preload("res://assets/tank/enemy/enemy_wheel.png")

@export var target_path: NodePath = NodePath("../../TankChassis2D")
@export var drive_force: float = 42000.0
@export var max_speed: float = 135.0
@export var stop_distance: float = 420.0
@export var attack_range: float = 900.0
@export var fire_cooldown: float = 2.2
@export var projectile_mass: float = 38.0
@export var projectile_speed: float = 760.0
@export var projectile_lifetime: float = 2.4
@export var armor_health: float = 420.0
@export var armor_thickness: float = 70.0
@export var armor_damage_scale: float = 0.32
@export var hull_color: Color = Color(0.34, 0.19, 0.16, 1.0)
@export var turret_color: Color = Color(0.46, 0.24, 0.2, 1.0)
@export var wheel_color: Color = Color(0.08, 0.08, 0.075, 1.0)
@export var draw_health_bar: bool = false
@export var auto_build_visuals: bool = true
@export var use_temporary_art: bool = true

var health: float = 420.0
var _cooldown_left: float = 0.0
var _muzzle_flash_time: float = 0.0
var _target: Node2D
var _facing_direction: float = 1.0


func _ready() -> void:
	can_sleep = false
	add_to_group("enemy_tanks")
	health = armor_health
	_target = get_node_or_null(target_path) as Node2D
	if auto_build_visuals:
		_build_body()
	if use_temporary_art:
		_apply_temporary_art()


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_muzzle_flash_time = maxf(_muzzle_flash_time - delta, 0.0)
	var distance_to_target := INF
	if _target != null:
		distance_to_target = global_position.distance_to(_target.global_position)
		_facing_direction = signf(_target.global_position.x - global_position.x)
		if _facing_direction == 0.0:
			_facing_direction = 1.0
		_update_visual_facing()
	var forward := Vector2.RIGHT * _facing_direction
	var speed := linear_velocity.dot(forward)
	if speed < max_speed and distance_to_target > stop_distance:
		apply_central_force(forward * drive_force)
	if speed > max_speed:
		linear_velocity -= forward * (speed - max_speed)
	if _target != null and distance_to_target <= attack_range and _cooldown_left <= 0.0:
		_fire_at_target()
	angular_velocity = clampf(angular_velocity, -1.0, 1.0)
	queue_redraw()


func apply_projectile_hit(damage: float, impulse: Vector2, hit_position: Vector2, _projectile_kind: int) -> void:
	apply_impulse(impulse, hit_position - global_position)
	var effective_damage := maxf(damage - armor_thickness * 0.35, damage * 0.12) * armor_damage_scale
	health = maxf(health - effective_damage, 0.0)
	if health <= 0.0:
		queue_free()


func _fire_at_target() -> void:
	_cooldown_left = fire_cooldown
	var muzzle := global_position + Vector2(78.0 * _facing_direction, -28.0).rotated(global_rotation)
	var aim_point := _target.global_position + Vector2(0.0, -20.0)
	var direction := (aim_point - muzzle).normalized()
	var projectile: TankProjectile2D = ProjectileScript.new()
	var projectile_parent: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	projectile_parent.add_child(projectile)
	projectile.configure(TankProjectile2D.ProjectileKind.SHELL, muzzle, direction * projectile_speed + linear_velocity, projectile_lifetime, projectile_mass, self)
	apply_impulse(-direction * projectile_mass * projectile_speed * 0.45, muzzle - global_position)
	_muzzle_flash_time = 0.1


func _update_visual_facing() -> void:
	for child in get_children():
		if child is CanvasItem:
			var visual := child as CanvasItem
			if visual is Node2D:
				(visual as Node2D).scale.x = _facing_direction


func _build_body() -> void:
	if get_node_or_null("CollisionShape2D") == null:
		var shape := RectangleShape2D.new()
		shape.size = Vector2(102, 32)
		var collision := CollisionShape2D.new()
		collision.name = "CollisionShape2D"
		collision.shape = shape
		add_child(collision)

	if get_node_or_null("Hull") == null:
		var hull := Polygon2D.new()
		hull.name = "Hull"
		hull.color = hull_color
		hull.polygon = PackedVector2Array([
			Vector2(-54, -17),
			Vector2(42, -17),
			Vector2(54, -4),
			Vector2(48, 15),
			Vector2(-50, 15),
			Vector2(-58, 0)
		])
		add_child(hull)

	if get_node_or_null("Turret") == null:
		var turret := Polygon2D.new()
		turret.name = "Turret"
		turret.color = turret_color
		turret.polygon = PackedVector2Array([
			Vector2(-20, -33),
			Vector2(20, -34),
			Vector2(34, -24),
			Vector2(25, -16),
			Vector2(-24, -15)
		])
		add_child(turret)

	if get_node_or_null("Gun") == null:
		var gun := Polygon2D.new()
		gun.name = "Gun"
		gun.color = Color(0.12, 0.12, 0.11, 1.0)
		gun.polygon = PackedVector2Array([
			Vector2(24, -29),
			Vector2(78, -31),
			Vector2(80, -26),
			Vector2(24, -24)
		])
		add_child(gun)

	for index in range(5):
		var wheel_name := "Wheel_%d" % index
		if get_node_or_null(wheel_name) != null:
			continue
		var wheel := Polygon2D.new()
		wheel.name = wheel_name
		wheel.color = wheel_color
		var wheel_points := PackedVector2Array()
		for point_index in range(10):
			var angle := TAU * float(point_index) / 10.0
			wheel_points.append(Vector2(cos(angle), sin(angle)) * 7.0)
		wheel.polygon = wheel_points
		wheel.position = Vector2(-36 + index * 18, 16)
		add_child(wheel)


func _apply_temporary_art() -> void:
	_dim_polygon(get_node_or_null("Hull") as Polygon2D)
	_dim_polygon(get_node_or_null("Turret") as Polygon2D)
	_dim_polygon(get_node_or_null("Gun") as Polygon2D)
	var body_texture := ENEMY_LIGHT_BODY
	if armor_health >= 560.0:
		body_texture = ENEMY_HEAVY_BODY
	elif armor_health >= 360.0:
		body_texture = ENEMY_MEDIUM_BODY
	var body_sprite := _ensure_sprite(self, "TempEnemyBodySprite", body_texture, 10)
	body_sprite.position = Vector2(4.0, 7.0)
	var turret_sprite := _ensure_sprite(self, "TempEnemyTurretSprite", ENEMY_TURRET, 12)
	turret_sprite.position = Vector2(6.0, -20.0)
	for index in range(5):
		var wheel_node := get_node_or_null("Wheel_%d" % index) as Node2D
		_dim_polygon(wheel_node as Polygon2D)
		if wheel_node != null:
			var wheel_sprite := _ensure_sprite(wheel_node, "TempEnemyWheelSprite", ENEMY_WHEEL, 12)
			wheel_sprite.position = Vector2.ZERO


func _ensure_sprite(parent: Node, sprite_name: String, texture: Texture2D, z: int) -> Sprite2D:
	var sprite := parent.get_node_or_null(sprite_name) as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = sprite_name
		parent.add_child(sprite)
	sprite.texture = texture
	sprite.z_index = z
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite


func _dim_polygon(polygon: Polygon2D) -> void:
	if polygon == null:
		return
	var color := polygon.color
	color.a = minf(color.a, 0.18)
	polygon.color = color


func _draw() -> void:
	if draw_health_bar:
		var ratio := clampf(health / maxf(armor_health, 0.001), 0.0, 1.0)
		draw_rect(Rect2(Vector2(-52, -48), Vector2(104, 4)), Color(0.03, 0.02, 0.02, 0.82))
		draw_rect(Rect2(Vector2(-52, -48), Vector2(104 * ratio, 4)), Color(0.78, 0.18, 0.12, 0.92))
	if _muzzle_flash_time > 0.0:
		var alpha := _muzzle_flash_time / 0.1
		draw_circle(Vector2(80 * _facing_direction, -28), 8.0 * alpha, Color(1.0, 0.55, 0.14, alpha))
