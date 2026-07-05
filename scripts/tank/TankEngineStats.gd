class_name TankEngineStats
extends Resource

## Engine data shared by tank chassis instances.
## Values are tuned for pixel-scale 2D side-view tanks, not real vehicles.

@export var engine_power: float = 52000.0
@export var max_speed: float = 170.0
@export var acceleration: float = 1.0
@export var brake_force: float = 85000.0
@export var reverse_power: float = 0.55
@export var engine_response: float = 7.0
@export var idle_power: float = 0.08
@export var torque_curve: Curve


func get_power_at_speed(speed_ratio: float) -> float:
	var ratio := clampf(speed_ratio, 0.0, 1.0)
	var curve_value := 1.0

	if torque_curve != null:
		curve_value = maxf(0.0, torque_curve.sample_baked(ratio))
	else:
		# Strong launch, then smoothly fades near top speed.
		curve_value = 1.0 - smoothstep(0.72, 1.0, ratio)

	return engine_power * curve_value


func get_direction_power_scale(throttle: float) -> float:
	if throttle < 0.0:
		return reverse_power
	return 1.0
