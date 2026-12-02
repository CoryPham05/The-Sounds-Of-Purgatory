extends Line2D

@export var starting_distance: float = 200.0
@export var ending_distance: float = 90.0

var current_distance: float = starting_distance
var shrink_speed: float
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	shrink_speed = (starting_distance - ending_distance) * Conductor.current_tempo / 60

# Called every frame. 'delta' is the elapsed time since the previous frame.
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
