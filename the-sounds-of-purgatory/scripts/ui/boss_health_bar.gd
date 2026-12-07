class_name BossHealthBar
extends Control

@export_group("Fill In")
@export var fill_duration: float = 0.6

@export_group("Drain")
@export var drain_delay: float = 0.4
@export var drain_duration: float = 0.3

@export_group("Shake") # scales with damage taken
@export var shake_strength_per_damage: float = 0.3
@export var max_shake_strength: float = 20.0

@export var shake_duration_per_damage: float = 0.01
@export var min_shake_duration: float = 0.1
@export var max_shake_duration: float = 0.6

var boss: Enemy = null
var fill_tween: Tween = null
var drain_tween: Tween = null

var shake_strength: float = 0.0
var shake_duration: float = 0.0
var shake_time_left: float = 0.0


@onready var content: Control = $Content

# drain_bar: back bar that shows how much damage gets drained
# bar: real-time health bar
@onready var drain_bar: ProgressBar = $Content/DrainBar
@onready var bar: ProgressBar = $Content/DrainBar/Bar


func _ready() -> void:
	visible = false


func _process(delta: float) -> void:
	update_shake(delta)


# show bar and track enemy
func track(new_boss: Enemy) -> void:
	boss = new_boss
	bar.max_value = boss.max_hp
	drain_bar.max_value = boss.max_hp
	boss.hit.connect(_on_boss_hit)
	boss.enemy_death.connect(_on_boss_death)
	visible = true
	play_fill_in()


func play_fill_in() -> void:
	# fill in animation
	if not is_instance_valid(boss):
		return
	bar.value = 0.0
	drain_bar.value = 0.0
	fill_tween = create_tween().set_parallel()
	fill_tween.tween_property(bar, "value", boss.hp, fill_duration)
	fill_tween.tween_property(drain_bar, "value", boss.hp, fill_duration)


func _on_boss_hit(damage: float, _hit_pos: Vector2) -> void:
	if not is_instance_valid(boss):
		visible = false
		return
	if fill_tween and fill_tween.is_valid():
		# kill fill-in animation
		fill_tween.kill()
		drain_bar.value = boss.hp + damage
	bar.value = maxf(boss.hp, 0.0)
	
	# back bar catches up with the front bar after a short wait,
	# new hits restart wait
	if drain_tween and drain_tween.is_valid():
		drain_tween.kill()
	drain_tween = create_tween()
	drain_tween.tween_interval(drain_delay)
	drain_tween.tween_property(drain_bar, "value", bar.value, drain_duration)
	
	shake(
		minf(damage * shake_strength_per_damage, max_shake_strength),
		clampf(damage * shake_duration_per_damage, min_shake_duration, max_shake_duration),
	)


func _on_boss_death(_enemy: Enemy) -> void:
	boss = null
	visible = false
	shake_time_left = 0.0
	content.position = Vector2.ZERO


func shake(strength: float, duration: float) -> void:
	# weaker shake does not override a stronger one
	if strength < current_shake_strength():
		return
	shake_strength = strength
	shake_duration = duration
	shake_time_left = duration


func current_shake_strength() -> float:
	if shake_time_left <= 0.0 or shake_duration <= 0.0:
		return 0.0
	return shake_strength * shake_time_left / shake_duration


func update_shake(delta: float) -> void:
	if shake_time_left <= 0.0:
		content.position = Vector2.ZERO
		return
	shake_time_left -= delta
	var direction := Vector2.RIGHT.rotated(randf() * TAU)
	content.position = direction * randf() * current_shake_strength()
