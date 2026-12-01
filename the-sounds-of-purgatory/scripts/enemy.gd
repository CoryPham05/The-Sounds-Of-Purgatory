class_name Enemy
extends CharacterBody2D

# Movement settings
# Can change to be faster/slower depending on 
# pace of the game
@export var speed: float = 100.0
@export var preferred_distance: float = 190.0
@export var strafe_speed: float = 120.0

# Attack settings
# Change the time to make attacks faster/slwoer
@export var lunge_speed: float = 420.0
@export var windup_duration: float = 0.55
@export var lunge_duration: float = 0.28
@export var recovery_duration: float = 0.8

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
var player: Node2D = null
var damage_cd: float = 0.0
var flash_tween: Tween = null
var normal_modulate: Color

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox: Area2D = get_node_or_null("Hitbox")

func _ready() -> void:
	Conductor.beat_occurred.connect(_on_beat_occurred);
	
	hp = max_hp
	player = get_tree().get_first_node_in_group("player")
	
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
	
	match current_state:
		
		AIState.APPROACH:
			velocity = to_player * speed
			
			if distance <= preferred_distance:
				change_state(AIState.STRAFE, randf_range(1.0, 2.0))

		AIState.STRAFE:
			if distance > preferred_distance + 45.0:
				change_state(AIState.APPROACH)
	
			else:
				var tangent := Vector2(
					-to_player.y,
					to_player.x
				) * orbit_direction
				
				var radial := Vector2.ZERO
				
				if distance < preferred_distance - 35.0:
					radial = -to_player * 0.7
					
				velocity = (tangent + radial).normalized() * strafe_speed
				
				if state_timer <= 0.0:
					lunge_direction = to_player
					change_state(AIState.WINDUP, windup_duration)
					
		AIState.WINDUP:
			velocity = Vector2.ZERO
			
			if state_timer <= 0.0:
				print("Waiting for beat to lunge")
				state_timer = INF
			
		
		AIState.LUNGE:
			velocity = lunge_direction * lunge_speed
			
			if state_timer <= 0.0:
				change_state(AIState.RECOVER, recovery_duration)
			
		AIState.RECOVER:
			velocity = Vector2.ZERO
			
			if state_timer <= 0.0:
				if distance <= preferred_distance + 45.0:
					change_state(AIState.STRAFE, randf_range(1.0, 2.0))
				else:
					change_state(AIState.APPROACH)
		
	move_and_slide()
	
	_handle_contact_damage()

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

func take_damage(damage: float, hit_pos: Vector2 = global_position) -> void:
	hp -= damage
	flash_hit()
	spawn_damage_popup(damage, hit_pos)

	if hp <= 0.0:
		if is_instance_valid(player) and player.has_method("gain_exp"):
			player.gain_exp(exp_reward)
			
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
		
func _on_beat_occurred(beat:int, bar:int) -> void:
	match current_state:
		AIState.WINDUP:
			change_state(AIState.LUNGE, lunge_duration)
