extends Line2D

# shot burst grows, dash burst shrinks
enum BurstKind { SHOT, DASH }

@export var beat_indicator: PackedScene = preload("res://scenes/timing_indicator_beat.tscn")

@export var perfect_burst_color: Color = Color("f4e153")
@export var good_burst_color: Color = Color.WHITE
@export var miss_burst_color: Color = Color("e0303a")
@export var perfect_burst_scale: float = 1.4
@export var good_burst_scale: float = 1.2
@export var burst_duration: float = 0.25
@export var burst_width: float = 6.0

var beats: Array[TimingIndicatorBeat] = []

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
	var beat_instance := beat_indicator.instantiate() as TimingIndicatorBeat
	add_child(beat_instance)
	beats.append(beat_instance)
	beat_instance.tree_exited.connect(beats.erase.bind(beat_instance))
	pass

func _on_player_shot_fired(grade: TimingJudge.TimingGrade) -> void:
	# update timing indicator
	var start_scale := _consume_oldest_beat()
	_spawn_hit_burst(grade, BurstKind.SHOT, start_scale)

func _on_player_dashed(grade: TimingJudge.TimingGrade) -> void:
	var start_scale := _consume_oldest_beat()
	_spawn_hit_burst(grade, BurstKind.DASH, start_scale)

func _consume_oldest_beat() -> float:
	if beats.is_empty():
		return 1.0
	var oldest: TimingIndicatorBeat = beats.front()
	if not Conductor.is_same_beat(oldest.get_ms_until_beat(), 0.0):
		return 1.0
	oldest.queue_free()
	return oldest.current_distance / points[2].x

func _spawn_hit_burst(grade: TimingJudge.TimingGrade, kind: BurstKind, start_scale: float) -> void:
	var burst := Line2D.new()
	burst.points = points
	burst.closed = true
	burst.width = burst_width
	burst.scale = Vector2.ONE * start_scale

	var end_scale := 1.0
	match grade:
		TimingJudge.TimingGrade.PERFECT:
			burst.default_color = perfect_burst_color
			end_scale = perfect_burst_scale
		TimingJudge.TimingGrade.GOOD:
			burst.default_color = good_burst_color
			end_scale = good_burst_scale
		TimingJudge.TimingGrade.MISS:
			burst.default_color = miss_burst_color

	if kind == BurstKind.DASH:
		end_scale = 1.0 / end_scale

	add_child(burst)

	var tween := burst.create_tween().set_parallel()
	tween.tween_property(burst, "scale", Vector2.ONE * start_scale * end_scale, burst_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(burst, "modulate:a", 0.0, burst_duration)
	tween.chain().tween_callback(burst.queue_free)
