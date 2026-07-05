class_name DestructibleBlock2D
extends RigidBody2D

@export var max_health: float = 100.0
@export var damage_multiplier: float = 1.0
@export var destroy_particle_count: int = 10
@export var particle_color: Color = Color(0.45, 0.43, 0.38, 1.0)
@export var impact_impulse_response: float = 1.0

var health: float = 100.0
var _particles: Array[Dictionary] = []
var _destroyed: bool = false


func _ready() -> void:
	health = max_health


func _physics_process(delta: float) -> void:
	for index in range(_particles.size() - 1, -1, -1):
		var particle: Dictionary = _particles[index]
		particle["age"] = float(particle["age"]) + delta
		if float(particle["age"]) >= float(particle["lifetime"]):
			_particles.remove_at(index)
			continue
		var position: Vector2 = particle["position"] as Vector2
		var velocity: Vector2 = particle["velocity"] as Vector2
		particle["position"] = position + velocity * delta
		particle["velocity"] = velocity + Vector2.DOWN * 420.0 * delta
		_particles[index] = particle
	queue_redraw()


func apply_projectile_hit(damage: float, impulse: Vector2, hit_position: Vector2, _projectile_kind: int) -> void:
	if _destroyed:
		return
	health -= damage * damage_multiplier
	apply_impulse(impulse * impact_impulse_response, hit_position - global_position)
	_spawn_chip_particles(hit_position, impulse.normalized(), mini(destroy_particle_count, 5))
	if health <= 0.0:
		_break_apart(hit_position, impulse.normalized())


func _break_apart(hit_position: Vector2, direction: Vector2) -> void:
	_destroyed = true
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.queue_free()
	for child in get_children():
		if child is CanvasItem:
			child.visible = false
	_spawn_chip_particles(hit_position, direction, destroy_particle_count)
	await get_tree().create_timer(0.8).timeout
	queue_free()


func _spawn_chip_particles(hit_position: Vector2, direction: Vector2, count: int) -> void:
	for _index in range(count):
		var tangent := Vector2(-direction.y, direction.x)
		_particles.append({
			"position": hit_position,
			"velocity": direction * randf_range(65.0, 160.0) + tangent * randf_range(-80.0, 80.0) + Vector2.UP * randf_range(20.0, 110.0),
			"age": 0.0,
			"lifetime": randf_range(0.35, 0.75),
			"size": randf_range(1.6, 4.0)
		})


func _draw() -> void:
	for particle in _particles:
		var age: float = float(particle["age"])
		var lifetime: float = maxf(float(particle["lifetime"]), 0.001)
		var color := particle_color
		color.a *= 1.0 - clampf(age / lifetime, 0.0, 1.0)
		var particle_position: Vector2 = particle["position"] as Vector2
		draw_circle(to_local(particle_position), float(particle["size"]), color)
