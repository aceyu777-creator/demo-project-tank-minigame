class_name TankTemporaryArtSkin2D
extends Node

@export var chassis_path: NodePath = NodePath("..")
@export var body_visual_path: NodePath = NodePath("../BodyVisual")
@export var turret_visual_path: NodePath = NodePath("../TurretSystem/TurretVisual")
@export var suspension_points_path: NodePath = NodePath("../SuspensionPoints")
@export var enabled: bool = true
@export_range(0.0, 1.0, 0.01) var placeholder_alpha: float = 0.0
@export_group("Manual Sprite Positions")
@export var body_sprite_position: Vector2 = Vector2(-6, -2.0)
@export var turret_sprite_position: Vector2 = Vector2(1.0, -2.0)
@export var main_cannon_sprite_position: Vector2 = Vector2(-20.0, -10.0):
	set(value):
		main_cannon_sprite_position = value
		if is_inside_tree():
			_apply_turret_skin()
@export var machine_gun_sprite_position: Vector2 = Vector2(-6.0, -5.0)
@export var chassis_mount_sprite_position: Vector2 = Vector2(0.0, 19.0)
@export var suspension_sprite_enabled: bool = false
@export var suspension_sprite_position: Vector2 = Vector2(0.0, -26.0)
@export_group("")

const BODY_TEXTURE := preload("res://assets/tank/player/body.png")
const CHASSIS_MOUNT_TEXTURE := preload("res://assets/tank/player/chassis_mount_placeholder.png")
const TURRET_TEXTURE := preload("res://assets/tank/player/turret.png")
const MAIN_CANNON_TEXTURE := preload("res://assets/tank/player/main_cannon.png")
const MAIN_CANNON_LONG_TEXTURE := preload("res://assets/tank/player/main_cannon_long_art.png")
const MAIN_CANNON_SIEGE_TEXTURE := preload("res://assets/tank/player/main_cannon_siege_art.png")
const MACHINE_GUN_TEXTURE := preload("res://assets/tank/player/machine_gun.png")
const SECONDARY_TEXTURE := preload("res://assets/tank/player/secondary_launcher.png")
const ROAD_WHEEL_TEXTURE := preload("res://assets/tank/player/road_wheel.png")
const DRIVE_TEXTURE := preload("res://assets/tank/player/drive_sprocket.png")
const IDLER_TEXTURE := preload("res://assets/tank/player/idler_wheel.png")
const RETURN_TEXTURE := preload("res://assets/tank/player/return_roller.png")
const SUSPENSION_ASSEMBLY_TEXTURE := preload("res://assets/tank/player/suspension_assembly.png")
const ARMOR_TEXTURE := preload("res://assets/tank/player/armor_plate.png")
const EXHAUST_TEXTURE := preload("res://assets/tank/player/exhaust_pipe.png")

const TURRET_LAYER := 6
const MAIN_CANNON_LAYER := 6
const MACHINE_GUN_LAYER := 7
const CHASSIS_MOUNT_LAYER := 8
const SUSPENSION_LAYER := 10
const TRACK_LAYER := 16
const WHEEL_DETAIL_LAYER := 17
const WHEEL_LAYER := 19
const BODY_LAYER := 30
const BODY_DETAIL_Z := BODY_LAYER + 1

var _last_wheel_count: int = -1
var _last_main_cannon_index: int = -1

@onready var chassis: TankChassis2D = get_node_or_null(chassis_path) as TankChassis2D
@onready var body_visual: Node2D = get_node_or_null(body_visual_path) as Node2D
@onready var turret_visual: Node2D = get_node_or_null(turret_visual_path) as Node2D
@onready var suspension_points: Node2D = get_node_or_null(suspension_points_path) as Node2D


func _ready() -> void:
	call_deferred("apply_skin")


func _physics_process(_delta: float) -> void:
	if not enabled or suspension_points == null:
		return
	var wheel_count := suspension_points.get_child_count()
	var main_cannon_index := _get_current_main_cannon_index()
	if wheel_count != _last_wheel_count or main_cannon_index != _last_main_cannon_index or _needs_skin_refresh():
		_last_wheel_count = wheel_count
		_last_main_cannon_index = main_cannon_index
		apply_skin()


func apply_skin() -> void:
	if not enabled:
		return
	_apply_layer_order()
	_apply_track_skin()
	_apply_body_skin()
	_apply_turret_skin()
	_apply_wheel_skin()


func _apply_layer_order() -> void:
	if chassis != null:
		chassis.z_as_relative = false
		chassis.z_index = TRACK_LAYER
		_set_canvas_layer(chassis.get_node_or_null("TrackVisual") as CanvasItem, TRACK_LAYER)
		_set_canvas_layer(chassis.get_node_or_null("SuspensionVisual") as CanvasItem, SUSPENSION_LAYER)
	if body_visual != null:
		_set_canvas_layer(body_visual, BODY_LAYER)
	if suspension_points != null:
		_set_canvas_layer(suspension_points, WHEEL_LAYER)
	if turret_visual != null:
		var turret_root := turret_visual.get_parent() as CanvasItem
		_set_canvas_layer(turret_root, TURRET_LAYER)
		_set_canvas_layer(turret_visual, TURRET_LAYER)


func _apply_body_skin() -> void:
	if body_visual == null:
		return
	_dim_polygon(body_visual.get_node_or_null("BodyBlock") as Polygon2D)
	_dim_polygon(body_visual.get_node_or_null("BodyHighlight") as Polygon2D)
	_hide_polygon(body_visual.get_node_or_null("ArmorPlate") as Polygon2D)
	_hide_polygon(body_visual.get_node_or_null("SideArmorSkirt") as Polygon2D)

	var body_sprite := _ensure_sprite(body_visual, "TempBodySprite", BODY_TEXTURE, BODY_LAYER)
	body_sprite.position = body_sprite_position

	var chassis_mount_sprite := _ensure_sprite(body_visual, "TempChassisMountSprite", CHASSIS_MOUNT_TEXTURE, CHASSIS_MOUNT_LAYER)
	chassis_mount_sprite.position = chassis_mount_sprite_position
	chassis_mount_sprite.set_meta("engine_shake_base_position", chassis_mount_sprite_position)

	var exhaust_port := body_visual.get_node_or_null("ExhaustPort") as Node2D
	if exhaust_port != null:
		var exhaust_sprite := _ensure_sprite(exhaust_port, "TempExhaustSprite", EXHAUST_TEXTURE, BODY_DETAIL_Z)
		exhaust_sprite.position = Vector2(40.0, 0.0)


func _apply_track_skin() -> void:
	if chassis == null:
		return
	chassis.track_teeth_enabled = true
	chassis.track_link_texture_enabled = true
	var track_visual := chassis.get_node_or_null("TrackVisual") as Node
	if track_visual == null:
		return
	for node_name in ["TrackFill", "TrackOutline", "LowerTrackLine", "TrackSprite"]:
		var item := track_visual.get_node_or_null(node_name) as CanvasItem
		if item != null:
			item.visible = false


func _apply_turret_skin() -> void:
	if turret_visual == null:
		return
	_dim_polygon(turret_visual.get_node_or_null("TurretBody") as Polygon2D)
	_dim_polygon(turret_visual.get_node_or_null("TurretHighlight") as Polygon2D)

	var turret_sprite := _ensure_sprite(turret_visual, "TempTurretSprite", TURRET_TEXTURE, TURRET_LAYER)
	turret_sprite.position = turret_sprite_position

	var main_barrel := turret_visual.get_node_or_null("MainCannonPivot/MainBarrel") as Node2D
	if main_barrel != null:
		_dim_polygon(main_barrel.get_node_or_null("MainTube") as Polygon2D)
		_dim_polygon(main_barrel.get_node_or_null("MainShadow") as Polygon2D)
		_dim_polygon(main_barrel.get_node_or_null("MainBore") as Polygon2D)
		var main_sprite := _ensure_sprite(main_barrel, "TempMainCannonSprite", _get_current_main_cannon_texture(), MAIN_CANNON_LAYER)
		main_sprite.centered = false
		main_sprite.position = main_cannon_sprite_position + _get_current_main_cannon_sprite_offset()

	var machine_gun := turret_visual.get_node_or_null("MachineGunPivot/MachineGun") as Node2D
	if machine_gun != null:
		_dim_polygon(machine_gun.get_node_or_null("MachineTube") as Polygon2D)
		_dim_polygon(machine_gun.get_node_or_null("MachineMount") as Polygon2D)
		var machine_sprite := _ensure_sprite(machine_gun, "TempMachineGunSprite", MACHINE_GUN_TEXTURE, MACHINE_GUN_LAYER)
		machine_sprite.centered = false
		machine_sprite.position = machine_gun_sprite_position

	var secondary := turret_visual.get_node_or_null("SecondaryLauncher") as Node2D
	if secondary != null:
		_dim_polygon(secondary.get_node_or_null("LauncherTube") as Polygon2D)
		_dim_polygon(secondary.get_node_or_null("LauncherHighlight") as Polygon2D)
		var secondary_sprite := _ensure_sprite(secondary, "TempSecondarySprite", SECONDARY_TEXTURE, TURRET_LAYER + 1)
		secondary_sprite.position = Vector2(2.0, 0.0)


func _apply_wheel_skin() -> void:
	if suspension_points == null:
		return
	for child in suspension_points.get_children():
		var wheel := child as WheelSuspension2D
		if wheel == null:
			continue
		var visual := wheel.get_node_or_null("WheelVisual") as Node2D
		if visual == null:
			continue
		_apply_suspension_sprite(wheel)
		_dim_polygon(visual as Polygon2D)
		var texture := ROAD_WHEEL_TEXTURE
		_set_canvas_layer(visual, WHEEL_LAYER)
		_apply_wheel_detail_layer(visual)
		var sprite_z := WHEEL_LAYER
		match wheel.wheel_role:
			WheelSuspension2D.WheelRole.DRIVE:
				texture = DRIVE_TEXTURE
			WheelSuspension2D.WheelRole.IDLER:
				texture = IDLER_TEXTURE
			WheelSuspension2D.WheelRole.RETURN_ROLLER:
				texture = RETURN_TEXTURE
			_:
				texture = ROAD_WHEEL_TEXTURE
		var wheel_sprite := _ensure_sprite(visual, "TempWheelSprite", texture, sprite_z)
		wheel_sprite.position = Vector2.ZERO


func _apply_suspension_sprite(wheel: WheelSuspension2D) -> void:
	var sprite := wheel.get_node_or_null("TempSuspensionSprite") as Sprite2D
	if wheel.wheel_role != WheelSuspension2D.WheelRole.ROAD or not suspension_sprite_enabled:
		if sprite != null:
			sprite.visible = false
		return
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "TempSuspensionSprite"
		wheel.add_child(sprite)
	sprite.texture = SUSPENSION_ASSEMBLY_TEXTURE
	sprite.centered = true
	sprite.position = suspension_sprite_position
	sprite.z_as_relative = false
	sprite.z_index = SUSPENSION_LAYER
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.visible = true
	sprite.scale = Vector2.ONE


func _ensure_sprite(parent: Node, sprite_name: String, texture: Texture2D, z: int) -> Sprite2D:
	var sprite := parent.get_node_or_null(sprite_name) as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = sprite_name
		parent.add_child(sprite)
	sprite.texture = texture
	sprite.z_index = z
	sprite.z_as_relative = false
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.visible = true
	sprite.scale = Vector2.ONE
	return sprite


func _set_canvas_layer(item: CanvasItem, layer: int) -> void:
	if item == null:
		return
	item.z_as_relative = false
	item.z_index = layer


func _apply_wheel_detail_layer(wheel_visual: Node2D) -> void:
	for child in wheel_visual.get_children():
		var item := child as CanvasItem
		if item == null:
			continue
		if item.name == "TempWheelSprite":
			_set_canvas_layer(item, WHEEL_LAYER)
		else:
			_set_canvas_layer(item, WHEEL_DETAIL_LAYER)


func _dim_polygon(polygon: Polygon2D) -> void:
	if polygon == null:
		return
	var color := polygon.color
	color.a = minf(color.a, placeholder_alpha)
	polygon.color = color


func _hide_polygon(polygon: Polygon2D) -> void:
	if polygon == null:
		return
	polygon.visible = false


func _get_current_main_cannon_texture() -> Texture2D:
	match _get_current_main_cannon_index():
		1:
			return MAIN_CANNON_LONG_TEXTURE
		2:
			return MAIN_CANNON_SIEGE_TEXTURE
	return MAIN_CANNON_TEXTURE


func _get_current_main_cannon_sprite_offset() -> Vector2:
	match _get_current_main_cannon_index():
		1:
			return Vector2(0.0, -10.0)
		2:
			return Vector2(0.0, -15.0)
	return Vector2.ZERO


func _get_current_main_cannon_index() -> int:
	if turret_visual == null:
		return 0
	var turret_system := turret_visual.get_parent()
	if turret_system != null and turret_system.has_method("get_main_cannon_index"):
		return int(turret_system.call("get_main_cannon_index"))
	return 0


func _needs_skin_refresh() -> bool:
	if body_visual != null and body_visual.get_node_or_null("TempBodySprite") == null:
		return true
	if _is_polygon_visible(body_visual, "ArmorPlate") or _is_polygon_visible(body_visual, "SideArmorSkirt"):
		return true
	if turret_visual != null and turret_visual.get_node_or_null("TempTurretSprite") == null:
		return true
	if suspension_points != null:
		for child in suspension_points.get_children():
			var wheel := child as WheelSuspension2D
			if wheel == null:
				continue
			var visual := wheel.get_node_or_null("WheelVisual") as Node
			if visual != null and visual.get_node_or_null("TempWheelSprite") == null:
				return true
	return false


func _is_polygon_visible(parent: Node, node_name: String) -> bool:
	if parent == null:
		return false
	var polygon := parent.get_node_or_null(node_name) as Polygon2D
	return polygon != null and polygon.visible
