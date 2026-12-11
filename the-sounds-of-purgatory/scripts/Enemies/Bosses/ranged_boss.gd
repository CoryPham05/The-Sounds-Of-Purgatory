class_name RangedBoss
extends Enemy

# Movement Settings
@export var move_speed: float = 500
@export var preferred_distance: float = 450.0
@export var distance_tolerance: float = 200.0
@export var strafe_speed: float = 800.0

# projectile settings
@export var projectile_scene: PackedScene
@export var projectile_spawn_distance: float = 35.0
@export var rapid_fire_projectile_speed: float = 900.0
@export var rapid_fire_projectile_damage: float = 2.0
@export var fan_radial_starting_speed: float = 150.0
@export var fan_radial_acceleration: float = 250.0
@export var fan_radial_max_speed: float = 1200.0

# Attack settings
@export var fan_projectile_count: int = 5
@export var fan_spread_degrees: float = 50.0
@export var radial_projectile_count: int = 30
@export var rapid_fire_duration: float = 2.5


# Timing
@export var recovery_beats: int = 2
@export var rapid_fire_interval: float = 0.15

enum BossState {
	APPROACH,
	STRAFE,
	TELEGRAPH,
	RAPID_FIRE,
	RECOVERY
}

var current_state: BossState = BossState.APPROACH
var state_timer: float = 0.0
var beats_remaining: int = 0

var orbit_direction: int = 1
var next_attack_is_fan: bool = true

var rapid_fire_timer: float = 0.0
var rapid_fire_direction: Vector2 = Vector2.ZERO
var next_attack: int = 0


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
			velocity = direction * move_speed
			
			if distance <= preferred_distance:
				change_state(BossState.STRAFE, 2.0)
		
		BossState.STRAFE:
			var tangent := Vector2(-direction.y, direction.x)
			velocity = tangent * strafe_speed * orbit_direction
			
			if distance > preferred_distance + distance_tolerance:
				change_state(BossState.APPROACH)
			
			elif distance < preferred_distance - distance_tolerance:
				velocity = -direction * move_speed
			
			elif state_timer <= 0.0:
				change_state(BossState.TELEGRAPH)
				sprite.modulate = Color(1.0, 0.5, 0.2)
				
		BossState.TELEGRAPH:
			velocity = Vector2.ZERO
		
		BossState.RAPID_FIRE:
			velocity = Vector2.ZERO
			_update_rapid_fire(delta)
		
		BossState.RECOVERY:
			velocity = Vector2.ZERO
			
func change_state(new_state: BossState, duration: float = 0.0) -> void:
	current_state = new_state
	state_timer = duration
	
func _on_beat_occurred(_beat: int, _bar: int) -> void:
	match current_state:
		BossState.TELEGRAPH:
			match next_attack:
				0:
					fire_fan_attack()
					begin_recovery()
					
				1:
					fire_radial_attack()
					begin_recovery()
				
				2: 
					begin_rapid_fire()
			
			next_attack = (next_attack + 1) % 3
			
		BossState.RECOVERY:
			beats_remaining -= 1
			
			if beats_remaining <= 0:
				orbit_direction *= -1
				change_state(BossState.STRAFE, 2.0)

func fire_fan_attack() -> void:
	if not is_instance_valid(player):
		return
	
	var base_direction := center().direction_to(player.center())
	var count := maxi(fan_projectile_count, 1)
	
	for i in range(count):
		var angle := deg_to_rad(-fan_spread_degrees / 2.0 + fan_spread_degrees * float(i) / float(maxi(count - 1, 1)))
		var direction := base_direction.rotated(angle)
		shoot(direction, -1.0, -1.0, true)
		
func fire_radial_attack() -> void:
	var count := maxi(radial_projectile_count, 1)
	
	for i in range(count):
		var angle := TAU * float(i) / float(count)
		var direction := Vector2.RIGHT.rotated(angle)
		shoot(direction, -1.0, -1.0, true)
		

func begin_rapid_fire() -> void:
	if not is_instance_valid(player):
		begin_recovery()
		return
	
	rapid_fire_timer = rapid_fire_duration
	state_timer = 0.0

	sprite.modulate = Color(1.0, 0.5, 0.1)
	current_state = BossState.RAPID_FIRE


func _update_rapid_fire(delta: float) -> void:
	rapid_fire_timer -= delta
	state_timer -= delta

	if not is_instance_valid(player):
		begin_recovery()
		return

	if state_timer <= 0.0:
		var direction := center().direction_to(player.center())
		shoot(direction, rapid_fire_projectile_speed, rapid_fire_projectile_damage)

		state_timer = rapid_fire_interval

	if rapid_fire_timer <= 0.0:
		begin_recovery()

func begin_recovery() -> void:
	sprite.modulate = normal_modulate
	beats_remaining = recovery_beats
	change_state(BossState.RECOVERY)

func shoot(direction: Vector2, projectile_speed: float = -1.0, projectile_damage: float = -1.0, accelerate: bool = false) -> void:
	if projectile_scene == null:
		return

	var projectile = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)

	projectile.global_position = center() + direction * projectile_spawn_distance
	projectile.setup(direction)

	if projectile_speed > 0.0:
		projectile.speed = projectile_speed

	if projectile_damage >= 0.0:
		projectile.damage = projectile_damage
		
	if accelerate:
		projectile.enable_acceleration(fan_radial_starting_speed, fan_radial_acceleration, fan_radial_max_speed)
