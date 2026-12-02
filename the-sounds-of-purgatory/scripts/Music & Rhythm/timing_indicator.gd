extends Line2D

@export var beat_indicator: PackedScene = preload("res://scenes/timing_indicator_beat.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Line2D initialized: ", get_instance_id())
	Conductor.beat_occurred.connect(_on_beat_occurred);
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_beat_occurred(_beat:int, _bar:int):
	print(_beat)
	var beat_instance = beat_indicator.instantiate()
	add_child(beat_instance)
	pass
