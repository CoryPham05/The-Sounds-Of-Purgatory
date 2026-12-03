class_name RangedEnemy
extends Enemy

# Movement settings
# Can change to be faster/slwoer depending on 
# pace of the game
@export var speed: float = 90.0
@export var preferred_distance: float = 300.0
@export var distance_tolerance: float = 40.0

# Attack settings
# Change the time to make attacks faster/slower
@export var projectile_scene: PackedScene
@export var beats_between_shots: int = 2

var beats_until_shot: int = 0

# The settings of the enemy type can be found in .tscn 
# under the root enemy node. Can be tweaked to balance.
# For this ranged enemy, the collision damage can be none or low.
# Currently have it at 5 dmg.
# - Ethan W.

func _ready() -> void:
	super._ready()

func _update_ai(delta: float) -> void:
	var to_player := global_position.direction_to(player.global_position)
	var distance := global_position.distance_to(player.global_position)
	
	sprite.flip_h = player.global_position.x < global_position.x
	
	# This is to make the ranged enemy maintain distance
	if distance > preferred_distance + distance_tolerance:
		velocity = to_player * speed
		
	elif distance < preferred_distance - distance_tolerance:
		velocity = -to_player * speed
	
	else: 
		velocity = Vector2.ZERO

func _on_beat_occurred(_beat: int, _bar: int) -> void:
	if not is_instance_valid(player):
		return
		
	var distance := global_position.distance_to(player.global_position)
	
	# Hold yo fire bruv, we can't even see the player!
	if distance > preferred_distance + distance_tolerance:
		return
		
	# We legally cannot fire until the beat goes
	if beats_until_shot > 0:
		beats_until_shot -= 1
		return
	
	# FIRE AWAY!
	var direction := global_position.direction_to(player.global_position)
	shoot(direction)
	
	# Reset the beat cooldown
	beats_until_shot = maxi(beats_between_shots -1, 0)

func shoot(direction: Vector2) -> void:
	if not projectile_scene:
		return
		
	var projectile = projectile_scene.instantiate()
	
	get_tree().current_scene.add_child(projectile)
	
	projectile.global_position = global_position + direction * 30.0
	projectile.setup(direction)
