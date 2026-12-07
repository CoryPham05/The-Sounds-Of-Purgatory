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
		print("Collected heart id=", get_instance_id(), " from body=", body.name)
		RunProgress.collect_heart_half()
		queue_free()
