extends Node

signal beat_occurred(beat:int, bar:int)

@export var musicPlayer:FmodEventEmitter2D

var last_beat_ms:int = 0

var current_beat:int = 0
var current_bar:int = 0
var current_tempo:float = 0.0


func start_music() -> void:
	musicPlayer.autoplay = true
	musicPlayer.play()
	
func stop_music() -> void:
	musicPlayer.stop()

func get_song_position_ms() -> int:
	return musicPlayer.get_timeline_position()

# get the ms of the current nearest beat
func get_nearest_beat_ms() -> float:
	var beat_duration_ms: float = 60000.0 / current_tempo
	var time_since_last_beat: float = get_song_position_ms() - last_beat_ms
	return last_beat_ms + round(time_since_last_beat / beat_duration_ms) * beat_duration_ms

# check if two ms are the same beat
func is_same_beat(a_ms: float, b_ms: float) -> bool:
	var half_beat_ms: float = 30000.0 / current_tempo
	return absf(a_ms - b_ms) < half_beat_ms

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	musicPlayer.timeline_beat.connect(_on_timeline_beat)

func _on_timeline_beat(params: Dictionary):
	current_beat = params["beat"]
	current_bar = params["bar"]
	current_tempo = params["tempo"]
	last_beat_ms = get_song_position_ms()
	
	beat_occurred.emit(current_beat, current_bar)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
