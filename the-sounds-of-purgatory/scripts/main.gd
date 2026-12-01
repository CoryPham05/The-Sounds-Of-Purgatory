extends Node2D

@export var enemy_scenes: Array[PackedScene] = []
@export var spawn_dist: float = 650.0
@export var wave_timer: float = 50.0 

var time_remaining: float

@onready var player: CharacterBody2D = $Player
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var health_label: Label = $HUD/HealthBar/HealthLabel
@onready var exp_bar: ProgressBar = $HUD/ExpBar
@onready var exp_label: Label = $HUD/ExpBar/ExpLabel
@onready var timer_label: Label = $HUD/TimerLabel

func _ready() -> void:
	time_remaining = wave_timer
	$SpawnTimer.timeout.connect(timeout)
	
	if is_instance_valid(player):
		player.health_change.connect(health_change)
		player.death.connect(dead)
		player.exp_changed.connect(_on_player_exp_changed)
		player.leveled_up.connect(_on_player_leveled_up)
		health_change(player.hp, player.max_hp)
		_on_player_exp_changed(player.current_exp, 
		player.exp_to_next_level, player.level)

func _process(delta: float) -> void:
	if time_remaining > 0.0 and is_instance_valid(player):
		time_remaining = maxf(0.0, time_remaining - delta)
		update_timer_ui()
		
		if time_remaining == 0.0:
			wave_finish()

func timeout() -> void:
	if enemy_scenes.is_empty() or not is_instance_valid(player):
		return
	
	var chosen_scene: PackedScene = enemy_scenes.pick_random()
	var enemy := chosen_scene.instantiate()
	var random_angle := randf() * TAU
	var spawn_diff := Vector2.RIGHT.rotated(random_angle) * spawn_dist
	enemy.global_position = player.global_position + spawn_diff
	add_child(enemy)

func health_change(current_hp: float, max_hp: float) -> void:
	health_bar.max_value = max_hp
	health_bar.value = clampf(current_hp, 0.0, max_hp)
	health_label.text = "%d/%d" % [roundi(clampf(current_hp, 0.0, max_hp)), roundi(max_hp)]

func _on_player_exp_changed(exp_val: float, needed_exp: float, current_lvl: int) -> void:
	exp_bar.max_value = needed_exp
	exp_bar.value = clampf(exp_val, 0.0, needed_exp)
	exp_label.text = "EXP: %.0f / %.0f (Lv. %d)" % [exp_val, needed_exp, current_lvl]

func _on_player_leveled_up(new_level: int) -> void:
	# cards shown here
	print("Leveled up to %d!" % new_level)
	
func update_timer_ui() -> void:
	var total_seconds := ceili(time_remaining)
	var minutes := floori(total_seconds / 60.0)
	var seconds := total_seconds % 60
	timer_label.text = "Survive: %02d:%02d" % [minutes, seconds]

func dead() -> void:
	$SpawnTimer.stop()
	timer_label.text = "YOU DIED"

func wave_finish() -> void:
	$SpawnTimer.stop()
	get_tree().call_group("enemies", "queue_free")
	timer_label.text = "WAVE COMPLETE!"
