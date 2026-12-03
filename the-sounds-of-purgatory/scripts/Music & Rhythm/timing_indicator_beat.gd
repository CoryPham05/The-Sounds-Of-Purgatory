extends Line2D

@export var starting_distance: float = 200.0
@export var ending_distance: float = 90.0
@export var approach_speed_scale: float = 1.0

var current_distance: float
var shrink_speed: float

func _ready() -> void:
	current_distance = starting_distance
	var beat_duration := 60.0 / Conductor.current_tempo
	shrink_speed = (starting_distance - ending_distance) / beat_duration * approach_speed_scale

func _process(delta: float) -> void:
	current_distance -= shrink_speed * delta
	clear_points()
	var vector2Array: PackedVector2Array = [
		Vector2(-current_distance, 0),
		Vector2(0, current_distance),
		Vector2(current_distance, 0),
		Vector2(0, -current_distance)
	]
	for vector in vector2Array:
		add_point(vector, -1)
	if current_distance < ending_distance:
		queue_free()
