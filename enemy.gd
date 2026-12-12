extends Area2D
## 敌人：在出生点左右巡逻；玩家碰到发 hit_player；被子弹打中调用 die() 消失。

signal hit_player
signal died

const PATROL_SPEED := 60.0
const PATROL_DISTANCE := 45.0

var origin_x := 0.0
var dir := 1.0


func _ready() -> void:
	origin_x = position.x
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position.x += dir * PATROL_SPEED * delta

	if position.x >= origin_x + PATROL_DISTANCE:
		position.x = origin_x + PATROL_DISTANCE
		dir = -1.0
	elif position.x <= origin_x - PATROL_DISTANCE:
		position.x = origin_x - PATROL_DISTANCE
		dir = 1.0


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		hit_player.emit()


## 被子弹击中：先通知关卡计入击杀，再消失
func die() -> void:
	died.emit()
	queue_free()
