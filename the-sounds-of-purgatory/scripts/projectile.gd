extends Area2D

var speed: float = 650.0
var damage: float = 15.0
var current_pierce: int = 1

func _set_stats_from_player() -> void:
	speed = PlayerStats.projectile_speed
	if damage <= 0.0:
		damage = PlayerStats.projectile_damage
	current_pierce = PlayerStats.bullet_pierce
func _ready() -> void:
	_set_stats_from_player()

	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += transform.x * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
		current_pierce = current_pierce - 1
		if(current_pierce <= 0):
			queue_free()
