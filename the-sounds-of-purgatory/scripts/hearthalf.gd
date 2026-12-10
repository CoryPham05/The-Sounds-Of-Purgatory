extends Area2D

var collected: bool = false


func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if collected:
		return
	if body.is_in_group("player"):
		collected = true
		set_deferred("monitoring", false)
		set_deferred("monitorable", false)
		for shape in get_children():
			if shape is CollisionShape2D or shape is CollisionPolygon2D:
				shape.set_deferred("disabled", true)
		print("Collected heart id=", get_instance_id(), " from body=", body.name)
		RunProgress.collect_heart_half()
		queue_free()
