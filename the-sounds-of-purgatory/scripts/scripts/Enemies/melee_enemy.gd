class_name MeleeEnemy
extends Enemy

# Sound/VFX hook: the enemy is about to lunge on the next beat
signal windup_started

# Movement settings
# Can change to be faster/slwoer depending on 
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

@export var normal_texture: Texture2D
@export var windup_texture: Texture2D

# States of the AI
enum AIState {
	APPROACH,
	STRAFE,
	WINDUP,
	LUNGE,
	RECOVER
}

var current_state: AIState = AIState.APPROACH
var state_timer: float = 0.0

var orbit_direction: int = 1
var lunge_direction: Vector2 = Vector2.ZERO

# The settings of the enemy type can be found in .tscn 
# under the root enemy node. Can be tweaked to balance
# I am thinking of increasing base speed, but idk 
# - Ethan W.
func _ready() -> void:
	super._ready()
	orbit_direction = -1 if randf() < 0.5 else 1

func _update_ai(delta: float) -> void:
	state_timer -= delta
	
	var to_player := center().direction_to(player.center())
	var distance := center().distance_to(player.center())
	
	sprite.flip_h = player.center().x < center().x
	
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
			
			sprite.texture = normal_texture
			if state_timer <= 0.0:
				if distance <= preferred_distance + 45.0:
					change_state(AIState.STRAFE, randf_range(1.0, 2.0))
				else:
					change_state(AIState.APPROACH)

func change_state(new_state: AIState, duration: float = 0.0) -> void:
		current_state = new_state
		state_timer = duration
		
		if new_state == AIState.WINDUP:
			# Visual warning before lunging. 
			# Enemy has attack sprite
			sprite.texture = windup_texture
			windup_started.emit()
		
		else:
			sprite.modulate = normal_modulate
			
func _on_beat_occurred(_beat:int, _bar:int) -> void:
	match current_state:
		AIState.WINDUP:
			change_state(AIState.LUNGE, lunge_duration)
