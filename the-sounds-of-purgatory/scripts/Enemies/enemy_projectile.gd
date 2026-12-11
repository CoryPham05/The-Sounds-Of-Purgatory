extends Area2D

@export var speed: float = 350.0
# Might make this 5 instead to make it less punishing
@export var damage: float = 10.0

@export var starting_speed: float = 150.0
@export var acceleration: float = 250.0
@export var max_speed: float = 1200.0

var current_speed: float = 350.0
var accelerating: bool = false

var direction: Vector2 = Vector2.RIGHT

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func setup(new_direction: Vector2) -> void:
	direction = new_direction.normalized()
	rotation = direction.angle()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if accelerating:
		current_speed += acceleration * delta
		current_speed = min(current_speed, max_speed)
	else:
		current_speed = speed
	
	global_position += direction * current_speed * delta
	
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()

func enable_acceleration(initial_speed: float, acceleration_amount: float, maximum_speed: float) -> void:
	current_speed = initial_speed
	starting_speed = initial_speed
	acceleration = acceleration_amount
	max_speed = maximum_speed
	accelerating = true
