extends Area2D
## 终点小旗：玩家碰到后发出 reached 信号，由 main.gd 弹出结算。

signal reached


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		reached.emit()
