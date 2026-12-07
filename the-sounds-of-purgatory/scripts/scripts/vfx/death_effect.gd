extends Node2D

@onready var particles: GPUParticles2D = $GPUParticles2D
@onready var free_timer: Timer = $FreeTimer

func _ready() -> void:
	# delete effect when timer ends
	free_timer.timeout.connect(queue_free)
	particles.emitting = true
	free_timer.start()
