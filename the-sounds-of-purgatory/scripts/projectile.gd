extends Area2D

var speed: float = 650.0
var damage: float = 15.0
var remaining_pierce: int = 1
# set by player when projectile enters tree
var grade: TimingJudge.TimingGrade = TimingJudge.TimingGrade.GOOD

@export var perfect_texture: Texture2D
@export var miss_texture: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	match grade:
		TimingJudge.TimingGrade.PERFECT:
			if perfect_texture:
				sprite.texture = perfect_texture
		TimingJudge.TimingGrade.MISS:
			if miss_texture:
				sprite.texture = miss_texture
	speed = PlayerStats.projectile_speed

	if damage <= 0.0:
		damage = PlayerStats.projectile_damage

	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += transform.x * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
		remaining_pierce -= 1
		if remaining_pierce <= 0:
			queue_free()
