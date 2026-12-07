extends Node

@export var death_effect_scene: PackedScene = preload("res://scenes/vfx/death_effect.tscn")

@export_group("Screen Shake")
# max displacement in px
@export var hurt_shake_strength: float = 14.0
@export var hurt_shake_duration: float = 0.25

@export_group("Spawn In")
# time enemy takes to spawn in seconds
@export var spawn_in_duration: float = 0.3

var shake_strength: float = 0.0
var shake_duration: float = 0.0
var shake_time_left: float = 0.0


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)

	# player already exists in the tree
	for node in get_tree().get_nodes_in_group("player"):
		_on_node_added(node)


func _process(delta: float) -> void:
	update_shake(delta)


func _on_node_added(node: Node) -> void:
	# enemy does not know vfx exist, vfx observes when the
	# enemy enters the scene and connects itself to the enemy
	# signal.
	if node is Enemy:
		node.enemy_death.connect(spawn_death_effect)
		play_spawn_in(node)
	elif node is Player:
		node.hurt.connect(on_player_hurt)


func spawn_death_effect(enemy: Enemy) -> void:
	var effect := death_effect_scene.instantiate()
	effect.global_position = enemy.center()
	get_tree().current_scene.add_child(effect)


func play_spawn_in(enemy: Enemy) -> void:
	# only scale sprite
	var enemy_sprite := enemy.get_node_or_null("Sprite2D") as Sprite2D
	if not enemy_sprite or spawn_in_duration <= 0.0:
		return

	var full_scale := enemy_sprite.scale
	enemy_sprite.scale = Vector2.ZERO

	# tween belongs to enemy so that it dies when enemy does
	var tween := enemy.create_tween()
	tween.tween_property(enemy_sprite, "scale", full_scale, spawn_in_duration) \
		.set_trans(Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)


func on_player_hurt(_damage: float) -> void:
	shake(hurt_shake_strength, hurt_shake_duration)


func shake(strength: float, duration: float) -> void:
	if strength < current_shake_strength():
		# take stronger shake
		return
	shake_strength = strength
	shake_duration = duration
	shake_time_left = duration


func current_shake_strength() -> float:
	if shake_time_left <= 0.0 or shake_duration <= 0.0:
		return 0.0
	return shake_strength * shake_time_left / shake_duration


func update_shake(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if not camera or not "shake_offset" in camera:
		return

	if shake_time_left <= 0.0:
		camera.shake_offset = Vector2.ZERO
		return

	shake_time_left -= delta
	
	# random direction
	var direction := Vector2.RIGHT.rotated(randf() * TAU)
	camera.shake_offset = direction * randf() * current_shake_strength()
