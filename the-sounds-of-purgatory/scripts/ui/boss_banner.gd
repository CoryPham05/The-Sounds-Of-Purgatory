class_name BossBanner
extends Control

@export var open_duration: float = 0.25
@export var close_duration: float = 0.25

@export var text_slide_distance: float = 300.0 # px
@export var text_color: Color = Color(0.9, 0.12, 0.15)

@export var pulse_color: Color = Color.WHITE
@export var pulse_fade_duration: float = 0.25

var banner_tween: Tween = null
var pulse_tween: Tween = null

@onready var strip: Control = $Strip
@onready var label: Label = $Strip/Label


func _ready() -> void:
	visible = false
	label.modulate = text_color
	Conductor.beat_occurred.connect(_on_beat_occurred)


# play full animation (open, hold, close)
func play(duration: float) -> void:
	if banner_tween and banner_tween.is_valid():
		banner_tween.kill()

	# open around center horizontal line
	strip.pivot_offset = strip.size / 2.0
	strip.scale = Vector2(1.0, 0.0)
	label.position.x = text_slide_distance
	visible = true

	var hold_duration := maxf(0.0, duration - open_duration - close_duration)
	banner_tween = create_tween()
	banner_tween.tween_property(strip, "scale", Vector2.ONE, open_duration) \
		.set_trans(Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)
	banner_tween.parallel().tween_property(label, "position:x", 0.0, open_duration) \
		.set_trans(Tween.TRANS_QUAD) \
		.set_ease(Tween.EASE_OUT)
	banner_tween.tween_interval(hold_duration)
	banner_tween.tween_property(strip, "scale", Vector2(1.0, 0.0), close_duration) \
		.set_trans(Tween.TRANS_QUAD) \
		.set_ease(Tween.EASE_IN)
	banner_tween.tween_callback(hide)


func _on_beat_occurred(_beat: int, _bar: int) -> void:
	# pulse
	if not visible:
		return
	if pulse_tween and pulse_tween.is_valid():
		pulse_tween.kill()
	label.modulate = pulse_color
	pulse_tween = create_tween()
	pulse_tween.tween_property(label, "modulate", text_color, pulse_fade_duration)
