class_name MeleeBoss
extends Enemy

# Sound/VFX hooks: the boss is telegraphing an attack
signal lunge_windup_started
signal slam_windup_started


# Movement 
# I think he gotta be faster or same speed
# as player to be an actual boss. 
@export var move_speed: float = 650.0
@export var quick_speed: float = 750.0
@export var preferred_distance: float = 500.0 
@export var quick_distance: float = 800.0 
@export var strafe_speed: float = 850.0

# Lunge Attak
@export var lunge_speed: float = 1200.0
@export var lunge_duration: float = 0.3
@export var lunge_recovery: float = 0.9

# Ground slam / Area
# The hazard_scene can be replaced by a 
# sprite if wanted, but a red circle lwk good enough
# - Ethan W.
@export var hazard_scene: PackedScene
@export var hazards_per_slam: int = 4
@export var beats_between_slam: int = 4

@export var normal_texture: Texture2D
@export var hazard_texture: Texture2D
@export var lunge_texture: Texture2D

enum BossState {
		APPROACH,
		STRAFE,
		LUNGE_WINDUP,
		LUNGE,
		LUNGE_RECOVERY,
		SLAM_WINDUP,
		SLAM_RECOVERY
}

var current_state: BossState = BossState.APPROACH
var state_timer: float = 0.0

var lunge_direction: Vector2 = Vector2.ZERO
var orbit_direction: int = 1

# Alternate between the lunge and the ground slam
var next_attack_is_lunge: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	orbit_direction = -1 if randf() < 0.5 else 1

func _update_ai(delta: float) -> void:
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		return
	
	state_timer -= delta
	
	var to_player := center().direction_to(player.center())
	var distance := center().distance_to(player.center())
	
	sprite.flip_h = player.center().x < center().x
	
	match current_state:
		BossState.APPROACH:
			if distance <= quick_distance:
				velocity = to_player * move_speed
			else:
				velocity = to_player * quick_speed
			
			if distance <= preferred_distance: 
				change_state(BossState.STRAFE, randf_range(0.5, 0.5))
		
		BossState.STRAFE: 
			var tangent := Vector2(-to_player.y, to_player.x) * orbit_direction
			velocity = tangent * strafe_speed
			
			if distance > preferred_distance + 150.0:
				change_state(BossState.APPROACH)
				
			elif state_timer <= 0.0:
				if next_attack_is_lunge:
					lunge_direction = to_player
					change_state(BossState.LUNGE_WINDUP)
				else: 
					change_state(BossState.SLAM_WINDUP)
				
				next_attack_is_lunge = not next_attack_is_lunge
		
		BossState.LUNGE_WINDUP:
			sprite.texture = lunge_texture
			velocity = Vector2.ZERO
		
		BossState.LUNGE:
			
			velocity = lunge_direction * lunge_speed
			
			if state_timer <= 0.0:
				change_state(BossState.LUNGE_RECOVERY, lunge_recovery)
		
		BossState.LUNGE_RECOVERY:
			sprite.texture = normal_texture
			velocity = Vector2.ZERO
			
			if state_timer <= 0.0:
				change_state(BossState.APPROACH)
			
		BossState.SLAM_WINDUP:
			sprite.texture = hazard_texture
			velocity = Vector2.ZERO
			
		BossState.SLAM_RECOVERY:
			sprite.texture = normal_texture
			velocity = Vector2.ZERO
			
			if state_timer <= 0.0:
				change_state(BossState.APPROACH)
		
func change_state(new_state: BossState, duration: float = 0.0) -> void:
	current_state = new_state
	state_timer = duration

	match new_state:
		BossState.LUNGE_WINDUP:
			lunge_windup_started.emit()
		BossState.SLAM_WINDUP:
			slam_windup_started.emit()

func _on_beat_occurred(_beat: int, _bar: int) -> void:
	match current_state:
		
		BossState.LUNGE_WINDUP:
			change_state(BossState.LUNGE, lunge_duration)
		
		BossState.SLAM_WINDUP:
			summon_ground_hazards()
			change_state(BossState.SLAM_RECOVERY, 1.5)
			
func summon_ground_hazards() -> void: 
	if hazard_scene == null or not is_instance_valid(player):
		return
	
	for i in range(hazards_per_slam):
		var hazard := hazard_scene.instantiate()
		get_tree().current_scene.add_child(hazard)
		
		var offset := Vector2(randf_range(-220.0, 220.0), randf_range(-180.0, 180.0))
		
		hazard.global_position = player.center() + offset
