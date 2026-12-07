class_name RangedBoss
extends Enemy

# Movement Settings
@export var move_speed: float = 150
@export var preferred_distance: float = 450.0
@export var distance_tolerance: float = 50.0
@export var strafe_speed: float = 250.0

# projectile settings
@export var projectile_scene: PackedScene
@export var projectile_spawn_distance: float = 35.0

# Attack settings
@export var fan_projectile_count: int 5
@export var fan_spread degrees: float = 50.0
@export radial_projectile_count: int = 12

# Timing
@export var telegraph_duration: float = 1.5
@export var recovery_beats: int = 2

enum BossState {
	APPROACH,
	STRAFE,
	TELEGRAPH,
	RECOVERY
}

var current_state: BossState = BossState.APPROACH
var state_timer: float = 0.0
var beats_remaining: int = 0

var orbit_direction: int = 1
var next_attack_is_fan: bool = true


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	orbit_direction = -1 if randf() < 0.5 else 1
	
func _update_ai(delta: float) -> void:
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		return
		
	state_timer -= delta
	
	var direction := center().direction_to(player.center())
	var distance := center().distance_to(player.center())
	
	sprite.flip_h = player.center().x < center().x
	
	match current_state:
		BossState.APPROACH:
			velocity = direction * movespeed


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
