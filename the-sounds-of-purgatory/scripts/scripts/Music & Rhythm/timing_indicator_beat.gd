class_name TimingIndicatorBeat
extends Line2D

@export var starting_distance: float = 200.0
@export var ending_distance: float = 90.0
@export var fade_in_ms: float = 150.0
@export var fade_out_ms: float = 200.0
@export var approach_speed_scale: float = 1.0

var current_distance: float
var shrink_speed: float
var age_ms: float = 0.0

func _ready() -> void:
	var travel := (starting_distance - ending_distance) * approach_speed_scale
	current_distance = ending_distance + travel
	var beat_duration: float = 60.0 / Conductor.current_tempo
	shrink_speed = travel / beat_duration

func get_ms_until_beat() -> float:
	return 60000.0 / Conductor.current_tempo - age_ms

func _process(delta: float) -> void:
	age_ms += delta * 1000.0
	current_distance = maxf(current_distance - shrink_speed * delta, ending_distance)
	clear_points()
	var vector2Array: PackedVector2Array = [
		Vector2(-current_distance, 0),
		Vector2(0, current_distance),
		Vector2(current_distance, 0),
		Vector2(0, -current_distance)
	]
	for vector in vector2Array:
		add_point(vector, -1)

	# don't use song timestamp to avoid bug when song loops - joshua
	var ms_past_beat: float = -get_ms_until_beat()
	if ms_past_beat > 0.0:
		modulate.a = maxf(1.0 - ms_past_beat / fade_out_ms, 0.0)
	else:
		modulate.a = minf(age_ms / fade_in_ms, 1.0)
	if ms_past_beat > maxf(fade_out_ms, PlayerStats.good_window_ms):
		queue_free()
