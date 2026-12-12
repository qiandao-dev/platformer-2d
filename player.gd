extends CharacterBody2D
## 玩家：移动、二段跳、射击、头顶 3 格血条。
## 移动 方向键/A/D，跳跃 空格/↑/W/Z/J，射击 K/X。

signal fell_out
signal hp_depleted

const SPEED := 200.0
const JUMP_VELOCITY := -420.0
const GRAVITY := 1200.0
const SHOOT_COOLDOWN := 0.25
const MAX_HP := 3
const HIT_INVULN := 0.5

const BULLET_SCENE := preload("res://bullet.tscn")
const JUMP_SOUND := preload("res://audio/jump.wav")
const SHOOT_SOUND := preload("res://audio/shoot.wav")
const HURT_SOUND := preload("res://audio/hurt.wav")

var start_position: Vector2
var checkpoint: Vector2
var facing := 1.0
var shoot_timer := 0.0
var jumps_left := 2
var hp := MAX_HP
var invuln := 0.0
var bullet_speed := 150.0
var max_bullets := 1
var hp_pips: Array[Polygon2D] = []

var jump_sound: AudioStreamPlayer
var shoot_sound: AudioStreamPlayer
var hurt_sound: AudioStreamPlayer


func _ready() -> void:
	add_to_group("player")
	start_position = position
	checkpoint = position
	_ensure_action("move_left", [KEY_LEFT, KEY_A])
	_ensure_action("move_right", [KEY_RIGHT, KEY_D])
	_ensure_action("jump", [KEY_SPACE, KEY_UP, KEY_W, KEY_Z, KEY_J])
	_ensure_action("shoot", [KEY_K, KEY_X])

	jump_sound = _make_sound("JumpSound", JUMP_SOUND, -6.0)
	shoot_sound = _make_sound("ShootSound", SHOOT_SOUND, -8.0)
	hurt_sound = _make_sound("HurtSound", HURT_SOUND, -3.0)

	_create_hp_bar()


## 头顶 3 个小血块
func _create_hp_bar() -> void:
	for i in range(MAX_HP):
		var pip := Polygon2D.new()
		pip.polygon = PackedVector2Array([
			Vector2(-6, -2), Vector2(6, -2), Vector2(6, 2), Vector2(-6, 2),
		])
		pip.position = Vector2(-14 + i * 14, -28)
		pip.color = Color(0.95, 0.3, 0.3, 1)
		add_child(pip)
		hp_pips.append(pip)


func _update_hp_bar() -> void:
	for i in range(hp_pips.size()):
		if i < hp:
			hp_pips[i].color = Color(0.95, 0.3, 0.3, 1)
		else:
			hp_pips[i].color = Color(0.22, 0.22, 0.25, 1)


## 被敌人碰到或被子弹打中：扣 1 血，血空则通知关卡扣一次机会
func take_damage() -> void:
	if invuln > 0.0 or hp <= 0:
		return
	invuln = HIT_INVULN
	hurt_sound.play()
	hp -= 1
	_update_hp_bar()

	if hp <= 0:
		hp = MAX_HP
		_update_hp_bar()
		hp_depleted.emit()


func _make_sound(node_name: String, stream: AudioStream, volume: float) -> AudioStreamPlayer:
	var player := get_node_or_null(node_name) as AudioStreamPlayer
	if player == null:
		player = AudioStreamPlayer.new()
		player.name = node_name
		player.stream = stream
		player.volume_db = volume
		add_child(player)
	return player


## 确保输入动作存在，并绑定物理按键（不受输入法/键盘布局影响）
func _ensure_action(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)


func _physics_process(delta: float) -> void:
	if invuln > 0.0:
		invuln -= delta

	# 重力：不在地面时持续加速下落
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# 左右移动，并记录朝向
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * SPEED
	if direction != 0.0:
		facing = signf(direction)

	# 二段跳：落地回满 2 次，空中还能再跳一次
	if is_on_floor():
		jumps_left = 2
	if Input.is_action_just_pressed("jump") and jumps_left > 0:
		velocity.y = JUMP_VELOCITY
		jumps_left -= 1
		jump_sound.play()

	move_and_slide()

	# 站在地面上就记录为最新检查点，掉下去后从这里重开
	if is_on_floor():
		checkpoint = position

	# 射击：按住连发，有冷却
	shoot_timer -= delta
	if Input.is_action_pressed("shoot") and shoot_timer <= 0.0:
		_shoot()
		shoot_timer = SHOOT_COOLDOWN

	# 掉出关卡下方：通知关卡扣一次机会，由关卡送回检查点
	if position.y > 400.0:
		fell_out.emit()


func _shoot() -> void:
	# 屏幕内玩家子弹数量达到上限就不再发射
	var alive := get_tree().get_nodes_in_group("player_bullets").size()
	if alive >= max_bullets:
		return

	shoot_sound.play()
	var bullet := BULLET_SCENE.instantiate()
	bullet.direction = facing
	bullet.speed = bullet_speed
	bullet.position = position + Vector2(facing * 20.0, 0.0)
	# 子弹交给场景根节点管理，不跟着玩家移动
	get_parent().add_child(bullet)


## 被碰后撤回检查点，但不清空血量
func retreat_to_checkpoint() -> void:
	position = checkpoint
	velocity = Vector2.ZERO


## 回到最近检查点、清空速度、血条回满
func reset_to_checkpoint() -> void:
	position = checkpoint
	velocity = Vector2.ZERO
	hp = MAX_HP
	invuln = 0.0
	_update_hp_bar()


func set_checkpoint(pos: Vector2) -> void:
	checkpoint = pos
