extends Area2D
## 射手敌人：固定炮台，定期朝玩家发射缓慢子弹；被玩家子弹打中会消失。

signal hit_player
signal died

const ENEMY_BULLET_SCENE := preload("res://enemy_bullet.tscn")
const FIRE_INTERVAL := 2.0
const FIRE_RANGE := 460.0
const PATROL_SPEED := 45.0
const PATROL_DISTANCE := 60.0

var cooldown := 0.0
var player: Node2D
var origin_x := 0.0
var patrol_dir := 1.0


func _ready() -> void:
	origin_x = position.x
	body_entered.connect(_on_body_entered)
	player = get_tree().get_first_node_in_group("player")
	cooldown = randf_range(0.6, 1.4)


func _physics_process(delta: float) -> void:
	# 左右巡逻
	position.x += patrol_dir * PATROL_SPEED * delta
	if position.x >= origin_x + PATROL_DISTANCE:
		position.x = origin_x + PATROL_DISTANCE
		patrol_dir = -1.0
	elif position.x <= origin_x - PATROL_DISTANCE:
		position.x = origin_x - PATROL_DISTANCE
		patrol_dir = 1.0

	cooldown -= delta
	if cooldown <= 0.0:
		cooldown = FIRE_INTERVAL
		_fire()


func _fire() -> void:
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
	if player == null:
		return

	var to_player := player.global_position - global_position
	if to_player.length() > FIRE_RANGE or to_player.length() < 1.0:
		return

	var bullet := ENEMY_BULLET_SCENE.instantiate()
	bullet.position = global_position + to_player.normalized() * 20.0
	bullet.set_direction(to_player.normalized())
	get_parent().add_child(bullet)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		hit_player.emit()


func die() -> void:
	died.emit()
	queue_free()
