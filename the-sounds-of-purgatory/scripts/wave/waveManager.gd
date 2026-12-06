class_name WaveManager
extends Node

@export var wave_list: Array[Wave] 

var current_wave_index: int = 0
var current_wave: Wave

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$SpawnTimer.timeout.connect(_spawn_enemy)
	$SubwaveTimer.timeout.connect(_end_wave)
	
func _spawn_enemy() -> void:
	pass
	
# Called automatically when last subwave timer ends
# May be called for other reasons (i.e, boss died -> force wave to end perhaps)
func _end_wave() -> void:
	pass




# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
