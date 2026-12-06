@tool
class_name Subwave
extends Resource

#For debugging. Make subwave_string unique ideally
@export var subwave_name: String

## Length of this subwave in seconds
@export var subwave_length: float = 60.0 
	
@export var spawn_timer: float = 5
@export var enemy_pool: Array[PackedScene] = []
@export var enemy_weights: Array[float] = []

@export var is_boss_subwave: bool = false
@export var boss_enemy: PackedScene
