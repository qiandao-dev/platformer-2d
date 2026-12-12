extends Area2D
## 装甲敌人：要挨 3 发子弹才死；普通敌人一发就倒。

signal hit_player
signal died

const MAX_HP := 3

var hp := MAX_HP


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_update_visual()


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		hit_player.emit()


## 玩家子弹命中：扣 1 点，3 发才消失
func hit() -> void:
	hp -= 1
	if hp <= 0:
		died.emit()
		queue_free()
	else:
		_update_visual()


## 兼容子弹的 die() 调用
func die() -> void:
	hit()


func _update_visual() -> void:
	var visual := get_node_or_null("Visual") as Polygon2D
	if visual == null:
		return
	var t := float(MAX_HP - hp) / float(MAX_HP - 1)
	visual.color = Color(0.18 + 0.45 * t, 0.55, 0.28, 1)
