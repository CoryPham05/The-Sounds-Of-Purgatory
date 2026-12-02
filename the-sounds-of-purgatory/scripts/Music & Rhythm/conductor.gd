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
