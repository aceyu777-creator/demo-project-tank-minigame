class_name DestructibleTerrain2D
extends StaticBody2D

@export var collision_polygon_path: NodePath = NodePath("HillCollision")
@export var visual_polygon_path: NodePath = NodePath("GroundVisual")
@export var top_line_path: NodePath = NodePath("FlatFloorTopLine")
@export var crater_radius: float = 80.0
@export var crater_depth_scale: float = 0.018
@export var max_crater_depth: float = 42.0
@export var min_vertex_spacing: float = 32.0
@export var terrain_particle_color: Color = Color(0.24, 0.2, 0.15, 1.0)

var _top_points: PackedVector2Array = PackedVector2Array()
var _bottom_y: float = 620.0
var _particles: Array[Dictionary] = []

@onready var collision_polygon: CollisionPolygon2D = get_node_or_null(collision_polygon_path) as CollisionPolygon2D
@onready var visual_polygon: Polygon2D = get_node_or_null(visual_polygon_path) as Polygon2D
@onready var top_line: Line2D = get_node_or_null(top_line_path) as Line2D


func _ready() -> void:
	if collision_polygon == null:
		return
	var polygon := collision_polygon.polygon
	if polygon.size() < 4:
		return
	_bottom_y = polygon[polygon.size() - 1].y
	for point in polygon:
		if point.y < _bottom_y - 1.0:
			_top_points.append(point)
	_rebuild_polygon()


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
		particle["velocity"] = velocity + Vector2.DOWN * 520.0 * delta
		_particles[index] = particle
	queue_redraw()


func apply_projectile_hit(damage: float, impulse: Vector2, hit_position: Vector2, _projectile_kind: int) -> void:
	var local_hit := to_local(hit_position)
	_insert_crater_edge_vertices(local_hit.x)
	var radius: float = crater_radius * clampf(damage / 100.0, 0.7, 1.8)
	var depth: float = minf(damage * crater_depth_scale, max_crater_depth)
	for index in range(_top_points.size()):
		var point := _top_points[index]
		var distance: float = absf(point.x - local_hit.x)
		if distance > radius:
			continue
		var ratio: float = 1.0 - distance / radius
		point.y += depth * sin(ratio * PI * 0.5)
		point.y = minf(point.y, _bottom_y - 24.0)
		_top_points[index] = point
	_rebuild_polygon()
	_spawn_dirt(hit_position, impulse.normalized(), maxi(roundi(damage / 18.0), 4))


func _insert_crater_edge_vertices(center_x: float) -> void:
	var x_values := [center_x - crater_radius, center_x, center_x + crater_radius]
	for x_value in x_values:
		_insert_vertex_at_x(float(x_value))


func _insert_vertex_at_x(x_value: float) -> void:
	if _top_points.size() < 2:
		return
	for index in range(_top_points.size() - 1):
		var a := _top_points[index]
		var b := _top_points[index + 1]
		if absf(a.x - x_value) < min_vertex_spacing or absf(b.x - x_value) < min_vertex_spacing:
			return
		if x_value > minf(a.x, b.x) and x_value < maxf(a.x, b.x):
			var ratio: float = (x_value - a.x) / (b.x - a.x)
			_top_points.insert(index + 1, a.lerp(b, ratio))
			return


func _rebuild_polygon() -> void:
	if _top_points.size() < 2:
		return
	var polygon := PackedVector2Array()
	for point in _top_points:
		polygon.append(point)
	polygon.append(Vector2(_top_points[_top_points.size() - 1].x, _bottom_y))
	polygon.append(Vector2(_top_points[0].x, _bottom_y))
	if collision_polygon != null:
		collision_polygon.polygon = polygon
	if visual_polygon != null:
		visual_polygon.polygon = polygon
	if top_line != null:
		top_line.points = _top_points


func _spawn_dirt(hit_position: Vector2, direction: Vector2, count: int) -> void:
	for _index in range(count):
		_particles.append({
			"position": hit_position,
			"velocity": direction * randf_range(35.0, 150.0) + Vector2(randf_range(-90.0, 90.0), randf_range(-180.0, -40.0)),
			"age": 0.0,
			"lifetime": randf_range(0.35, 0.8),
			"size": randf_range(2.0, 5.0)
		})


func _draw() -> void:
	for particle in _particles:
		var age: float = float(particle["age"])
		var lifetime: float = maxf(float(particle["lifetime"]), 0.001)
		var color := terrain_particle_color
		color.a *= 1.0 - clampf(age / lifetime, 0.0, 1.0)
		var particle_position: Vector2 = particle["position"] as Vector2
		draw_circle(to_local(particle_position), float(particle["size"]), color)
