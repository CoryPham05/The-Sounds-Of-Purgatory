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

	area_entered.connect(_on_area_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += transform.x * speed * delta

func _on_area_entered(area: Area2D) -> void:
	if remaining_pierce <= 0:
		# out of pierce
		return

	var enemy := area.get_parent() as Enemy
	if not enemy or area != enemy.hitbox:
		# only the big hitbox, not melee collision hitbox
		return
	enemy.take_damage(damage, global_position)
	remaining_pierce -= 1
	if remaining_pierce <= 0:
		queue_free()
