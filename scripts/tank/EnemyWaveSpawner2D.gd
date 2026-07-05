class_name EnemyWaveSpawner2D
extends Node2D

const EnemyTankScript := preload("res://scripts/tank/EnemyTank2D.gd")

@export var enemy_count: int = 20
@export var start_position: Vector2 = Vector2(-2100.0, 256.0)
@export var spacing: float = 150.0
@export var same_height_y: float = 256.0
@export var target_path: NodePath = NodePath("../TankChassis2D")


func _ready() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var target_node := get_node_or_null(target_path)
	for index in range(enemy_count):
		var tier := index % 3
		var enemy := EnemyTank2D.new()
		enemy.name = "EnemyTank_%02d" % (index + 1)
		enemy.position = Vector2(start_position.x - spacing * index, same_height_y)
		enemy.mass = [18400.0, 38000.0, 69800.0][tier]
		enemy.gravity_scale = 1.25
		enemy.linear_damp = [0.018, 0.016, 0.014][tier]
		enemy.angular_damp = [3.2, 4.0, 5.0][tier]
		enemy.drive_force = [1500000.0, 2600000.0, 4200000.0][tier]
		enemy.max_speed = [105.0, 92.0, 78.0][tier]
		enemy.fire_cooldown = [1.7, 2.15, 2.65][tier]
		enemy.projectile_mass = [24.0, 40.0, 64.0][tier]
		enemy.projectile_speed = [820.0, 765.0, 710.0][tier]
		enemy.armor_health = [310.0, 460.0, 620.0][tier]
		enemy.armor_thickness = [52.0, 74.0, 96.0][tier]
		enemy.hull_color = Color(0.34 - float(tier) * 0.04, 0.18, 0.15, 1.0)
		enemy.turret_color = Color(0.48 - float(tier) * 0.06, 0.22, 0.17, 1.0)
		add_child(enemy)
		if target_node != null:
			enemy.target_path = enemy.get_path_to(target_node)
