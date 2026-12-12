extends Area2D
## 敌人子弹：飞得慢，只伤害主角；被玩家子弹击中时两者一起消失。

const SPEED := 110.0
const LIFETIME := 3.0

var move_dir := Vector2.DOWN


func _ready() -> void:
	add_to_group("bullets")
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	get_tree().create_timer(LIFETIME).timeout.connect(queue_free)


func set_direction(dir: Vector2) -> void:
	move_dir = dir.normalized()


func _physics_process(delta: float) -> void:
	position += move_dir * SPEED * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage()
		queue_free()
	else:
		# 撞到地面或平台就消失
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	# 与玩家子弹对射消除
	if area.has_method("be_shot_down"):
		area.be_shot_down()
		queue_free()


func be_shot_down() -> void:
	queue_free()
