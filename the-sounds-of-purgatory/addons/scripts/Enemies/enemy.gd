class_name Enemy
extends CharacterBody2D

signal hit(damage: float, hit_pos: Vector2)
signal enemy_death(enemy: Enemy)

# Health and Collision
@export var max_hp: float = 50.0
# This is initially set to zero, but enemy type will change it
@export var collision_damage: float = 0.0

#EXP Gain
@export var exp_reward: float = 10.0

# May need to modify how often the damage ticks
@export var damage_interval: float = 0.8
@export var flash_duration: float = 0.2
@export var damage_popup_scene: PackedScene

var hp: float
var player: Player = null
var damage_cd: float = 0.0
var flash_tween: Tween = null
var normal_modulate: Color

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox: Area2D = get_node_or_null("Hitbox")


func _ready() -> void:
	Conductor.beat_occurred.connect(_on_beat_occurred);
	
	hp = max_hp
	player = get_tree().get_first_node_in_group("player") as Player
	
	if sprite: 
		normal_modulate = sprite.modulate


func _physics_process(delta: float) -> void:
	# Upadte the contact damage cooldown
	if damage_cd > 0.0:
		damage_cd = maxf(0.0, damage_cd - delta) 
		
	# Stop if the player is unavailable
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		return
	
	# This is to let the child enemy handle it's own AI behavior
	_update_ai(delta)
	
	move_and_slide()
	
	_handle_contact_damage()


# body center
func center() -> Vector2:
	var c := get_node_or_null("Center") as Node2D
	return c.global_position if c else global_position


func _update_ai(_delta: float) -> void:
	# Base enemy has no specific movement behavior.
	# The pass goes to whatever enemy type it needs to
	pass


# I added this because I thought the ranged and summoner enemy shouldn't 
# damage the player from collision, but could change if end up being
# too weak
func _handle_contact_damage() -> void:
	if collision_damage <= 0.0:
		return
	if damage_cd > 0.0 or not hitbox:
		return
		
	for body in hitbox.get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage(collision_damage)
			damage_cd = damage_interval
			break


func take_damage(damage: float, hit_pos: Vector2 = Vector2.INF) -> void:
	if hit_pos == Vector2.INF:
		# no hit position given, use the body center
		hit_pos = center()
	hp -= damage
	hit.emit(damage, hit_pos)
	flash_hit()
	spawn_damage_popup(damage, hit_pos)

	if hp <= 0.0:
		if is_instance_valid(player) and player.has_method("gain_exp"):
			player.gain_exp(exp_reward)

		kill()


# kills the enemy
func kill() -> void:
	enemy_death.emit(self)
	queue_free()


func spawn_damage_popup(amount: float, spawn_pos: Vector2) -> void:
	if not damage_popup_scene:
		return

	var popup := damage_popup_scene.instantiate()
	popup.global_position = spawn_pos
	get_tree().current_scene.add_child(popup)
	popup.setup(amount)


func flash_hit() -> void:
	if sprite and sprite.material is ShaderMaterial:
		if flash_tween and flash_tween.is_valid():
			flash_tween.kill()
			
		sprite.material.set_shader_parameter("flash_amount", 1.0)
		
		flash_tween = create_tween()
		flash_tween.tween_property(sprite.material, "shader_parameter/flash_amount", 0.0, flash_duration)
		

func _on_beat_occurred(_beat:int, _bar:int) -> void:
	#Runs for each enemy on beat. "beat" cycles from 1-4 inclusive.
	pass;
