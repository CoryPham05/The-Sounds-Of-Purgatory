class_name SummonerEnemy
extends Enemy

# Sound/VFX hook: emitted when minions are summoned
signal summoned

# Movement Settings
@export var speed: float = 80.0
@export var preferred_distance: float = 450.0
@export var distance_tolerance: float = 40.0

# Summon Settings
@export var minion_scene: PackedScene
# Can increase/decrease if it is too powerful
# or too weak
@export var max_minions: int = 4
# Can also decrease this and make the summon time faster?
@export var minions_per_summon: int = 2

# Music part
@export var beats_between_summons: int = 4

enum AIState {
	APPROACH,
	PREPARE_SUMMON,
	SUMMON,
	RECOVER
}

var current_state: AIState = AIState.APPROACH

var beats_until_summon: int = 0
var beats_until_next_summon: int = 0
var summoned_minions: Array[Node2D] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()

func _update_ai(_delta: float) -> void:
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		return
	
	var direction := center().direction_to(player.center())
	var distance:= center().distance_to(player.center())
	
	if distance > preferred_distance + distance_tolerance:
		velocity = direction * speed
	elif distance < preferred_distance - distance_tolerance:
		velocity = -direction * speed
	else:
		velocity = Vector2.ZERO

func _on_beat_occurred(_beat: int, _bar: int) -> void:
	match current_state:
		
		AIState.APPROACH:
			if _can_summon():
				current_state = AIState.PREPARE_SUMMON
				beats_until_summon = 1
				# Change to the summon sprite whenever that gets made
				sprite.modulate = Color(17.27, 12.053, 0.0, 1.0)
		
		AIState.PREPARE_SUMMON:
			beats_until_summon -= 1
			
			if beats_until_summon <= 0: 
				current_state = AIState.SUMMON
				summon_minions()
				
				current_state = AIState.RECOVER
				beats_until_next_summon = beats_between_summons
				sprite.modulate = normal_modulate
				
		AIState.RECOVER:
			beats_until_next_summon -=1
			
			if beats_until_next_summon <= 0:
				current_state = AIState.APPROACH


func _can_summon() -> bool:
	_clean_minion_list()
	return (minion_scene != null and summoned_minions.size() < max_minions)


func summon_minions() -> void:
	if not _can_summon():
		return
		
	var available_slots := max_minions - summoned_minions.size()
	var summon_count := mini(minions_per_summon, available_slots)
	if summon_count > 0:
		summoned.emit()
	
	for i in range(summon_count):
		var minion := minion_scene.instantiate() as Node2D
		if minion == null:
			continue
			
		var offset := Vector2(randf_range(-35.0, 35.0), randf_range(-35.0, 35.0))
		
		minion.global_position = global_position + offset
		
		get_tree().current_scene.add_child(minion)
		

		summoned_minions.append(minion)	


func _clean_minion_list() -> void:
	summoned_minions = summoned_minions.filter(func(minion): return is_instance_valid(minion))
