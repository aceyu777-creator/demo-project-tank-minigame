class_name TankTurret2D
extends Node2D

const MAIN_CANNON_TEXTURES: Array[Texture2D] = [
	preload("res://assets/tank/player/main_cannon.png"),
	preload("res://assets/tank/player/main_cannon_long_art.png"),
	preload("res://assets/tank/player/main_cannon_siege_art.png")
]

const MAIN_CANNON_PRESETS = [
	{"name": "Standard Main Cannon", "weapon_mass_kg": 1800.0, "length": 1.0, "damage": 1.0, "recoil": 1.0, "mass": 1.0, "speed": 1.0, "cooldown": 1.0, "kickback": 1.0, "flash": 1.0, "lifetime": 1.0, "projectile_gravity": 1520.0},
	{"name": "Long Main Cannon", "weapon_mass_kg": 3200.0, "length": 1.0, "damage": 3.0, "recoil": 3.0, "mass": 2.0, "speed": 2.0, "cooldown": 1.25, "kickback": 3.0, "flash": 2.1, "flash_style": 1, "flash_duration": 0.12, "lifetime": 1.25, "muzzle_offset": Vector2(20.0, 0.0), "muzzle_smoke": 5, "muzzle_smoke_duration": 1.0, "muzzle_smoke_rate": 9.0},
	{"name": "Siege Main Cannon", "weapon_mass_kg": 7800.0, "length": 1.0, "damage": 10.0, "recoil": 10.0, "mass": 5.0, "speed": 5.0, "cooldown": 1.65, "kickback": 3.0, "flash": 3.5, "flash_style": 2, "flash_duration": 0.2, "lifetime": 1.6, "mount_offset": Vector2(0.0, 6.0), "muzzle_offset": Vector2(30.0, 0.0), "projectile_scale": 2.0, "pierce_count": 4, "projectile_gravity": 0.0, "projectile_drag": 0.0, "muzzle_smoke": 28, "muzzle_smoke_duration": 3.0, "muzzle_smoke_rate": 38.0}
]

const SECONDARY_PRESETS = [
	{"name": "Light Rocket", "mass": 9.0, "speed": 720.0, "cooldown": 1.25, "gas": 0.06, "kickback": 1.0, "flash": 6.0, "lifetime": 2.4},
	{"name": "Standard Missile", "mass": 18.0, "speed": 520.0, "cooldown": 2.4, "gas": 0.08, "kickback": 1.4, "flash": 8.0, "lifetime": 3.0},
	{"name": "Heavy Missile", "mass": 36.0, "speed": 430.0, "cooldown": 3.4, "gas": 0.12, "kickback": 2.0, "flash": 11.0, "lifetime": 3.6}
]

const MACHINE_GUN_PRESETS = [
	{"name": "Light MG", "mass": 0.12, "speed": 2790.0, "cooldown": 0.075, "gas": 0.55, "kickback": 0.55, "flash": 2.4, "heat_multiplier": 0.72, "lifetime": 0.72},
	{"name": "Medium MG", "mass": 0.22, "speed": 2640.0, "cooldown": 0.09, "gas": 0.65, "kickback": 0.8, "flash": 3.0, "heat_multiplier": 0.85, "lifetime": 0.82},
	{"name": "Heavy MG", "mass": 0.42, "speed": 2460.0, "cooldown": 0.12, "gas": 0.78, "kickback": 1.15, "flash": 3.8, "heat_multiplier": 1.0, "lifetime": 0.95}
]

@export var chassis_path: NodePath = NodePath("..")
@export var chassis_body_visual_path: NodePath = NodePath("../BodyVisual")
@export var turret_visual_path: NodePath = NodePath("TurretVisual")
@export var main_pivot_path: NodePath = NodePath("TurretVisual/MainCannonPivot")
@export var machine_pivot_path: NodePath = NodePath("TurretVisual/MachineGunPivot")
@export var main_barrel_path: NodePath = NodePath("TurretVisual/MainCannonPivot/MainBarrel")
@export var machine_barrel_path: NodePath = NodePath("TurretVisual/MachineGunPivot/MachineGun")
@export var secondary_barrel_path: NodePath = NodePath("TurretVisual/SecondaryLauncher")
@export var main_muzzle_path: NodePath = NodePath("TurretVisual/MainCannonPivot/MainBarrel/MainMuzzle")
@export var machine_muzzle_path: NodePath = NodePath("TurretVisual/MachineGunPivot/MachineGun/MachineMuzzle")
@export var secondary_muzzle_path: NodePath = NodePath("TurretVisual/SecondaryLauncher/SecondaryMuzzle")

@export var main_cannon_cooldown: float = 1.45
@export var machine_gun_cooldown: float = 0.08
@export var secondary_cooldown: float = 2.4

## Recoil uses momentum conservation:
## projectile momentum = projectile_mass * muzzle_speed.
## gas_multiplier approximates propellant gas adding extra rearward impulse.
@export var main_projectile_mass: float = 85.0
@export var machine_projectile_mass: float = 0.35
@export var missile_projectile_mass: float = 18.0
@export var main_recoil_gas_multiplier: float = 1.28
@export var machine_recoil_gas_multiplier: float = 1.05
@export var secondary_recoil_gas_multiplier: float = 0.08
@export var recoil_momentum_scale: float = 1.0
@export var recoil_game_unit_scale: float = 6.0
@export_range(0.0, 0.98, 0.01) var barrel_recoil_absorption: float = 0.72
@export_range(0.0, 0.95, 0.01) var turret_mount_absorption: float = 0.16
@export_range(0.0, 1.0, 0.01) var chassis_recoil_transfer_ratio: float = 0.12
@export_range(0.0, 1.0, 0.01) var chassis_recoil_vertical_transfer_ratio: float = 0.0
@export var chassis_recoil_horizontal_multiplier: float = 8.0
@export var main_chassis_recoil_multiplier: float = 4.0
@export var recoil_transfer_time: float = 0.08
@export var turret_recoil_shake_scale: float = 0.018

@export var main_projectile_speed: float = 1450.0
@export var machine_projectile_speed: float = 1120.0
@export var missile_projectile_speed: float = 520.0
@export var main_mass_scale: float = 1.0
@export var main_speed_scale: float = 1.0
@export var machine_mass_scale: float = 1.0
@export var machine_speed_scale: float = 1.0
@export var secondary_mass_scale: float = 1.0
@export var secondary_speed_scale: float = 1.0

@export var main_barrel_kickback: float = 13.0
@export var machine_barrel_kickback: float = 1.6
@export var machine_fire_rate_multiplier: float = 1.0
@export var machine_chassis_shake_multiplier: float = 0.9
@export var machine_spread_degrees: float = 5.4
@export var secondary_kickback: float = 4.0
@export var recoil_return_speed: float = 18.0
@export var main_aim_angle_limit: float = 0.35
@export var main_aim_up_limit_degrees: float = 15.0
@export var main_aim_down_limit_degrees: float = 5.0
@export var machine_aim_angle_limit: float = 0.48
@export var machine_fixed_angle: float = -0.22
@export var secondary_fixed_angle: float = -0.18
@export var manual_aim_speed: float = 1.35
@export var follow_mouse: bool = false
@export var vertical_stabilizer_enabled: bool = false
@export_range(0.0, 1.0, 0.01) var vertical_stabilizer_strength: float = 0.92
@export var vertical_stabilizer_response: float = 18.0
@export_group("Manual Functional Positions")
@export var turret_mount_position_offset: Vector2 = Vector2.ZERO:
	set(value):
		turret_mount_position_offset = value
		if is_inside_tree():
			_update_turret_recoil_shake(0.0)
@export var main_cannon_mount_offset: Vector2 = Vector2(10.0, 0.0):
	set(value):
		main_cannon_mount_offset = value
		if is_inside_tree():
			apply_manual_mount_offsets()
@export var main_muzzle_offset: Vector2 = Vector2.ZERO:
	set(value):
		main_muzzle_offset = value
		if is_inside_tree():
			apply_manual_mount_offsets()
@export_group("")
@export_group("Turret Down Press")
@export var turret_down_press_enabled: bool = true
@export var turret_down_press_offset: float = 44.0
@export var turret_down_press_response: float = 14.0
@export var turret_down_press_tilt: float = 0.035
@export var turret_lift_offset: float = 20.0
@export var turret_lift_tilt: float = -0.025
@export_group("")
@export var secondary_launcher_enabled: bool = true
@export var secondary_salvo_count: int = 8
@export var secondary_salvo_interval: float = 0.16
@export_group("Machine Gun Heat")
@export var machine_heat_capacity: float = 100.0
@export var machine_cool_rate: float = 18.0
@export var machine_forced_cool_rate: float = 36.0
@export var machine_heat_energy_scale: float = 0.000011
@export_range(0.0, 1.0, 0.01) var machine_resume_heat_ratio: float = 0.35
@export var draw_machine_heat_bar: bool = false
@export var draw_machine_muzzle_heat: bool = true
@export_group("Body Mounted Machine Gun")
@export var body_mounted_machine_gun_enabled: bool = true
@export var machine_body_mount_position: Vector2 = Vector2(40.0, -1.0)
@export var machine_body_mount_rotation_degrees: float = 0.0
@export_group("")

var _main_cooldown_left: float = 0.0
var _machine_cooldown_left: float = 0.0
var _secondary_cooldown_left: float = 0.0
var _secondary_salvo_remaining: int = 0
var _secondary_salvo_interval_left: float = 0.0
var _main_recoil_offset: float = 0.0
var _machine_recoil_offset: float = 0.0
var _secondary_recoil_offset: float = 0.0
var _main_recoil_return_speed: float = 18.0
var _main_cannon_index: int = 0
var _muzzle_flash_time: float = 0.0
var _muzzle_flash_duration: float = 0.08
var _muzzle_flash_position: Vector2 = Vector2.ZERO
var _muzzle_flash_direction: Vector2 = Vector2.RIGHT
var _muzzle_flash_size: float = 0.0
var _muzzle_flash_color: Color = Color(1.0, 0.68, 0.22, 1.0)
var _muzzle_flash_style: int = 0
var _manual_aim_input: float = 0.0
var _manual_aim_angle: float = 0.0
var _stabilized_hold_global_angle: float = 0.0
var _machine_heat: float = 0.0
var _machine_forced_cooling: bool = false
var _last_weapon_label: String = ""
var _last_weapon_label_time: float = 0.0
var _turret_recoil_shake_time: float = 0.0
var _turret_recoil_shake_amount: float = 0.0
var _turret_recoil_visual_direction: Vector2 = Vector2.LEFT
var _turret_visual_base_position: Vector2 = Vector2.ZERO
var _main_pivot_base_position: Vector2 = Vector2.ZERO
var _main_barrel_base_scale: Vector2 = Vector2.ONE
var _main_muzzle_base_position: Vector2 = Vector2.ZERO
var _engine_visual_shake_offset: Vector2 = Vector2.ZERO
var _engine_visual_shake_rotation: float = 0.0
var _landing_visual_offset: Vector2 = Vector2.ZERO
var _landing_visual_rotation: float = 0.0
var _landing_main_barrel_offset_y: float = 0.0
var _turret_down_press_input: float = 0.0
var _turret_down_press_amount: float = 0.0
var _facing_direction: float = 1.0
var _muzzle_smoke_particles: Array[Dictionary] = []
var _muzzle_smoke_jet_time: float = 0.0
var _muzzle_smoke_jet_rate: float = 0.0
var _muzzle_smoke_jet_accumulator: float = 0.0
var _muzzle_smoke_noise_seed: float = 0.0
var _muzzle_smoke_source: Node2D

@onready var chassis: RigidBody2D = get_node_or_null(chassis_path) as RigidBody2D
@onready var chassis_body_visual: Node2D = get_node_or_null(chassis_body_visual_path) as Node2D
@onready var turret_visual: Node2D = get_node_or_null(turret_visual_path) as Node2D
@onready var main_pivot: Node2D = get_node_or_null(main_pivot_path) as Node2D
@onready var machine_pivot: Node2D = get_node_or_null(machine_pivot_path) as Node2D
@onready var main_barrel: Node2D = get_node_or_null(main_barrel_path) as Node2D
@onready var machine_barrel: Node2D = get_node_or_null(machine_barrel_path) as Node2D
@onready var secondary_barrel: Node2D = get_node_or_null(secondary_barrel_path) as Node2D
@onready var main_muzzle: Node2D = get_node_or_null(main_muzzle_path) as Node2D
@onready var machine_muzzle: Node2D = get_node_or_null(machine_muzzle_path) as Node2D
@onready var secondary_muzzle: Node2D = get_node_or_null(secondary_muzzle_path) as Node2D


func _ready() -> void:
	if turret_visual != null:
		_turret_visual_base_position = turret_visual.position
	if main_pivot != null:
		_main_pivot_base_position = main_pivot.position
	if main_barrel != null:
		_main_barrel_base_scale = main_barrel.scale
	if main_muzzle != null:
		_main_muzzle_base_position = main_muzzle.position
	apply_manual_mount_offsets()
	_apply_main_cannon_visual_state()
	_apply_main_cannon_weight_to_chassis()


func _physics_process(delta: float) -> void:
	_main_cooldown_left = maxf(_main_cooldown_left - delta, 0.0)
	_machine_cooldown_left = maxf(_machine_cooldown_left - delta, 0.0)
	_secondary_cooldown_left = maxf(_secondary_cooldown_left - delta, 0.0)
	_secondary_salvo_interval_left = maxf(_secondary_salvo_interval_left - delta, 0.0)
	_sync_facing_from_chassis()
	_update_machine_heat(delta)

	_main_recoil_offset = move_toward(_main_recoil_offset, 0.0, _main_recoil_return_speed * delta)
	_machine_recoil_offset = move_toward(_machine_recoil_offset, 0.0, recoil_return_speed * delta)
	_secondary_recoil_offset = move_toward(_secondary_recoil_offset, 0.0, recoil_return_speed * delta)
	_update_turret_down_press(delta)
	_update_turret_recoil_shake(delta)
	if follow_mouse:
		_aim_at(get_global_mouse_position())
	else:
		_apply_manual_aim(delta)
	_clamp_main_pivot_to_limits()
	_update_body_mounted_machine_gun()
	_muzzle_flash_time = maxf(_muzzle_flash_time - delta, 0.0)
	_last_weapon_label_time = maxf(_last_weapon_label_time - delta, 0.0)
	_update_muzzle_smoke(delta)
	_update_barrel_offsets()
	queue_redraw()


func fire_main_cannon() -> bool:
	return fire_main_cannon_variant(_main_cannon_index)


func fire_main_cannon_variant(variant_index: int) -> bool:
	if _main_cooldown_left > 0.0:
		return false
	var preset: Dictionary = _get_preset(MAIN_CANNON_PRESETS, variant_index)
	var mass_value: float = main_projectile_mass * float(preset.get("mass", 1.0))
	var speed: float = main_projectile_speed * float(preset.get("speed", 1.0))
	var damage_scale: float = float(preset.get("damage", 1.0))
	var recoil_scale: float = float(preset.get("recoil", 1.0))
	mass_value *= maxf(main_mass_scale, 0.01)
	speed *= maxf(main_speed_scale, 0.01)
	_main_cooldown_left = main_cannon_cooldown * float(preset.get("cooldown", 1.0))
	var momentum: float = mass_value * speed * main_recoil_gas_multiplier * recoil_scale
	_main_recoil_offset = _calculate_barrel_recoil_offset(momentum, main_barrel_kickback * float(preset.get("kickback", 1.0)))
	_main_recoil_return_speed = _main_recoil_offset / maxf(_main_cooldown_left, 0.001)
	_spawn_projectile(TankProjectile2D.ProjectileKind.SHELL, main_muzzle, speed, 2.1 * float(preset.get("lifetime", 1.0)), mass_value, null, damage_scale, 0.0, float(preset.get("projectile_scale", 1.0)), int(preset.get("pierce_count", 0)), float(preset.get("projectile_gravity", -1.0)), float(preset.get("projectile_drag", -1.0)))
	_apply_recoil(main_muzzle, mass_value, speed, main_recoil_gas_multiplier * recoil_scale, main_chassis_recoil_multiplier)
	_start_muzzle_smoke_jet(main_muzzle, int(preset.get("muzzle_smoke", 0)), float(preset.get("muzzle_smoke_duration", 0.0)), float(preset.get("muzzle_smoke_rate", 0.0)))
	_show_muzzle_flash(main_muzzle, 13.0 * float(preset.get("flash", 1.0)), Color(1.0, 0.58, 0.16, 1.0), int(preset.get("flash_style", 0)), float(preset.get("flash_duration", 0.08)))
	_show_weapon_label(String(preset.get("name", "Main Cannon")))
	return true


func fire_machine_gun() -> bool:
	return fire_machine_gun_variant(1)


func fire_machine_gun_variant(variant_index: int) -> bool:
	if _machine_forced_cooling:
		return false
	if _machine_cooldown_left > 0.0:
		return false
	var preset: Dictionary = _get_preset(MACHINE_GUN_PRESETS, variant_index)
	var mass_value: float = float(preset.get("mass", machine_projectile_mass))
	var speed: float = float(preset.get("speed", machine_projectile_speed))
	mass_value *= maxf(machine_mass_scale, 0.01)
	speed *= maxf(machine_speed_scale, 0.01)
	_machine_cooldown_left = float(preset.get("cooldown", machine_gun_cooldown)) / maxf(machine_fire_rate_multiplier, 0.01)
	_machine_recoil_offset = float(preset.get("kickback", machine_barrel_kickback))
	_spawn_projectile(TankProjectile2D.ProjectileKind.BULLET, machine_muzzle, speed, float(preset.get("lifetime", 0.85)), mass_value, null, 1.0, deg_to_rad(machine_spread_degrees))
	_apply_recoil(machine_muzzle, mass_value, speed, float(preset.get("gas", machine_recoil_gas_multiplier)), machine_chassis_shake_multiplier)
	_add_machine_heat(_calculate_machine_heat(mass_value, speed, float(preset.get("heat_multiplier", 1.0))))
	_show_muzzle_flash(machine_muzzle, float(preset.get("flash", 4.0)), Color(1.0, 0.18, 0.04, 1.0))
	_show_weapon_label(String(preset.get("name", "Machine Gun")))
	return true


func fire_secondary_launcher() -> bool:
	return fire_secondary_launcher_variant(1)


func fire_secondary_launcher_variant(variant_index: int) -> bool:
	if not secondary_launcher_enabled:
		return false
	if _secondary_salvo_remaining <= 0:
		if _secondary_cooldown_left > 0.0:
			return false
		_secondary_salvo_remaining = maxi(secondary_salvo_count, 1)
	if _secondary_salvo_interval_left > 0.0:
		return false
	var preset: Dictionary = _get_preset(SECONDARY_PRESETS, variant_index)
	var mass_value: float = float(preset.get("mass", missile_projectile_mass))
	var speed: float = float(preset.get("speed", missile_projectile_speed))
	mass_value *= maxf(secondary_mass_scale, 0.01)
	speed *= maxf(secondary_speed_scale, 0.01)
	_secondary_salvo_remaining -= 1
	_secondary_salvo_interval_left = secondary_salvo_interval
	if _secondary_salvo_remaining <= 0:
		_secondary_cooldown_left = float(preset.get("cooldown", secondary_cooldown))
	_secondary_recoil_offset = float(preset.get("kickback", secondary_kickback))
	_spawn_projectile(TankProjectile2D.ProjectileKind.MISSILE, secondary_muzzle, speed, float(preset.get("lifetime", 3.0)), mass_value, _find_nearest_enemy())
	_apply_recoil(secondary_muzzle, mass_value, speed, float(preset.get("gas", secondary_recoil_gas_multiplier)))
	_show_muzzle_flash(secondary_muzzle, float(preset.get("flash", 8.0)), Color(1.0, 0.4, 0.18, 1.0))
	_show_weapon_label(String(preset.get("name", "Secondary Launcher")))
	return true


func set_facing_direction(direction: float) -> void:
	if direction == 0.0 or turret_visual == null:
		return
	_facing_direction = signf(direction)
	turret_visual.scale.x = absf(turret_visual.scale.x) * _facing_direction


func set_aim_input(value: float) -> void:
	_manual_aim_input = clampf(value, -1.0, 1.0)


func set_turret_down_press(value: float) -> void:
	_turret_down_press_input = clampf(value, -1.0, 1.0)


func set_main_cannon_index(index: int) -> void:
	_main_cannon_index = mini(maxi(index, 0), MAIN_CANNON_PRESETS.size() - 1)
	apply_manual_mount_offsets()
	_apply_main_cannon_weight_to_chassis()
	var preset: Dictionary = _get_preset(MAIN_CANNON_PRESETS, _main_cannon_index)
	_show_weapon_label("%d: %s" % [_main_cannon_index + 1, String(preset.get("name", "Main Cannon"))])


func get_main_cannon_index() -> int:
	return _main_cannon_index


func get_current_main_cannon_mass_kg() -> float:
	var preset: Dictionary = _get_preset(MAIN_CANNON_PRESETS, _main_cannon_index)
	return float(preset.get("weapon_mass_kg", 0.0))


func refresh_current_main_cannon_weight() -> void:
	_apply_main_cannon_weight_to_chassis()


func _apply_main_cannon_weight_to_chassis() -> void:
	if chassis == null:
		return
	var weapon_mass_kg: float = get_current_main_cannon_mass_kg()
	if chassis.has_method("set_weapon_equipment_mass_kg"):
		chassis.call("set_weapon_equipment_mass_kg", weapon_mass_kg)


func set_main_stabilizer_enabled(enabled: bool) -> void:
	vertical_stabilizer_enabled = enabled
	if main_pivot != null:
		_stabilized_hold_global_angle = main_pivot.global_rotation
	_show_weapon_label("Main Stabilizer ON" if enabled else "Main Stabilizer OFF")


func toggle_main_stabilizer() -> void:
	set_main_stabilizer_enabled(not vertical_stabilizer_enabled)


func is_main_stabilizer_enabled() -> bool:
	return vertical_stabilizer_enabled


func recapture_manual_mount_bases() -> void:
	if turret_visual != null:
		_turret_visual_base_position = turret_visual.position - turret_mount_position_offset
	if main_pivot != null:
		_main_pivot_base_position = main_pivot.position - main_cannon_mount_offset - _get_main_cannon_mount_offset()
	if main_muzzle != null:
		_main_muzzle_base_position = main_muzzle.position - main_muzzle_offset - _get_main_cannon_muzzle_offset()


func apply_manual_mount_offsets() -> void:
	if main_pivot != null:
		main_pivot.position = _main_pivot_base_position + main_cannon_mount_offset + _get_main_cannon_mount_offset()
	if main_muzzle != null:
		main_muzzle.position = _main_muzzle_base_position + main_muzzle_offset + _get_main_cannon_muzzle_offset()
	_apply_main_cannon_visual_state()


func _apply_main_cannon_visual_state() -> void:
	if main_barrel == null:
		return
	var preset: Dictionary = _get_preset(MAIN_CANNON_PRESETS, _main_cannon_index)
	var length_scale: float = maxf(float(preset.get("length", 1.0)), 0.05)
	main_barrel.scale = Vector2(_main_barrel_base_scale.x * length_scale, _main_barrel_base_scale.y)
	var main_sprite := main_barrel.get_node_or_null("TempMainCannonSprite") as Sprite2D
	if main_sprite != null:
		main_sprite.texture = _get_main_cannon_texture(_main_cannon_index)
		main_sprite.visible = true


func _get_main_cannon_texture(index: int) -> Texture2D:
	var texture_index: int = mini(maxi(index, 0), MAIN_CANNON_TEXTURES.size() - 1)
	return MAIN_CANNON_TEXTURES[texture_index]


func _get_main_cannon_mount_offset() -> Vector2:
	var preset: Dictionary = _get_preset(MAIN_CANNON_PRESETS, _main_cannon_index)
	var offset_value = preset.get("mount_offset", Vector2.ZERO)
	if offset_value is Vector2:
		return offset_value
	return Vector2.ZERO


func _get_main_cannon_muzzle_offset() -> Vector2:
	var preset: Dictionary = _get_preset(MAIN_CANNON_PRESETS, _main_cannon_index)
	var offset_value = preset.get("muzzle_offset", Vector2.ZERO)
	if offset_value is Vector2:
		return offset_value
	return Vector2.ZERO


func set_engine_visual_shake(offset: Vector2, rotation_value: float) -> void:
	_engine_visual_shake_offset = offset
	_engine_visual_shake_rotation = rotation_value


func set_landing_visual_impact(offset: Vector2, main_barrel_y: float, rotation_value: float = 0.0) -> void:
	_landing_visual_offset = offset
	_landing_main_barrel_offset_y = main_barrel_y
	_landing_visual_rotation = rotation_value


func get_machine_heat_ratio() -> float:
	return clampf(_machine_heat / maxf(machine_heat_capacity, 0.001), 0.0, 1.0)


func is_machine_forced_cooling() -> bool:
	return _machine_forced_cooling


func _aim_at(global_target: Vector2) -> void:
	var parent_node: Node2D = get_parent() as Node2D
	var parent_rotation: float = parent_node.global_rotation if parent_node != null else 0.0
	var target_angle: float = wrapf((global_target - global_position).angle() - parent_rotation, -PI, PI)
	if main_pivot != null:
		var main_angle: float = _clamp_main_aim_angle(target_angle)
		main_pivot.rotation = lerp_angle(main_pivot.rotation, main_angle, 0.2)
	if machine_pivot != null:
		_apply_machine_follow_main()
	if secondary_barrel != null:
		secondary_barrel.rotation = secondary_fixed_angle


func _apply_manual_aim(delta: float) -> void:
	_manual_aim_angle = _clamp_main_aim_angle(_manual_aim_angle + _manual_aim_input * manual_aim_speed * delta)
	var stabilized_angle := _manual_aim_angle
	if vertical_stabilizer_enabled:
		var response := clampf(delta * vertical_stabilizer_response, 0.0, 1.0)
		_stabilized_hold_global_angle = _get_stabilized_main_global_angle()
		if main_pivot != null:
			main_pivot.global_rotation = lerp_angle(main_pivot.global_rotation, _stabilized_hold_global_angle, response)
		if machine_pivot != null:
			_apply_machine_follow_main()
		if secondary_barrel != null:
			secondary_barrel.rotation = secondary_fixed_angle
		return
	if main_pivot != null:
		main_pivot.rotation = stabilized_angle
	if machine_pivot != null:
		_apply_machine_follow_main()
	if secondary_barrel != null:
		secondary_barrel.rotation = secondary_fixed_angle


func _apply_machine_follow_main() -> void:
	if machine_pivot == null:
		return
	if body_mounted_machine_gun_enabled:
		return
	machine_pivot.rotation = machine_fixed_angle


func _update_body_mounted_machine_gun() -> void:
	if not body_mounted_machine_gun_enabled or chassis == null or machine_pivot == null:
		return
	var facing_sign := _facing_direction
	if chassis.has_method("get_facing_direction"):
		facing_sign = signf(float(chassis.call("get_facing_direction")))
	if facing_sign == 0.0:
		facing_sign = 1.0
	var local_mount := Vector2(absf(machine_body_mount_position.x) * facing_sign, machine_body_mount_position.y)
	machine_pivot.global_position = chassis.to_global(local_mount)
	machine_pivot.global_rotation = deg_to_rad(machine_body_mount_rotation_degrees) if facing_sign > 0.0 else PI - deg_to_rad(machine_body_mount_rotation_degrees)


func _clamp_main_aim_angle(angle: float) -> float:
	var up_limit: float = deg_to_rad(maxf(main_aim_up_limit_degrees, 0.0))
	var down_limit: float = deg_to_rad(maxf(main_aim_down_limit_degrees, 0.0))
	return clampf(angle, -up_limit, down_limit)


func _clamp_main_pivot_to_limits() -> void:
	if main_pivot == null:
		return
	main_pivot.rotation = _clamp_main_aim_angle(wrapf(main_pivot.rotation, -PI, PI))


func _sync_facing_from_chassis() -> void:
	var body_direction := 0.0
	if chassis != null and chassis.has_method("get_facing_direction"):
		body_direction = signf(float(chassis.call("get_facing_direction")))
	elif chassis_body_visual != null:
		body_direction = signf(chassis_body_visual.scale.x)
	if body_direction == 0.0 or body_direction == _facing_direction:
		return
	set_facing_direction(body_direction)


func _get_stabilized_main_global_angle() -> float:
	var facing_sign := 1.0
	if turret_visual != null and turret_visual.global_transform.x.dot(Vector2.RIGHT) < 0.0:
		facing_sign = -1.0
	var base_angle := 0.0 if facing_sign > 0.0 else PI
	var stabilized_global := wrapf(base_angle + _manual_aim_angle * facing_sign, -PI, PI)
	if vertical_stabilizer_strength >= 1.0:
		return stabilized_global
	var parent_node: Node2D = null
	if main_pivot != null:
		parent_node = main_pivot.get_parent() as Node2D
	var parent_rotation := parent_node.global_rotation if parent_node != null else 0.0
	var hull_following_global := wrapf(parent_rotation + _manual_aim_angle, -PI, PI)
	return lerp_angle(hull_following_global, stabilized_global, clampf(vertical_stabilizer_strength, 0.0, 1.0))



func _update_barrel_offsets() -> void:
	if main_barrel != null:
		main_barrel.position.x = -_main_recoil_offset
		main_barrel.position.y = _landing_main_barrel_offset_y
	if machine_barrel != null:
		machine_barrel.position.x = -_machine_recoil_offset
	if secondary_barrel != null:
		secondary_barrel.position.x = -_secondary_recoil_offset


func _update_turret_recoil_shake(delta: float) -> void:
	if turret_visual == null:
		return
	_turret_recoil_shake_time = maxf(_turret_recoil_shake_time - delta, 0.0)
	var press_down_amount := maxf(_turret_down_press_amount, 0.0)
	var lift_amount := maxf(-_turret_down_press_amount, 0.0)
	var vertical_offset := turret_down_press_offset * press_down_amount - turret_lift_offset * lift_amount
	var tilt_offset := turret_down_press_tilt * press_down_amount + turret_lift_tilt * lift_amount
	var down_offset := Vector2(0.0, vertical_offset)
	var down_tilt := tilt_offset
	var manual_offset := turret_mount_position_offset + _engine_visual_shake_offset + _landing_visual_offset
	var engine_rotation := _engine_visual_shake_rotation + _landing_visual_rotation
	if _turret_recoil_shake_time <= 0.0:
		var target_position := _turret_visual_base_position + manual_offset + down_offset
		turret_visual.position = turret_visual.position.lerp(target_position, clampf(delta * 18.0, 0.0, 1.0))
		turret_visual.rotation = lerp_angle(turret_visual.rotation, down_tilt + engine_rotation, clampf(delta * 18.0, 0.0, 1.0))
		return
	var ratio: float = _turret_recoil_shake_time / maxf(recoil_transfer_time, 0.001)
	var shake: float = sin(Time.get_ticks_msec() * 0.055) * _turret_recoil_shake_amount * ratio
	turret_visual.position = _turret_visual_base_position + manual_offset + down_offset + _turret_recoil_visual_direction * _turret_recoil_shake_amount * ratio * 0.35 + Vector2(0.0, shake * 0.25)
	turret_visual.rotation = down_tilt + engine_rotation + shake * 0.003


func _update_turret_down_press(delta: float) -> void:
	if not turret_down_press_enabled:
		_turret_down_press_amount = move_toward(_turret_down_press_amount, 0.0, turret_down_press_response * delta)
		return
	_turret_down_press_amount = move_toward(_turret_down_press_amount, _turret_down_press_input, turret_down_press_response * delta)


func _update_machine_heat(delta: float) -> void:
	var cooling_rate: float = machine_forced_cool_rate if _machine_forced_cooling else machine_cool_rate
	_machine_heat = maxf(_machine_heat - cooling_rate * delta, 0.0)
	if _machine_forced_cooling and get_machine_heat_ratio() <= machine_resume_heat_ratio:
		_machine_forced_cooling = false
		_show_weapon_label("Machine Gun Cooled")


func _add_machine_heat(amount: float) -> void:
	_machine_heat = clampf(_machine_heat + amount, 0.0, machine_heat_capacity)
	if _machine_heat >= machine_heat_capacity:
		_machine_forced_cooling = true
		_machine_cooldown_left = maxf(_machine_cooldown_left, 0.25)
		_show_weapon_label("Machine Gun Overheated")


func _calculate_machine_heat(projectile_mass: float, muzzle_speed: float, heat_multiplier: float) -> float:
	var kinetic_energy: float = 0.5 * maxf(projectile_mass, 0.0) * muzzle_speed * muzzle_speed
	return kinetic_energy * machine_heat_energy_scale * maxf(heat_multiplier, 0.0)


func _get_preset(presets: Array, variant_index: int) -> Dictionary:
	var index: int = mini(maxi(variant_index, 0), presets.size() - 1)
	return presets[index]


func _show_weapon_label(label: String) -> void:
	_last_weapon_label = label
	_last_weapon_label_time = 0.75


func _spawn_projectile(kind: int, muzzle: Node2D, speed: float, lifetime: float, projectile_mass: float, homing_target: Node2D = null, damage_scale: float = 1.0, spread_angle: float = 0.0, projectile_visual_scale: float = 1.0, pierce_count: int = 0, gravity_override: float = -1.0, drag_override: float = -1.0) -> void:
	if muzzle == null:
		return
	var projectile: TankProjectile2D = TankProjectile2D.new()
	var direction: Vector2 = muzzle.global_transform.x.normalized()
	if spread_angle > 0.0:
		direction = direction.rotated(randf_range(-spread_angle, spread_angle))
	var inherited_velocity: Vector2 = chassis.linear_velocity if chassis != null else Vector2.ZERO
	var projectile_parent: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	projectile_parent.add_child(projectile)
	projectile.configure(kind, muzzle.global_position, direction * speed + inherited_velocity, lifetime, projectile_mass, chassis, homing_target, damage_scale, projectile_visual_scale, pierce_count, gravity_override, drag_override)


func _spawn_muzzle_smoke(muzzle: Node2D, count: int) -> void:
	if muzzle == null or count <= 0:
		return
	for index in range(count):
		_emit_muzzle_smoke_particle(muzzle, 1.0)


func _start_muzzle_smoke_jet(muzzle: Node2D, burst_count: int, duration: float, rate: float) -> void:
	_spawn_muzzle_smoke(muzzle, burst_count)
	if muzzle == null or duration <= 0.0 or rate <= 0.0:
		return
	_muzzle_smoke_source = muzzle
	_muzzle_smoke_jet_time = maxf(duration, 0.0)
	_muzzle_smoke_jet_rate = maxf(rate, 0.0)
	_muzzle_smoke_jet_accumulator = 0.0
	_muzzle_smoke_noise_seed = randf_range(0.0, TAU)


func _emit_muzzle_smoke_particle(muzzle: Node2D, jet_ratio: float) -> void:
	var local_position: Vector2 = to_local(muzzle.global_position)
	var forward: Vector2 = (to_local(muzzle.global_position + muzzle.global_transform.x.normalized()) - local_position).normalized()
	if forward.length() <= 0.001:
		forward = Vector2.RIGHT
	var side: Vector2 = forward.orthogonal()
	var time_noise: float = sin(Time.get_ticks_msec() * 0.015 + _muzzle_smoke_noise_seed) * 0.5 + sin(Time.get_ticks_msec() * 0.031 + _muzzle_smoke_noise_seed * 1.7) * 0.5
	var turbulence: float = lerpf(18.0, 72.0, clampf(jet_ratio, 0.0, 1.0))
	var speed: float = randf_range(220.0, 520.0) * lerpf(0.75, 1.15, clampf(jet_ratio, 0.0, 1.0))
	var particle: Dictionary = {
		"position": local_position + side * randf_range(-5.0, 5.0),
		"velocity": forward * speed + side * (randf_range(-turbulence, turbulence) + time_noise * 34.0) + Vector2(0.0, randf_range(-12.0, 12.0)),
		"age": 0.0,
		"lifetime": randf_range(0.55, 1.05),
		"size": randf_range(3.5, 8.5),
		"noise": randf_range(0.0, TAU),
		"color": Color(0.18, 0.17, 0.15, randf_range(0.36, 0.68))
	}
	_muzzle_smoke_particles.append(particle)


func _update_muzzle_smoke(delta: float) -> void:
	if _muzzle_smoke_jet_time > 0.0 and is_instance_valid(_muzzle_smoke_source):
		_muzzle_smoke_jet_time = maxf(_muzzle_smoke_jet_time - delta, 0.0)
		var jet_ratio: float = clampf(_muzzle_smoke_jet_time / 3.0, 0.0, 1.0)
		_muzzle_smoke_jet_accumulator += _muzzle_smoke_jet_rate * delta
		while _muzzle_smoke_jet_accumulator >= 1.0:
			_muzzle_smoke_jet_accumulator -= 1.0
			_emit_muzzle_smoke_particle(_muzzle_smoke_source, jet_ratio)
	elif _muzzle_smoke_jet_time > 0.0:
		_muzzle_smoke_jet_time = 0.0
	for index in range(_muzzle_smoke_particles.size() - 1, -1, -1):
		var particle: Dictionary = _muzzle_smoke_particles[index]
		var age: float = float(particle["age"]) + delta
		particle["age"] = age
		if age >= float(particle["lifetime"]):
			_muzzle_smoke_particles.remove_at(index)
			continue
		var velocity: Vector2 = particle["velocity"] as Vector2
		var position: Vector2 = particle["position"] as Vector2
		var noise: float = float(particle.get("noise", 0.0))
		var swirl := Vector2(sin(age * 17.0 + noise), cos(age * 11.0 + noise * 1.3)) * 12.0
		particle["position"] = position + (velocity + swirl) * delta
		particle["velocity"] = velocity.lerp(Vector2.ZERO, clampf(delta * 2.2, 0.0, 1.0))
		_muzzle_smoke_particles[index] = particle


func _find_nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group("enemy_tanks"):
		var enemy := node as Node2D
		if enemy == null:
			continue
		var distance := global_position.distance_squared_to(enemy.global_position)
		if distance < best_distance:
			best_distance = distance
			best = enemy
	return best


func _apply_recoil(muzzle: Node2D, projectile_mass: float, muzzle_speed: float, gas_multiplier: float, chassis_transfer_multiplier: float = 1.0) -> void:
	if chassis == null or muzzle == null:
		return
	var direction: Vector2 = muzzle.global_transform.x.normalized()
	var horizontal_sign: float = signf(direction.x)
	if horizontal_sign == 0.0:
		horizontal_sign = _facing_direction
	var horizontal_direction := Vector2(horizontal_sign, 0.0)
	var projectile_momentum: Vector2 = horizontal_direction * maxf(projectile_mass, 0.001) * maxf(muzzle_speed, 0.0)
	var recoil_direction: Vector2 = -horizontal_direction
	var total_recoil_impulse: Vector2 = -projectile_momentum * maxf(gas_multiplier, 0.0) * recoil_momentum_scale * maxf(recoil_game_unit_scale, 0.0)
	var absorbed_ratio: float = clampf(barrel_recoil_absorption + turret_mount_absorption, 0.0, 0.98)
	var transfer_ratio: float = minf(chassis_recoil_transfer_ratio, 1.0 - absorbed_ratio)
	var recoil_impulse: Vector2 = total_recoil_impulse * maxf(transfer_ratio, 0.0)
	recoil_impulse.x *= maxf(chassis_recoil_horizontal_multiplier, 0.0)
	recoil_impulse *= maxf(chassis_transfer_multiplier, 0.0)
	recoil_impulse.y = 0.0
	_turret_recoil_shake_time = maxf(recoil_transfer_time, 0.02)
	_turret_recoil_shake_amount = clampf(total_recoil_impulse.length() * turret_recoil_shake_scale / maxf(chassis.mass, 1.0), 0.4, 7.0)
	_turret_recoil_visual_direction = _get_local_recoil_visual_direction(recoil_direction)
	if chassis.has_method("apply_weapon_recoil"):
		chassis.call("apply_weapon_recoil", recoil_impulse, muzzle.global_position, recoil_transfer_time)
	else:
		chassis.apply_central_impulse(recoil_impulse)


func _get_local_recoil_visual_direction(global_recoil_direction: Vector2) -> Vector2:
	if turret_visual == null:
		return Vector2.LEFT
	var parent_node := turret_visual.get_parent() as Node2D
	if parent_node == null:
		return Vector2.LEFT
	var local_origin: Vector2 = parent_node.to_local(parent_node.global_position)
	var local_tip: Vector2 = parent_node.to_local(parent_node.global_position + global_recoil_direction.normalized())
	var local_direction: Vector2 = local_tip - local_origin
	return local_direction.normalized() if local_direction.length() > 0.001 else Vector2.LEFT


func _calculate_barrel_recoil_offset(momentum: float, fallback_kickback: float) -> float:
	var absorbed_momentum: float = momentum * clampf(barrel_recoil_absorption, 0.0, 0.98)
	var momentum_offset: float = absorbed_momentum * maxf(recoil_game_unit_scale, 0.0) * 0.000018
	return clampf(maxf(fallback_kickback, momentum_offset), fallback_kickback * 0.65, fallback_kickback * 1.85)


func _show_muzzle_flash(muzzle: Node2D, size: float, color: Color, style: int = 0, duration: float = 0.08) -> void:
	if muzzle == null:
		return
	_muzzle_flash_position = to_local(muzzle.global_position)
	_muzzle_flash_direction = (to_local(muzzle.global_position + muzzle.global_transform.x.normalized()) - _muzzle_flash_position).normalized()
	if _muzzle_flash_direction.length() <= 0.001:
		_muzzle_flash_direction = Vector2.RIGHT
	_muzzle_flash_size = size
	_muzzle_flash_color = color
	_muzzle_flash_style = style
	_muzzle_flash_duration = maxf(duration, 0.01)
	_muzzle_flash_time = _muzzle_flash_duration


func _draw() -> void:
	_draw_muzzle_smoke()
	if draw_machine_muzzle_heat:
		_draw_machine_muzzle_heat()
	if _last_weapon_label_time > 0.0:
		draw_string(ThemeDB.get_fallback_font(), Vector2(-42, -40), _last_weapon_label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 8.0, Color(0.86, 0.92, 0.82, _last_weapon_label_time / 0.75))
	if _muzzle_flash_time > 0.0:
		_draw_muzzle_flash()


func _draw_muzzle_flash() -> void:
	var ratio: float = clampf(_muzzle_flash_time / maxf(_muzzle_flash_duration, 0.01), 0.0, 1.0)
	var flash_color: Color = _muzzle_flash_color
	flash_color.a *= ratio
	var forward: Vector2 = _muzzle_flash_direction.normalized()
	var side: Vector2 = forward.orthogonal()
	match _muzzle_flash_style:
		1:
			_draw_heavy_muzzle_flash(ratio, flash_color, forward, side)
		2:
			_draw_siege_muzzle_flash(ratio, flash_color, forward, side)
		_:
			draw_circle(_muzzle_flash_position, _muzzle_flash_size * ratio, flash_color)
			draw_line(_muzzle_flash_position, _muzzle_flash_position + forward * _muzzle_flash_size * 1.4, flash_color, 3.0)


func _draw_muzzle_smoke() -> void:
	for particle in _muzzle_smoke_particles:
		var age: float = float(particle["age"])
		var lifetime: float = maxf(float(particle["lifetime"]), 0.001)
		var ratio: float = clampf(age / lifetime, 0.0, 1.0)
		var smoke_color: Color = particle["color"] as Color
		smoke_color.a *= 1.0 - ratio
		var position: Vector2 = particle["position"] as Vector2
		var size: float = float(particle["size"]) * lerpf(0.7, 2.4, ratio)
		draw_circle(position, size, smoke_color)


func _draw_heavy_muzzle_flash(ratio: float, flash_color: Color, forward: Vector2, side: Vector2) -> void:
	var size := _muzzle_flash_size
	var core := Color(1.0, 0.92, 0.45, flash_color.a)
	var smoke := Color(0.2, 0.18, 0.14, 0.34 * ratio)
	draw_circle(_muzzle_flash_position - forward * size * 0.15, size * 0.45 * ratio, core)
	draw_colored_polygon(PackedVector2Array([
		_muzzle_flash_position - side * size * 0.32,
		_muzzle_flash_position + forward * size * 2.35,
		_muzzle_flash_position + side * size * 0.32
	]), flash_color)
	draw_line(_muzzle_flash_position - side * size * 0.45, _muzzle_flash_position + forward * size * 1.7, core, 2.0)
	draw_line(_muzzle_flash_position + side * size * 0.45, _muzzle_flash_position + forward * size * 1.7, core, 2.0)
	_draw_oriented_arc(_muzzle_flash_position, size * 0.9 * (2.0 - ratio), -0.9, 0.9, forward, side, 16, smoke, 2.0)


func _draw_siege_muzzle_flash(ratio: float, flash_color: Color, forward: Vector2, side: Vector2) -> void:
	var size := _muzzle_flash_size
	var core := Color(1.0, 0.96, 0.62, flash_color.a)
	var hot := Color(1.0, 0.2, 0.04, 0.75 * ratio)
	var smoke := Color(0.16, 0.14, 0.12, 0.5 * ratio)
	var shock := Color(0.9, 0.88, 0.68, 0.35 * ratio)
	_draw_oriented_arc(_muzzle_flash_position, size * 1.45 * (2.0 - ratio), -1.2, 1.2, forward, side, 22, shock, 3.0)
	draw_circle(_muzzle_flash_position - forward * size * 0.22, size * 0.58 * ratio, core)
	draw_colored_polygon(PackedVector2Array([
		_muzzle_flash_position - side * size * 0.42,
		_muzzle_flash_position + forward * size * 3.15 - side * size * 0.22,
		_muzzle_flash_position + forward * size * 3.75,
		_muzzle_flash_position + forward * size * 3.15 + side * size * 0.22,
		_muzzle_flash_position + side * size * 0.42
	]), flash_color)
	draw_colored_polygon(PackedVector2Array([
		_muzzle_flash_position - side * size * 0.26,
		_muzzle_flash_position + forward * size * 2.25,
		_muzzle_flash_position + side * size * 0.26
	]), core)
	draw_line(_muzzle_flash_position - side * size * 0.72, _muzzle_flash_position + forward * size * 2.1 - side * size * 0.12, hot, 3.0)
	draw_line(_muzzle_flash_position + side * size * 0.72, _muzzle_flash_position + forward * size * 2.1 + side * size * 0.12, hot, 3.0)
	draw_circle(_muzzle_flash_position - forward * size * 0.65 + side * size * 0.58, size * 0.38 * ratio, smoke)
	draw_circle(_muzzle_flash_position - forward * size * 0.95 - side * size * 0.45, size * 0.32 * ratio, smoke)
	draw_circle(_muzzle_flash_position - forward * size * 1.25, size * 0.42 * ratio, smoke)


func _draw_oriented_arc(center: Vector2, radius: float, start_angle: float, end_angle: float, forward: Vector2, side: Vector2, point_count: int, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	var count: int = maxi(point_count, 2)
	for index in range(count):
		var t: float = float(index) / float(count - 1)
		var angle: float = lerpf(start_angle, end_angle, t)
		points.append(center + forward * cos(angle) * radius + side * sin(angle) * radius)
	draw_polyline(points, color, width)


func _draw_machine_heat_bar() -> void:
	var origin := Vector2(-42, -31)
	var size := Vector2(72, 5)
	var ratio := get_machine_heat_ratio()
	var fill_color := Color(0.92, 0.82, 0.18, 0.9).lerp(Color(1.0, 0.1, 0.04, 0.95), ratio)
	if _machine_forced_cooling:
		fill_color = Color(0.35, 0.72, 1.0, 0.95)
	draw_rect(Rect2(origin - Vector2.ONE, size + Vector2(2, 2)), Color(0.02, 0.025, 0.02, 0.82))
	draw_rect(Rect2(origin, Vector2(size.x * ratio, size.y)), fill_color)
	draw_rect(Rect2(origin, size), Color(0.88, 0.88, 0.78, 0.75), false, 1.0)


func _draw_machine_muzzle_heat() -> void:
	if machine_muzzle == null:
		return
	var ratio := get_machine_heat_ratio()
	if ratio <= 0.03 and not _machine_forced_cooling:
		return
	var heat_color := Color(0.22, 0.02, 0.01, 0.45).lerp(Color(1.0, 0.06, 0.02, 0.95), ratio)
	if _machine_forced_cooling:
		heat_color = Color(1.0, 0.18, 0.05, 0.85)
	var muzzle_position: Vector2 = to_local(machine_muzzle.global_position)
	var breech_position: Vector2 = to_local(machine_barrel.global_position) if machine_barrel != null else muzzle_position - Vector2.RIGHT * 30.0
	draw_line(breech_position, muzzle_position, heat_color, lerpf(3.0, 6.0, ratio))
	draw_rect(Rect2(muzzle_position - Vector2(2.0, 3.0), Vector2(4.0, 6.0)), heat_color)
