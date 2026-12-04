extends Node

@export var death_effect_scene: PackedScene = preload("res://scenes/vfx/death_effect.tscn")

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(node: Node) -> void:
	# enemy does not know vfx exist, vfx observes when the
	# enemy enters the scene and connects itself to the enemy
	# signal.
	if node is Enemy:
		node.enemy_death.connect(spawn_death_effect)

func spawn_death_effect(enemy: Node2D) -> void:
	var effect := death_effect_scene.instantiate()
	effect.global_position = enemy.global_position
	get_tree().current_scene.add_child(effect)
