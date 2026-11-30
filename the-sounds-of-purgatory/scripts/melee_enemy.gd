class_name MeleeEnemy
extends Enemy

func _ready() -> void:
	max_hp = 50.0
	collision_damage = 10.0
	exp_reward = 10.0
	super._ready()
