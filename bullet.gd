extends Area2D
## 玩家子弹：水平飞行；打中敌人或与敌人子弹对射时消失。

var direction := 1.0
var speed := 150.0

const LIFETIME := 1.4


func _ready() -> void:
	add_to_group("bullets")
	add_to_group("player_bullets")
	area_entered.connect(_on_area_entered)
	get_tree().create_timer(LIFETIME).timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	position.x += direction * speed * delta


func _on_area_entered(area: Area2D) -> void:
	# 装甲敌人：调用 hit() 扣血，3 发才倒
	if area.has_method("hit"):
		area.hit()
		queue_free()
	# 普通敌人
	elif area.has_method("die"):
		area.die()
		queue_free()
	# 与敌人子弹对射消除；金币等都没有这些方法，子弹继续飞
	elif area.has_method("be_shot_down"):
		area.be_shot_down()
		queue_free()


func be_shot_down() -> void:
	queue_free()
