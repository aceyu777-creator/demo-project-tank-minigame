class_name TankChassisConfig
extends Resource

## Reusable physical setup for a 2D tracked tank chassis.

@export var mass: float = 900.0
@export var gravity_scale: float = 1.35
@export var suspension_length: float = 22.0
@export var default_spring_strength: float = 26000.0
@export var default_damping: float = 4200.0
@export var max_angular_velocity: float = 2.2
@export var stabilization_strength: float = 95000.0
@export var air_rotation_damping: float = 0.94
@export var side_friction: float = 0.18
@export var wheel_count: int = 5
@export var wheel_spacing: float = 24.0
@export var wheel_start_offset: Vector2 = Vector2(-48.0, 18.0)
@export var chassis_size: Vector2 = Vector2(132.0, 34.0)
@export var track_visual_enabled: bool = true
@export var debug_draw_enabled: bool = false
