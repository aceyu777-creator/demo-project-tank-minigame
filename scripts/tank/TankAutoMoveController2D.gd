class_name TankAutoMoveController2D
extends Node

## Lightweight auto-driver for battlefield tanks.

@export var chassis_path: NodePath = NodePath("..")
@export var enable_auto_move: bool = true
@export var target_speed: float = 110.0
@export var throttle_gain: float = 0.018
@export var slope_boost: float = 0.25
@export var brake_when_too_fast: bool = true
@export var speed_tolerance: float = 8.0

@onready var chassis: TankChassis2D = get_node_or_null(chassis_path)


func _physics_process(_delta: float) -> void:
	if chassis == null:
		return

	if not enable_auto_move:
		return

	var current_speed := chassis.get_current_speed()
	var error := target_speed - current_speed
	var throttle := clampf(error * throttle_gain, -1.0, 1.0)

	# On slopes or partial contact, keep a little extra power so the tank does
	# not stall halfway over small terrain ridges.
	if target_speed > 0.0 and chassis.get_grounded_ratio() > 0.0 and current_speed < target_speed:
		throttle = clampf(throttle + slope_boost * (1.0 - chassis.get_grounded_ratio() * 0.35), -1.0, 1.0)

	chassis.set_throttle(throttle)

	if brake_when_too_fast and error < -speed_tolerance:
		chassis.set_brake(clampf(absf(error) / maxf(absf(target_speed), 1.0), 0.0, 1.0))
	else:
		chassis.set_brake(0.0)
