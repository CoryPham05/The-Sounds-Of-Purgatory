class_name MeleeBossHazard
extends Area2D

# Sound/VFX hook: the circle goes off
signal exploded

@export var warning_beats: int = 2
@export var damage: float = 20.0

var beats_remaining: int
var activated: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	beats_remaining = warning_beats
	Conductor.beat_occurred.connect(_on_beat_occurred)
	queue_redraw()
	
func _draw() -> void:
	if activated: 
		draw_circle(Vector2.ZERO, 200.0, Color(1.0, 0.1, 0.1, 0.75))
	else:
		draw_circle(Vector2.ZERO, 200.0, Color(1.0, 0.1, 0.1, 0.2))
		draw_arc(Vector2.ZERO, 200.0, 0.0, TAU, 48, Color(1.0, 0.2, 0.2, 1.0), 5.0)

func _on_beat_occurred(_beat: int, _bar: int) -> void:
	if activated:
		return
	
	beats_remaining -= 1
	
	if beats_remaining <= 0:
		explode()
	
func explode() -> void:
	activated = true
	queue_redraw()
	exploded.emit()
	
	for body in get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage(damage)
	
	await get_tree().create_timer(0.25).timeout
	queue_free()
