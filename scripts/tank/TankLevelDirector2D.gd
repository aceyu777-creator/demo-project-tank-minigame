class_name TankLevelDirector2D
extends Node2D

const EnemyTankScript := preload("res://scripts/tank/EnemyTank2D.gd")
const DestructibleBlockScript := preload("res://scripts/tank/DestructibleBlock2D.gd")
const CONCRETE_TEXTURE := preload("res://assets/level/concrete_block.png")
const BUNKER_TEXTURE := preload("res://assets/level/bunker_block.png")
const BRIDGE_TEXTURE := preload("res://assets/level/bridge_plank.png")
const SIGN_TEXTURE := preload("res://assets/level/sign.png")
const FLAG_TEXTURE := preload("res://assets/level/flag.png")
const RUIN_TEXTURE := preload("res://assets/level/skyline_ruin.png")

@export var player_path: NodePath = NodePath("../TankChassis2D")
@export var ground_path: NodePath = NodePath("../Ground")
@export var enemy_root_path: NodePath = NodePath("../EnemyVehicles")
@export var building_root_path: NodePath = NodePath("../DestructibleBuildings")
@export var left_wall_path: NodePath = NodePath("../LeftWall")
@export var right_wall_path: NodePath = NodePath("../RightWall")
@export var level_start_x: float = -2600.0
@export var level_finish_x: float = 5050.0
@export var kill_plane_y: float = 780.0
@export var rebuild_on_ready: bool = true

var _player: RigidBody2D
var _hud_label: Label
var _finish_reached: bool = false
var _last_message: String = ""


func _ready() -> void:
	if rebuild_on_ready:
		call_deferred("_build_level")


func _physics_process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	if _player.global_position.y > kill_plane_y:
		_respawn_player()
	_set_hud_text(_get_stage_message())
	if not _finish_reached and _player.global_position.x >= level_finish_x - 180.0:
		_finish_reached = true
		_set_hud_text("MISSION CLEAR  |  继续前进或按 [ ] 切换战车继续测试")


func _build_level() -> void:
	_player = get_node_or_null(player_path) as RigidBody2D
	_build_ground()
	_position_walls()
	_clear_children(building_root_path)
	_clear_children(enemy_root_path)
	_spawn_backdrop()
	_spawn_cover_and_buildings()
	_spawn_enemy_layout()
	_spawn_level_markers()
	_create_hud()
	_respawn_player()


func _build_ground() -> void:
	var ground := get_node_or_null(ground_path)
	if ground == null:
		return

	var top := PackedVector2Array([
		Vector2(-2600, 314), Vector2(-2200, 308), Vector2(-1850, 310), Vector2(-1450, 304),
		Vector2(-1080, 292), Vector2(-760, 304), Vector2(-420, 306), Vector2(-80, 286),
		Vector2(220, 304), Vector2(520, 306), Vector2(810, 292), Vector2(980, 250),
		Vector2(1180, 346), Vector2(1430, 304), Vector2(1740, 304), Vector2(2040, 286),
		Vector2(2320, 302), Vector2(2580, 318), Vector2(2860, 278), Vector2(3140, 268),
		Vector2(3430, 304), Vector2(3710, 304), Vector2(3980, 284), Vector2(4270, 304),
		Vector2(4540, 304), Vector2(4820, 292), Vector2(5200, 300)
	])
	var polygon := PackedVector2Array(top)
	polygon.append(Vector2(5200, 660))
	polygon.append(Vector2(-2600, 660))

	var collision := ground.get_node_or_null("HillCollision") as CollisionPolygon2D
	if collision != null:
		collision.polygon = polygon

	var visual := ground.get_node_or_null("GroundVisual") as Polygon2D
	if visual != null:
		visual.polygon = polygon
		visual.color = Color(0.22, 0.19, 0.14, 1.0)

	var top_line := ground.get_node_or_null("FlatFloorTopLine") as Line2D
	if top_line != null:
		top_line.points = top
		top_line.width = 3.0
		top_line.default_color = Color(0.44, 0.54, 0.18, 1.0)
		top_line.visible = false

	var flat_visual := ground.get_node_or_null("FlatFloorVisual") as Polygon2D
	if flat_visual != null:
		flat_visual.visible = false


func _position_walls() -> void:
	var left_wall := get_node_or_null(left_wall_path) as Node2D
	if left_wall != null:
		left_wall.position = Vector2(level_start_x - 70.0, 120.0)
	var right_wall := get_node_or_null(right_wall_path) as Node2D
	if right_wall != null:
		right_wall.position = Vector2(level_finish_x + 230.0, 120.0)


func _spawn_cover_and_buildings() -> void:
	_spawn_stack(Vector2(380, 282), 2, 2, Vector2(58, 30), 115.0, Color(0.35, 0.36, 0.33, 1.0))
	_spawn_stack(Vector2(780, 268), 2, 3, Vector2(56, 28), 95.0, Color(0.38, 0.37, 0.33, 1.0))
	_spawn_stack(Vector2(1630, 278), 3, 3, Vector2(62, 32), 140.0, Color(0.28, 0.3, 0.29, 1.0))
	_spawn_stack(Vector2(2170, 266), 4, 2, Vector2(64, 30), 160.0, Color(0.31, 0.28, 0.24, 1.0))
	_spawn_stack(Vector2(3380, 276), 3, 4, Vector2(60, 30), 120.0, Color(0.34, 0.31, 0.27, 1.0))
	_spawn_stack(Vector2(4550, 270), 4, 3, Vector2(72, 34), 230.0, Color(0.24, 0.23, 0.2, 1.0))

	_spawn_ramp_block(Vector2(1105, 322), -0.46, Color(0.18, 0.19, 0.17, 1.0))
	_spawn_ramp_block(Vector2(1285, 330), 0.42, Color(0.18, 0.19, 0.17, 1.0))
	_spawn_bridge_plank(Vector2(1188, 318), 0.0)
	_spawn_bridge_plank(Vector2(1246, 320), 0.06)


func _spawn_backdrop() -> void:
	var root := _get_or_make_node("LevelBackdrop")
	root.z_index = -12
	for child in root.get_children():
		child.queue_free()

	var distant_hills := Polygon2D.new()
	distant_hills.color = Color(0.28, 0.34, 0.36, 1.0)
	distant_hills.polygon = PackedVector2Array([
		Vector2(-2600, 278), Vector2(-2080, 210), Vector2(-1550, 270), Vector2(-980, 218),
		Vector2(-360, 268), Vector2(260, 206), Vector2(900, 268), Vector2(1420, 222),
		Vector2(1980, 274), Vector2(2580, 214), Vector2(3200, 272), Vector2(3820, 224),
		Vector2(4480, 274), Vector2(5200, 230), Vector2(5200, 560), Vector2(-2600, 560)
	])
	root.add_child(distant_hills)

	for index in range(12):
		var ruin := Sprite2D.new()
		var x := -2100.0 + float(index) * 560.0
		ruin.texture = RUIN_TEXTURE
		ruin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ruin.position = Vector2(x + 48.0, 260.0 - float(index % 4) * 10.0)
		ruin.modulate = Color(0.35, 0.42, 0.42, 0.72)
		root.add_child(ruin)


func _spawn_enemy_layout() -> void:
	var enemy_data := [
		{"pos": Vector2(-1550, 258), "tier": 0, "cooldown": 2.2},
		{"pos": Vector2(-1780, 258), "tier": 0, "cooldown": 2.0},
		{"pos": Vector2(620, 260), "tier": 0, "cooldown": 2.4},
		{"pos": Vector2(1480, 258), "tier": 1, "cooldown": 2.1},
		{"pos": Vector2(1900, 250), "tier": 0, "cooldown": 1.65},
		{"pos": Vector2(2480, 276), "tier": 1, "cooldown": 2.0},
		{"pos": Vector2(3060, 238), "tier": 0, "cooldown": 1.5},
		{"pos": Vector2(3630, 260), "tier": 1, "cooldown": 1.85},
		{"pos": Vector2(4230, 260), "tier": 0, "cooldown": 1.45},
		{"pos": Vector2(4720, 252), "tier": 2, "cooldown": 2.55}
	]
	for data in enemy_data:
		var enemy_position: Vector2 = data["pos"]
		_spawn_enemy(enemy_position, int(data["tier"]), float(data["cooldown"]))


func _spawn_stack(origin: Vector2, columns: int, rows: int, size: Vector2, health: float, color: Color) -> void:
	for x_index in range(columns):
		for y_index in range(rows):
			var pos := origin + Vector2(float(x_index) * size.x, -float(y_index) * size.y)
			var block_color := color.lightened(float(y_index) * 0.06)
			_spawn_block(pos, size, health, block_color)


func _spawn_block(pos: Vector2, size: Vector2, health: float, color: Color) -> RigidBody2D:
	var root := get_node_or_null(building_root_path)
	if root == null:
		return null
	var block := DestructibleBlockScript.new() as RigidBody2D
	block.name = "LevelBlock"
	block.position = pos
	block.mass = maxf(size.x * size.y * 0.22, 180.0)
	block.linear_damp = 0.08
	block.angular_damp = 1.5
	block.set("max_health", health)
	block.set("particle_color", color)
	root.add_child(block)

	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	block.add_child(collision)

	var visual := Polygon2D.new()
	visual.name = "Visual"
	visual.z_index = 8
	visual.color = color
	var half := size * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	block.add_child(visual)

	var sprite := Sprite2D.new()
	sprite.name = "TempBlockSprite"
	sprite.z_index = 10
	sprite.texture = BUNKER_TEXTURE if size.x >= 70.0 else CONCRETE_TEXTURE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	block.add_child(sprite)

	var line := Line2D.new()
	line.name = "PanelLines"
	line.z_index = 9
	line.width = 1.3
	line.default_color = Color(0.11, 0.12, 0.11, 0.72)
	line.points = PackedVector2Array([
		Vector2(-half.x * 0.35, -half.y * 0.55), Vector2(-half.x * 0.35, half.y * 0.55),
		Vector2(half.x * 0.35, -half.y * 0.55), Vector2(half.x * 0.35, half.y * 0.55)
	])
	block.add_child(line)
	return block


func _spawn_ramp_block(pos: Vector2, rotation_value: float, color: Color) -> void:
	var block := _spawn_block(pos, Vector2(96, 22), 260.0, color)
	if block != null:
		block.rotation = rotation_value
		block.mass = 950.0


func _spawn_bridge_plank(pos: Vector2, rotation_value: float) -> void:
	var block := _spawn_block(pos, Vector2(84, 16), 80.0, Color(0.22, 0.16, 0.1, 1.0))
	if block != null:
		block.rotation = rotation_value
		block.mass = 240.0
		block.angular_damp = 0.5
		var sprite := block.get_node_or_null("TempBlockSprite") as Sprite2D
		if sprite != null:
			sprite.texture = BRIDGE_TEXTURE


func _spawn_enemy(pos: Vector2, tier: int, cooldown: float) -> void:
	var root := get_node_or_null(enemy_root_path)
	if root == null:
		return
	var enemy := EnemyTankScript.new()
	enemy.name = "LevelEnemy_%02d" % (root.get_child_count() + 1)
	enemy.position = pos
	enemy.mass = [16000.0, 36000.0, 69000.0][tier]
	enemy.gravity_scale = 1.25
	enemy.linear_damp = [0.018, 0.016, 0.014][tier]
	enemy.angular_damp = [3.0, 4.0, 5.0][tier]
	enemy.drive_force = [1450000.0, 2550000.0, 4100000.0][tier]
	enemy.max_speed = [118.0, 98.0, 78.0][tier]
	enemy.stop_distance = [420.0, 500.0, 620.0][tier]
	enemy.attack_range = [780.0, 920.0, 1050.0][tier]
	enemy.fire_cooldown = cooldown
	enemy.projectile_mass = [22.0, 42.0, 72.0][tier]
	enemy.projectile_speed = [790.0, 740.0, 690.0][tier]
	enemy.armor_health = [260.0, 430.0, 760.0][tier]
	enemy.armor_thickness = [46.0, 72.0, 108.0][tier]
	enemy.hull_color = [Color(0.32, 0.18, 0.13, 1.0), Color(0.26, 0.16, 0.13, 1.0), Color(0.18, 0.13, 0.12, 1.0)][tier]
	enemy.turret_color = [Color(0.47, 0.21, 0.15, 1.0), Color(0.38, 0.18, 0.14, 1.0), Color(0.28, 0.14, 0.12, 1.0)][tier]
	root.add_child(enemy)
	if _player != null:
		enemy.target_path = enemy.get_path_to(_player)


func _spawn_level_markers() -> void:
	var root := _get_or_make_node("LevelMarkers")
	for child in root.get_children():
		child.queue_free()
	_make_sign(root, Vector2(-900, 238), "训练坡\nA/D移动  Space刹车")
	_make_sign(root, Vector2(980, 184), "跳跃沟\n按住C压悬挂 松开起跳")
	_make_sign(root, Vector2(1760, 226), "街区战\n打碎掩体再推进")
	_make_sign(root, Vector2(3020, 202), "炮火坡\nH稳定主炮  Z/X调角")
	_make_finish_flag(root, Vector2(level_finish_x - 150.0, 212.0))


func _make_sign(root: Node, pos: Vector2, text: String) -> void:
	var sign := Node2D.new()
	sign.position = pos
	root.add_child(sign)
	var sprite := Sprite2D.new()
	sprite.texture = SIGN_TEXTURE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = Vector2(0.0, 5.0)
	sprite.z_index = 1
	sign.add_child(sprite)
	var pole := Line2D.new()
	pole.width = 3.0
	pole.default_color = Color(0.12, 0.1, 0.08, 1.0)
	pole.points = PackedVector2Array([Vector2(0, 0), Vector2(0, 72)])
	sign.add_child(pole)
	var board := Polygon2D.new()
	board.color = Color(0.13, 0.16, 0.14, 0.9)
	board.modulate = Color(1.0, 1.0, 1.0, 0.2)
	board.polygon = PackedVector2Array([Vector2(-52, -24), Vector2(52, -24), Vector2(52, 22), Vector2(-52, 22)])
	sign.add_child(board)
	var label := Label.new()
	label.position = Vector2(-48, -22)
	label.size = Vector2(96, 44)
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 10)
	sign.add_child(label)


func _make_finish_flag(root: Node, pos: Vector2) -> void:
	var flag := Node2D.new()
	flag.name = "FinishFlag"
	flag.position = pos
	root.add_child(flag)
	var sprite := Sprite2D.new()
	sprite.texture = FLAG_TEXTURE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = Vector2(36.0, 50.0)
	sprite.z_index = 3
	flag.add_child(sprite)
	var pole := Line2D.new()
	pole.width = 4.0
	pole.default_color = Color(0.05, 0.05, 0.045, 1.0)
	pole.points = PackedVector2Array([Vector2.ZERO, Vector2(0, 120)])
	flag.add_child(pole)
	var cloth := Polygon2D.new()
	cloth.color = Color(0.92, 0.18, 0.08, 1.0)
	cloth.polygon = PackedVector2Array([Vector2(0, 0), Vector2(86, 18), Vector2(0, 36)])
	flag.add_child(cloth)
	var label := Label.new()
	label.position = Vector2(-38, -34)
	label.text = "GOAL"
	label.add_theme_font_size_override("font_size", 18)
	flag.add_child(label)


func _create_hud() -> void:
	if _hud_label != null and is_instance_valid(_hud_label):
		return
	var canvas := CanvasLayer.new()
	canvas.name = "LevelHUD"
	add_child(canvas)
	_hud_label = Label.new()
	_hud_label.position = Vector2(18, 18)
	_hud_label.size = Vector2(620, 54)
	_hud_label.add_theme_font_size_override("font_size", 16)
	_hud_label.add_theme_color_override("font_color", Color(0.92, 0.95, 0.88, 1.0))
	canvas.add_child(_hud_label)


func _get_stage_message() -> String:
	var x := _player.global_position.x
	if x < 850.0:
		return "关卡：装甲推进  |  目标：向右突破到红旗  |  C跳跃  J主炮  K机枪  L导弹"
	if x < 1450.0:
		return "跳跃沟：用C压缩负重轮，松开飞过沟底"
	if x < 2550.0:
		return "街区战：建筑是真实物理块，可以撞塌或射碎"
	if x < 3900.0:
		return "坡道火力区：开H稳定主炮，利用W/S抬压炮塔座"
	return "终点碉堡：重型敌车守旗，优先击毁或冲过去"


func _set_hud_text(text: String) -> void:
	if _hud_label == null or text == _last_message:
		return
	_last_message = text
	_hud_label.text = text


func _respawn_player() -> void:
	if _player == null:
		return
	_player.global_position = Vector2(-980.0, 212.0)
	_player.rotation = 0.0
	_player.linear_velocity = Vector2.ZERO
	_player.angular_velocity = 0.0
	if _player.has_method("set_facing_direction"):
		_player.call("set_facing_direction", 1.0)


func _clear_children(path: NodePath) -> void:
	var node := get_node_or_null(path)
	if node == null:
		return
	for child in node.get_children():
		child.queue_free()


func _get_or_make_node(node_name: String) -> Node2D:
	var existing := get_node_or_null("../" + node_name) as Node2D
	if existing != null:
		return existing
	var node := Node2D.new()
	node.name = node_name
	get_parent().add_child(node)
	return node
