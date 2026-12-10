class_name WaveManager
extends Node

signal wave_done
# fires warning_time seconds before the boss spawns
signal boss_incoming(warning_time: float)
signal boss_spawned(boss: Enemy)
signal ui_time_change(total_seconds: int)

@export var wave_list: Array[Wave] 
@export var spawn_dist: float = 1100.0
# seconds before boss spawns
@export var boss_warning_time: float = 2.5
@export var heart_half_scene: PackedScene

@export var player: Player

var rng = RandomNumberGenerator.new()

## For UI. Timer math does not use these variables
var total_time_in_wave: float
var remaining_time_in_wave: float
var last_displayed_time: int

var current_wave_index: int = 0
var current_wave: Wave

var current_subwave_index: int = 0
var current_subwave: Subwave

var is_currently_boss: bool = false

## Subwave over. Go to next subwave or end wave if needed
func next_subwave() -> void:
	current_subwave_index += 1
	print("wave_manager.gd: going to subwave ", current_subwave_index)
	if (current_subwave_index >= current_wave.subwaves.size()):
		wave_done.emit()
		print("wave_manager.gd: Wave done!")
		current_wave_index += 1
		current_subwave_index = 0
		if current_wave_index >= wave_list.size():
			print("wave_manager.gd: No more waves!")
			return 
		current_wave = wave_list[current_wave_index]
		set_wave_timer()
	current_subwave = current_wave.subwaves[current_subwave_index]	
	
	set_subwave_timers()

	print("Checking if subwave is boss, name ", current_subwave.subwave_name)
	if current_subwave.is_boss_subwave:
		print("Subwave has boss")
		_warn_then_spawn_boss(current_subwave.boss_enemy)
	else:
		print("Subwave does not have boss")

## Set Subwave Length and Spawn Timers
## If Boss Wave, Subwave is infinite until boss dies
func set_subwave_timers():
	if current_subwave.is_boss_subwave:
		$SubwaveTimer.stop()
	else:
		$SubwaveTimer.start(current_subwave.subwave_length)
	$SpawnTimer.wait_time = current_subwave.spawn_timer
	$SpawnTimer.start(current_subwave.spawn_timer)

func set_wave_timer():
	#Sets total_time_in_wave
	_calculate_current_wave_length()
	remaining_time_in_wave = total_time_in_wave
	last_displayed_time = ceili(total_time_in_wave)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#TODO This works, but it makes the timer not accurate. 
	#Doesn't matter for non-debug gameplay
	player.cheat_skip_wave.connect(next_subwave)
	
	current_wave_index = 0
	current_wave = wave_list[current_subwave_index]
	
	current_subwave_index = 0
	current_subwave = current_wave.subwaves[current_subwave_index]
	
	$SpawnTimer.timeout.connect(_spawn_enemy)
	$SubwaveTimer.timeout.connect(next_subwave)
	
	set_subwave_timers()
	set_wave_timer()
	
	if current_subwave.is_boss_subwave:
		# main.gd has not connected the banner and boss bar yet.
		# wait until the scene is ready (fixes boss first wave
		# edge case) - joshua
		_warn_then_spawn_boss.call_deferred(current_subwave.boss_enemy)
		#Stop the timer. Wave ends when boss dies
		$SubwaveTimer.stop()

func _calculate_current_wave_length() -> void:
	total_time_in_wave = 0
	for subwave in current_wave.subwaves:
		#Ignore boss subwaves, since they are infinite length
		if not subwave.is_boss_subwave:
			total_time_in_wave += subwave.subwave_length
		
func _warn_then_spawn_boss(boss_scene: PackedScene) -> void:
	boss_incoming.emit(boss_warning_time)
	# no new enemies while the warning is up
	$SpawnTimer.paused = true
	
	# create timer with process_always=false so pausing pauses it
	await get_tree().create_timer(boss_warning_time, false).timeout
	$SpawnTimer.paused = false
	_spawn_boss(boss_scene)

func _spawn_boss(boss_scene: PackedScene) -> void:
	#From main
	if $SubwaveTimer.timeout.is_connected(next_subwave):
		print("disconnecting")
		$SubwaveTimer.timeout.disconnect(next_subwave)
	print("wave_manager.gd: Boss Spawned!")
	var boss = boss_scene.instantiate()
	boss.global_position = player.global_position + Vector2(400,0)
	add_child(boss)
	boss.enemy_death.connect(_boss_died)
	boss_spawned.emit(boss)
	
func _boss_died(enemy: Enemy):
	# Drop a heart fragment at the boss's position.
	if (heart_half_scene != null) and is_instance_valid(enemy):
		var heart := heart_half_scene.instantiate()
		get_tree().current_scene.call_deferred("add_child", heart)
		heart.global_position = enemy.global_position
	
	# kill every other enemy to clear the field for the next set of waves.
	# the boss is skipped because it is already dying.
	_clear_remaining_enemies.call_deferred(enemy)
	next_subwave()

	if not $SubwaveTimer.timeout.is_connected(next_subwave):
		$SubwaveTimer.timeout.connect(next_subwave)

func _clear_remaining_enemies(defeated_boss: Enemy) -> void:
	for other in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(other) and other != defeated_boss and not other.is_queued_for_deletion():
			other.kill()
			
func _spawn_enemy() -> void:
	if not is_instance_valid(player):
		return
	var enemy_index = rng.rand_weighted(current_subwave.enemy_weights)
	
	# Copied from previous main
	var enemy := current_subwave.enemy_pool[enemy_index].instantiate()
	var random_angle := randf() * TAU
	var spawn_diff := Vector2.RIGHT.rotated(random_angle) * spawn_dist
	enemy.global_position = player.global_position + spawn_diff
	add_child(enemy)
	pass
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#Boss shouldn't have timer show
	#print(remaining_time_in_wave)
	if is_currently_boss or remaining_time_in_wave <= 0:
		return
	remaining_time_in_wave -= delta
	
	var display_time = ceili(remaining_time_in_wave)
	
	if display_time != last_displayed_time:
		last_displayed_time = display_time
		#print("Changing!", display_time)
		ui_time_change.emit(display_time)
