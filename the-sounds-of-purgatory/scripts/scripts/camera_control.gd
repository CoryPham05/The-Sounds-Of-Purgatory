extends Camera2D


@export var pan: float = 0.25
@export var smooth_speed: float = 5.0

var shake_offset: Vector2 = Vector2.ZERO

var pan_offset: Vector2 = Vector2.ZERO


func _process(delta: float) -> void:
	# mouse dist
	var mouse_pos = get_local_mouse_position()

	# Calculate camera offset towards mouse
	var target_offset = mouse_pos * pan

	pan_offset = pan_offset.lerp(target_offset, smooth_speed * delta)
	offset = pan_offset + shake_offset
