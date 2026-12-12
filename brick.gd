extends Area2D
## 空中砖块：玩家二段跳撞到就碎，碎块四散，露出缺口。

const PIECE_COLOR := Color(0.72, 0.45, 0.25, 1)


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		_break_apart()


func _break_apart() -> void:
	var parent := get_parent()
	for i in range(4):
		var piece := Polygon2D.new()
		var s := 6.0
		piece.polygon = PackedVector2Array([
			Vector2(-s, -s), Vector2(s, -s), Vector2(s, s), Vector2(-s, s),
		])
		piece.color = PIECE_COLOR
		piece.position = position + Vector2(randf_range(-7, 7), randf_range(-7, 7))
		parent.add_child(piece)

		var tween := piece.create_tween()
		tween.set_parallel(true)
		var offset := Vector2(randf_range(-45, 45), randf_range(-55, -20))
		tween.tween_property(piece, "position", piece.position + offset, 0.4)
		tween.tween_property(piece, "modulate:a", 0.0, 0.4)
		tween.chain().tween_callback(piece.queue_free)

	queue_free()
