class_name WaveManager
extends Node

signal wave_done

@export var wave_list: Array[Wave] 
@export var spawn_dist: float = 1100.0

@export var player: Player

var rng = RandomNumberGenerator.new()

var current_wave_index: int = 0
var current_wave: Wave

var current_subwave_index: int = 0
var current_subwave: Subwave

var sum_subwave_weights: float = 100

## Subwave over. Go to next subwave or end wave if needed
func subwave_done() -> void:
	current_subwave_index += 1
	print("waveManager.gd: going to subwave, subwave ", current_subwave_index)
	if (current_subwave_index >= current_wave.subwaves.size()):
		wave_done.emit()
		print("waveManager.gd: Wave done!")
		return
	current_subwave = current_wave.subwaves[current_subwave_index]	
	$SubwaveTimer.start(current_subwave.subwave_length)
	print(current_subwave.subwave_length)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$SpawnTimer.timeout.connect(_spawn_enemy)
	$SubwaveTimer.timeout.connect(subwave_done)
	current_wave_index = 0
	current_wave = wave_list[current_subwave_index]
	
	current_subwave_index = 0
	current_subwave = current_wave.subwaves[current_subwave_index]
	
func _spawn_enemy() -> void:
	var enemy_index = rng.rand_weighted(current_subwave.enemy_weights)
	
	# Copied from previous main
	var enemy := current_subwave.enemy_pool[enemy_index].instantiate()
	var random_angle := randf() * TAU
	var spawn_diff := Vector2.RIGHT.rotated(random_angle) * spawn_dist
	enemy.global_position = player.global_position + spawn_diff
	add_child(enemy)
	pass
	
# Called automatically when last subwave timer ends
# May be called for other reasons (i.e, boss died -> force wave to end perhaps)
func _end_wave() -> void:
	pass




# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
