class_name MinionEnemy
extends Enemy

# Movement
@export var speed: float = 145.0

func _update_ai(_delta: float) -> void:
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		return
		
	var to_player := global_position.direction_to(player.global_position)
	
	velocity = to_player * speed
	
	sprite.flip_h = player.global_position.x < global_position.x
