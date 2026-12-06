class_name MinionEnemy
extends Enemy

# Movement
@export var speed: float = 145.0

func _update_ai(_delta: float) -> void:
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		return
		
	var to_player := center().direction_to(player.center())
	
	velocity = to_player * speed
	
	sprite.flip_h = player.center().x < center().x
