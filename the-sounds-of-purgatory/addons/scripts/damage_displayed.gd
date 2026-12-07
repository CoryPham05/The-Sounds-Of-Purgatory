extends Node2D

@export var rise_distance: float = 35.0
@export var horizontal_spread: float = 16.0
@export var duration: float = 0.45

@onready var label: Label = $Label

func setup(amount: float) -> void:
	label.text = str(roundi(amount))

	var target_pos := position + Vector2(
		randf_range(-horizontal_spread, horizontal_spread),
		-rise_distance
	)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "position", target_pos, duration)\
		.set_ease(Tween.EASE_OUT)\
		.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 0.0, duration)\
		.set_delay(duration * 0.35)
	tween.chain().tween_callback(queue_free)
