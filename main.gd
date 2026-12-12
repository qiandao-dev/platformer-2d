extends Node2D
## 关卡管理器：5 关、tile 地形、三类敌人、蓝天白云背景、3 条命与面板。

const COIN_SCENE := preload("res://coin.tscn")
const ENEMY_SCENE := preload("res://enemy.tscn")
const SHOOTER_SCENE := preload("res://shooter_enemy.tscn")
const ARMORED_SCENE := preload("res://armored_enemy.tscn")
const BRICK_SCENE := preload("res://brick.tscn")
const FLAG_SCENE := preload("res://flag.tscn")

const COIN_SOUND := preload("res://audio/coin.wav")
const HURT_SOUND := preload("res://audio/hurt.wav")
const DEATH_SOUND := preload("res://audio/death.wav")
const KILL_SOUND := preload("res://audio/kill.wav")
const FALL_SOUND := preload("res://audio/fall.wav")
const BRICK_SOUND := preload("res://audio/brick.wav")
const BGM := preload("res://audio/bgm.wav")

const LEVEL_WIDTH := 1100.0
const GROUND_CENTER_Y := 340.0
const GROUND_THICKNESS := 80.0
const GROUND_TOP := 300.0
const START_POS := Vector2(80, 260)
const TOTAL_LEVELS := 5
const START_LIVES := 3
const HURT_COOLDOWN := 0.6
const TILE_SIZE := 40.0
const CAMERA_Y := 150.0

const GROUND_COLOR := Color(0.46, 0.33, 0.22, 1)
const GROUND_TOP_COLOR := Color(0.62, 0.5, 0.34, 1)
const PLATFORM_COLOR := Color(0.5, 0.36, 0.24, 1)
const PLATFORM_TOP_COLOR := Color(0.66, 0.52, 0.36, 1)
const WALL_COLOR := Color(0.55, 0.52, 0.5, 1)
const SKY_COLOR := Color(0.62, 0.85, 1, 1)
const BASE_BULLET_SPEED := 150.0

# 每关数据：gaps 地面缺口；walls 竖直墙；enemies 含地面/空中巡逻怪；
# shooters 射手炮台；armored 装甲敌人（3 发才死）
const LEVELS := [
	{
		"gaps": [Vector2(620, 700)],
		"platforms": [
			{"pos": Vector2(220, 235), "size": Vector2(120, 16)},
			{"pos": Vector2(380, 190), "size": Vector2(100, 16)},
		],
		"walls": [],
		"coins": [Vector2(140, 280), Vector2(220, 205), Vector2(380, 160), Vector2(550, 280), Vector2(600, 220), Vector2(800, 280), Vector2(950, 280), Vector2(1080, 250), Vector2(360, 230), Vector2(380, 250)],
		"enemies": [Vector2(300, 286), Vector2(500, 286), Vector2(850, 286), Vector2(1050, 286), Vector2(450, 210)],
		"shooters": [Vector2(750, 286)],
		"armored": [],
		"bricks": [],
		"goal": false,
	},
	{
		"gaps": [Vector2(300, 390), Vector2(760, 850)],
		"platforms": [
			{"pos": Vector2(190, 230), "size": Vector2(100, 16)},
			{"pos": Vector2(500, 200), "size": Vector2(120, 16)},
			{"pos": Vector2(880, 240), "size": Vector2(120, 16)},
		],
		"walls": [{"pos": Vector2(700, 245), "size": Vector2(30, 110)}],
		"coins": [Vector2(120, 280), Vector2(190, 200), Vector2(500, 170), Vector2(610, 280), Vector2(880, 210), Vector2(1050, 280), Vector2(520, 250), Vector2(720, 160), Vector2(980, 150), Vector2(250, 180)],
		"enemies": [Vector2(240, 286), Vector2(450, 286), Vector2(620, 286), Vector2(1000, 286), Vector2(350, 200), Vector2(880, 170), Vector2(1050, 200)],
		"shooters": [Vector2(540, 286), Vector2(900, 286)],
		"armored": [Vector2(750, 286)],
		"bricks": [Vector2(560, 150)],
		"goal": false,
	},
	{
		"gaps": [Vector2(220, 310), Vector2(500, 590), Vector2(820, 910)],
		"platforms": [
			{"pos": Vector2(170, 230), "size": Vector2(100, 16)},
			{"pos": Vector2(400, 190), "size": Vector2(100, 16)},
			{"pos": Vector2(640, 230), "size": Vector2(100, 16)},
			{"pos": Vector2(970, 210), "size": Vector2(100, 16)},
		],
		"walls": [{"pos": Vector2(460, 245), "size": Vector2(30, 110)}],
		"coins": [Vector2(150, 280), Vector2(170, 200), Vector2(400, 160), Vector2(640, 200), Vector2(800, 280), Vector2(970, 180), Vector2(480, 240), Vector2(880, 240), Vector2(1040, 200), Vector2(550, 150)],
		"enemies": [Vector2(170, 286), Vector2(360, 286), Vector2(640, 286), Vector2(760, 286), Vector2(950, 286), Vector2(1040, 286), Vector2(300, 180), Vector2(850, 200)],
		"shooters": [Vector2(400, 286), Vector2(1000, 250)],
		"armored": [Vector2(700, 286)],
		"bricks": [Vector2(350, 150), Vector2(640, 170)],
		"goal": false,
	},
	{
		"gaps": [Vector2(180, 280), Vector2(520, 640), Vector2(860, 950)],
		"platforms": [
			{"pos": Vector2(140, 230), "size": Vector2(90, 16)},
			{"pos": Vector2(400, 200), "size": Vector2(100, 16)},
			{"pos": Vector2(700, 190), "size": Vector2(110, 16)},
			{"pos": Vector2(990, 230), "size": Vector2(90, 16)},
		],
		"walls": [{"pos": Vector2(760, 245), "size": Vector2(30, 110)}],
		"coins": [Vector2(100, 280), Vector2(140, 200), Vector2(400, 170), Vector2(700, 160), Vector2(990, 200), Vector2(1080, 280), Vector2(340, 240), Vector2(600, 140), Vector2(800, 150), Vector2(900, 180)],
		"enemies": [Vector2(300, 286), Vector2(450, 286), Vector2(700, 286), Vector2(850, 286), Vector2(990, 286), Vector2(1040, 286), Vector2(250, 180), Vector2(920, 200)],
		"shooters": [Vector2(410, 240), Vector2(660, 286)],
		"armored": [Vector2(480, 180)],
		"bricks": [Vector2(300, 170), Vector2(650, 150), Vector2(990, 170)],
		"goal": false,
	},
	{
		"gaps": [Vector2(350, 450), Vector2(750, 850)],
		"platforms": [
			{"pos": Vector2(250, 230), "size": Vector2(100, 16)},
			{"pos": Vector2(550, 200), "size": Vector2(100, 16)},
			{"pos": Vector2(900, 220), "size": Vector2(100, 16)},
		],
		"walls": [{"pos": Vector2(680, 245), "size": Vector2(30, 110)}],
		"coins": [Vector2(120, 280), Vector2(250, 200), Vector2(550, 170), Vector2(900, 190), Vector2(1060, 280), Vector2(480, 260), Vector2(600, 140), Vector2(820, 230), Vector2(950, 140), Vector2(1040, 150)],
		"enemies": [Vector2(300, 286), Vector2(500, 286), Vector2(620, 286), Vector2(950, 286), Vector2(1080, 286), Vector2(400, 200), Vector2(800, 180)],
		"shooters": [Vector2(150, 286), Vector2(720, 286), Vector2(1040, 250)],
		"armored": [Vector2(550, 286)],
		"bricks": [Vector2(510, 150), Vector2(1000, 170)],
		"goal": true,
	},
]

var platforms_root: Node2D
var coins_root: Node2D
var enemies_root: Node2D
var bricks_root: Node2D
var flags_root: Node2D
var player: CharacterBody2D
var camera: Camera2D
var score_label: Label
var hud_label: Label
var coin_sound: AudioStreamPlayer
var hurt_sound: AudioStreamPlayer
var death_sound: AudioStreamPlayer
var kill_sound: AudioStreamPlayer
var fall_sound: AudioStreamPlayer
var brick_sound: AudioStreamPlayer
var win_panel: CanvasLayer
var win_label: Label
var restart_btn: Button
var quit_btn: Button
var clouds: Array[Node2D] = []

var level_index := 0
var score := 0
var coins_this_level := 0
var total_coins := 0
var lives := START_LIVES
var kills := 0
var hurt_timer := 0.0
var level_clearing := false
var won := false
var game_over := false


func _ready() -> void:
	_ensure_nodes()
	_create_background()
	_create_touch_controls()
	_create_win_panel()
	_load_level(0)


# ---------- 触屏按钮（手机浏览器用） ----------

func _create_touch_controls() -> void:
	if not DisplayServer.is_touchscreen_available():
		return

	var layer := CanvasLayer.new()
	layer.name = "TouchControls"
	layer.layer = 5
	add_child(layer)

	_add_touch_button(layer, "move_left", "<", Vector2(16, 272), Vector2(62, 62))
	_add_touch_button(layer, "move_right", ">", Vector2(86, 272), Vector2(62, 62))
	_add_touch_button(layer, "jump", "^", Vector2(156, 272), Vector2(62, 62))
	_add_touch_button(layer, "shoot", "FIRE", Vector2(556, 272), Vector2(68, 62))


func _add_touch_button(parent: CanvasLayer, action: String, label_text: String, pos: Vector2, size: Vector2) -> void:
	var btn := Button.new()
	btn.text = label_text
	btn.position = pos
	btn.size = size
	btn.modulate.a = 0.75
	btn.add_theme_font_size_override("font_size", 22)
	btn.button_down.connect(func() -> void: Input.action_press(action))
	btn.button_up.connect(func() -> void: Input.action_release(action))
	btn.mouse_exited.connect(func() -> void: Input.action_release(action))
	parent.add_child(btn)


func _process(delta: float) -> void:
	if hurt_timer > 0.0:
		hurt_timer -= delta
	_fix_camera_y()
	_drift_clouds(delta)


## 相机只跟随横向，纵向固定：跳跃时背景不动，地平线贴屏幕底部
func _fix_camera_y() -> void:
	if camera != null and player != null:
		camera.offset.y = CAMERA_Y - player.global_position.y


func _drift_clouds(delta: float) -> void:
	for cloud in clouds:
		cloud.position.x += 9.0 * delta
		if cloud.position.x > 720.0:
			cloud.position.x = -120.0


# ---------- 背景 ----------

func _create_background() -> void:
	var sky_layer := CanvasLayer.new()
	sky_layer.name = "Sky"
	sky_layer.layer = -10
	add_child(sky_layer)

	var sky := ColorRect.new()
	sky.color = SKY_COLOR
	sky_layer.add_child(sky)
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	for pos in [Vector2(110, 56), Vector2(380, 96), Vector2(560, 46), Vector2(250, 132)]:
		var cloud := _make_cloud()
		cloud.position = pos
		sky_layer.add_child(cloud)
		clouds.append(cloud)


func _make_cloud() -> Node2D:
	var cloud := Node2D.new()
	var offsets := [Vector2(-24, 2), Vector2(0, -8), Vector2(24, 4)]
	var radii := [18.0, 25.0, 17.0]
	for i in range(3):
		var part := Polygon2D.new()
		part.polygon = _circle_polygon(radii[i])
		part.color = Color(1, 1, 1, 0.95)
		part.position = offsets[i]
		cloud.add_child(part)
	return cloud


func _circle_polygon(radius: float, segments := 14) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(segments):
		var a := TAU * float(i) / float(segments)
		pts.append(Vector2(cos(a), sin(a)) * radius)
	return pts


# ---------- 初始化 ----------

func _ensure_nodes() -> void:
	platforms_root = _ensure_node2d("Platforms")
	coins_root = _ensure_node2d("Coins")
	enemies_root = _ensure_node2d("Enemies")
	bricks_root = _ensure_node2d("Bricks")
	flags_root = _ensure_node2d("Flags")

	player = get_node_or_null("Player") as CharacterBody2D
	if player != null:
		player.fell_out.connect(_on_player_fell)
		player.hp_depleted.connect(_on_player_hp_depleted)

	var ui_layer := get_node_or_null("UI") as CanvasLayer
	if ui_layer == null:
		ui_layer = CanvasLayer.new()
		ui_layer.name = "UI"
		add_child(ui_layer)

	score_label = ui_layer.get_node_or_null("ScoreLabel") as Label
	if score_label == null:
		score_label = Label.new()
		score_label.name = "ScoreLabel"
		score_label.offset_left = 16.0
		score_label.offset_top = 12.0
		score_label.offset_right = 420.0
		score_label.offset_bottom = 44.0
		ui_layer.add_child(score_label)
	score_label.add_theme_font_size_override("font_size", 18)
	_apply_font(score_label)

	hud_label = Label.new()
	hud_label.name = "RightHud"
	hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ui_layer.add_child(hud_label)
	hud_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	hud_label.offset_left = -340.0
	hud_label.offset_top = 12.0
	hud_label.offset_right = -16.0
	hud_label.offset_bottom = 44.0
	hud_label.add_theme_font_size_override("font_size", 18)
	_apply_font(hud_label)

	coin_sound = _ensure_sound("CoinSound", COIN_SOUND, -4.0)
	hurt_sound = _ensure_sound("HurtSound", HURT_SOUND, -5.0)
	death_sound = _ensure_sound("DeathSound", DEATH_SOUND, -6.0)
	kill_sound = _ensure_sound("KillSound", KILL_SOUND, -4.0)
	fall_sound = _ensure_sound("FallSound", FALL_SOUND, -3.0)
	brick_sound = _ensure_sound("BrickSound", BRICK_SOUND, -3.0)

	_ensure_bgm()

	camera = player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.limit_right = int(LEVEL_WIDTH)


func _ensure_node2d(node_name: String) -> Node2D:
	var node := get_node_or_null(node_name) as Node2D
	if node == null:
		node = Node2D.new()
		node.name = node_name
		add_child(node)
	return node


func _ensure_sound(node_name: String, stream: AudioStream, volume: float) -> AudioStreamPlayer:
	var s := get_node_or_null(node_name) as AudioStreamPlayer
	if s == null:
		s = AudioStreamPlayer.new()
		s.name = node_name
		s.stream = stream
		s.volume_db = volume
		add_child(s)
	return s


## 用系统中文字体，避免默认字体显示方块
func _apply_font(control: Control) -> void:
	if control == null:
		return
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei", "SimHei", "sans-serif"])
	control.add_theme_font_override("font", font)


func _create_win_panel() -> void:
	win_panel = CanvasLayer.new()
	win_panel.name = "WinPanel"
	win_panel.layer = 10
	add_child(win_panel)

	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.04, 0.08, 0.88)
	win_panel.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	win_label = Label.new()
	win_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	win_label.add_theme_font_size_override("font_size", 26)
	_apply_font(win_label)
	win_panel.add_child(win_label)
	win_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	win_label.offset_bottom = -90.0

	restart_btn = Button.new()
	restart_btn.text = "重新开始"
	restart_btn.position = Vector2(190, 252)
	restart_btn.size = Vector2(120, 44)
	restart_btn.add_theme_font_size_override("font_size", 18)
	_apply_font(restart_btn)
	restart_btn.pressed.connect(_restart_game)
	win_panel.add_child(restart_btn)

	quit_btn = Button.new()
	quit_btn.text = "结束游戏"
	quit_btn.position = Vector2(330, 252)
	quit_btn.size = Vector2(120, 44)
	quit_btn.add_theme_font_size_override("font_size", 18)
	_apply_font(quit_btn)
	quit_btn.pressed.connect(_quit_game)
	win_panel.add_child(quit_btn)

	restart_btn.visible = false
	quit_btn.visible = false
	win_panel.visible = false


# ---------- 关卡构建 ----------

func _load_level(index: int) -> void:
	level_index = index
	_clear_level()

	var data: Dictionary = LEVELS[index]
	_build_ground(data["gaps"])

	for p in data["platforms"]:
		_build_box(p["pos"], p["size"], PLATFORM_COLOR, true, PLATFORM_TOP_COLOR)

	for wall in data["walls"]:
		_build_box(wall["pos"], wall["size"], WALL_COLOR, true)

	coins_this_level = 0
	total_coins = data["coins"].size()
	for pos in data["coins"]:
		var coin := COIN_SCENE.instantiate()
		coin.position = pos
		coin.collected.connect(_on_coin_collected)
		coins_root.add_child(coin)

	for pos in data["enemies"]:
		var enemy := ENEMY_SCENE.instantiate()
		enemy.position = pos
		enemy.hit_player.connect(_on_enemy_hit)
		enemy.died.connect(_on_enemy_killed)
		enemies_root.add_child(enemy)

	for pos in data["shooters"]:
		var shooter := SHOOTER_SCENE.instantiate()
		shooter.position = pos
		shooter.hit_player.connect(_on_enemy_hit)
		shooter.died.connect(_on_enemy_killed)
		enemies_root.add_child(shooter)

	for pos in data["armored"]:
		var armored := ARMORED_SCENE.instantiate()
		armored.position = pos
		armored.hit_player.connect(_on_enemy_hit)
		armored.died.connect(_on_enemy_killed)
		enemies_root.add_child(armored)

	for pos in data["bricks"]:
		var brick := BRICK_SCENE.instantiate()
		brick.position = pos
		bricks_root.add_child(brick)

	if data["goal"]:
		var flag := FLAG_SCENE.instantiate()
		flag.position = Vector2(1040, GROUND_TOP)
		flag.reached.connect(_on_goal_reached)
		flags_root.add_child(flag)

	player.position = START_POS
	player.velocity = Vector2.ZERO
	player.set_checkpoint(START_POS)
	_update_hud()


func _clear_level() -> void:
	for root in [platforms_root, coins_root, enemies_root, bricks_root, flags_root]:
		for child in root.get_children():
			child.free()
	for bullet in get_tree().get_nodes_in_group("bullets"):
		bullet.free()


## 把 [0, LEVEL_WIDTH] 按缺口切成若干地面段
func _build_ground(gaps: Array) -> void:
	var segments := [Vector2(0, LEVEL_WIDTH)]
	for gap in gaps:
		var next_segments := []
		for seg in segments:
			if gap.y <= seg.x or gap.x >= seg.y:
				next_segments.append(seg)
				continue
			if gap.x > seg.x:
				next_segments.append(Vector2(seg.x, gap.x))
			if gap.y < seg.y:
				next_segments.append(Vector2(gap.y, seg.y))
		segments = next_segments

	for seg in segments:
		var width: float = seg.y - seg.x
		if width <= 0.0:
			continue
		var center_x: float = (seg.x + seg.y) / 2.0
		_build_box(Vector2(center_x, GROUND_CENTER_Y), Vector2(width, GROUND_THICKNESS), GROUND_COLOR, false, GROUND_TOP_COLOR)


## 把一块矩形切成 40px tile；breakable 的可被上升顶碎
func _build_box(center: Vector2, size: Vector2, color: Color, breakable: bool, top_color := Color(0, 0, 0, 0)) -> void:
	var cols := maxi(1, int(ceil(size.x / TILE_SIZE)))
	var rows := maxi(1, int(ceil(size.y / TILE_SIZE)))
	var cw := size.x / cols
	var ch := size.y / rows
	var left := center.x - size.x / 2.0
	var top := center.y - size.y / 2.0

	for row in range(rows):
		for col in range(cols):
			var c := _tile_color(color, top_color, row)
			var tile_pos := Vector2(left + cw * (col + 0.5), top + ch * (row + 0.5))
			_make_tile(tile_pos, Vector2(cw, ch), c, breakable)


func _tile_color(body_color: Color, top_color: Color, row: int) -> Color:
	if row == 0 and top_color.a > 0.0:
		return top_color
	return body_color


func _make_tile(center: Vector2, size: Vector2, color: Color, breakable: bool) -> void:
	var body := StaticBody2D.new()
	body.position = center

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)

	var hw := size.x / 2.0
	var hh := size.y / 2.0
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-hw, -hh), Vector2(hw, -hh),
		Vector2(hw, hh), Vector2(-hw, hh),
	])
	visual.color = color
	body.add_child(visual)

	if breakable:
		var sensor := Area2D.new()
		var sensor_shape := CollisionShape2D.new()
		var sensor_rect := RectangleShape2D.new()
		sensor_rect.size = size
		sensor_shape.shape = sensor_rect
		sensor.add_child(sensor_shape)
		body.add_child(sensor)
		sensor.body_entered.connect(_on_tile_touched.bind(body))

	platforms_root.add_child(body)


## 玩家上升撞到可破坏 tile：碎成小块，露出缺口
func _on_tile_touched(touched_by: Node2D, tile: StaticBody2D) -> void:
	if won or game_over:
		return
	if touched_by is CharacterBody2D and touched_by.velocity.y < -60.0:
		_spawn_debris(tile.position, Color(0.6, 0.55, 0.65, 1))
		brick_sound.play()
		tile.queue_free()


func _spawn_debris(center: Vector2, color: Color) -> void:
	for i in range(4):
		var piece := Polygon2D.new()
		var s := 5.0
		piece.polygon = PackedVector2Array([
			Vector2(-s, -s), Vector2(s, -s), Vector2(s, s), Vector2(-s, s),
		])
		piece.color = color
		piece.position = center + Vector2(randf_range(-8, 8), randf_range(-8, 8))
		platforms_root.add_child(piece)

		var tween := piece.create_tween()
		tween.set_parallel(true)
		tween.tween_property(piece, "position", piece.position + Vector2(randf_range(-40, 40), randf_range(-50, -10)), 0.4)
		tween.tween_property(piece, "modulate:a", 0.0, 0.4)
		tween.chain().tween_callback(piece.queue_free)


# ---------- 事件 ----------

func _on_coin_collected() -> void:
	coin_sound.play()
	score += 1
	coins_this_level += 1

	# 每累计 5 个金币：子弹速度 +20%，屏幕上可同时存在的子弹 +1
	if score % 5 == 0 and player != null:
		player.bullet_speed *= 1.2
		player.max_bullets += 1

	_update_hud()

	if coins_this_level >= total_coins and not won and not game_over and not level_clearing and level_index < TOTAL_LEVELS - 1:
		level_clearing = true
		score_label.text = "第 %d 关完成！" % (level_index + 1)
		await get_tree().create_timer(0.8).timeout
		level_clearing = false
		_load_level(level_index + 1)


func _on_enemy_hit() -> void:
	if won or game_over or hurt_timer > 0.0:
		return
	if player == null:
		return
	hurt_timer = HURT_COOLDOWN
	player.take_damage()
	player.retreat_to_checkpoint()


func _on_player_fell() -> void:
	_player_died(true)


func _on_player_hp_depleted() -> void:
	_player_died(false)


func _player_died(fell: bool) -> void:
	if won or game_over:
		return
	if hurt_timer > 0.0:
		return
	hurt_timer = HURT_COOLDOWN
	lives -= 1

	if fell:
		fall_sound.play()
	else:
		death_sound.play()

	if player != null:
		player.reset_to_checkpoint()
	_update_hud()

	if lives <= 0:
		_show_game_over()


func _on_enemy_killed() -> void:
	kills += 1
	kill_sound.play()
	_update_hud()


func _show_game_over() -> void:
	game_over = true
	win_label.text = "游戏结束\n\n金币：%d    击杀：%d\n" % [score, kills]
	restart_btn.visible = true
	quit_btn.visible = true
	win_panel.visible = true
	if player != null:
		player.set_physics_process(false)


func _on_goal_reached() -> void:
	if won or game_over:
		return
	won = true
	win_label.text = "胜利通关！\n\n5 关全部完成\n金币回收：%d / %d\n击杀：%d\n\n按 Enter 重新开始" % [score, _count_total_coins(), kills]
	restart_btn.visible = false
	quit_btn.visible = false
	win_panel.visible = true


func _input(event: InputEvent) -> void:
	if not (won or game_over):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		if key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
			_restart_game()


# ---------- 工具 ----------

func _restart_game() -> void:
	won = false
	game_over = false
	lives = START_LIVES
	score = 0
	kills = 0
	hurt_timer = 0.0
	win_panel.visible = false
	if player != null:
		player.set_physics_process(true)
		player.bullet_speed = BASE_BULLET_SPEED
		player.max_bullets = 1
	_load_level(0)


func _quit_game() -> void:
	get_tree().quit()


## 背景音乐：播完自动重播
func _ensure_bgm() -> void:
	var bgm := get_node_or_null("Bgm") as AudioStreamPlayer
	if bgm == null:
		bgm = AudioStreamPlayer.new()
		bgm.name = "Bgm"
		bgm.stream = BGM
		bgm.volume_db = -14.0
		add_child(bgm)
		bgm.finished.connect(bgm.play)
	if not bgm.playing:
		bgm.play()


func _count_total_coins() -> int:
	var total := 0
	for lv in LEVELS:
		total += lv["coins"].size()
	return total


func _update_hud() -> void:
	if score_label != null:
		score_label.text = "第 %d / %d 关    金币：%d / %d" % [level_index + 1, TOTAL_LEVELS, coins_this_level, total_coins]
	if hud_label != null:
		hud_label.text = "机会：%d    击杀：%d" % [lives, kills]
