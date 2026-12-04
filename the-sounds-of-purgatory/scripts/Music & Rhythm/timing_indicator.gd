extends Line2D

@export var beat_indicator: PackedScene = preload("res://scenes/timing_indicator_beat.tscn")
@export var approach_speed_scale: float = 1.0

func _ready() -> void:
	Conductor.beat_occurred.connect(_on_beat_occurred)

func _process(_delta: float) -> void:
	pass

func _on_beat_occurred(_beat: int, _bar: int) -> void:
	var beat_instance = beat_indicator.instantiate()
	beat_instance.approach_speed_scale = approach_speed_scale
	add_child(beat_instance)
