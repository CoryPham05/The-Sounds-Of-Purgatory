class_name Player
extends CharacterBody2D

signal health_change(current_hp: float, max_hp: float)
signal death
signal hurt(damage: float)
signal exp_changed(current_exp: float, exp_to_next_level: float, current_level: int)
signal leveled_up(new_level: int)
signal shot_fired(grade: TimingJudge.TimingGrade)
signal dashed(grade: TimingJudge.TimingGrade)

signal cheat_skip_wave

@export var cheats_enabled: bool = false

# Dash settings
@export var dash_speed: float = 600.0
@export var dash_duration: float = 0.3
@export var dash_cooldown: float = 1.2
# angle between multiple shots (degrees)
@export var multishot_spread: float = 12.0

@export var perfect_dash_color: Color = Color("f4e153b8")
@export var perfect_dash_duration_multiplier: float = 1.0

@export var good_dash_color: Color = Color("877a39b8")
@export var good_dash_duration_multiplier: float = 0.5

@export var miss_dash_color: Color = Color("3a3404b8")
@export var miss_dash_duration_multiplier: float = 0.25

# Trail Settings
@export var max_trail_points: int = 14
@export var trail_fade_duration: float = 0.18

# HP and Attack
@export var max_hp: float = 100.0
@export var projectile_scene: PackedScene

# EXP base growth and value
@export var base_exp_to_level: float = 30.0
@export var exp_growth_factor: float = 1.25

var level: int = 1
var current_exp: float = 0.0
var exp_to_next_level: float

var hp: float

var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var dash_direction: Vector2 = Vector2.ZERO

var trail_fade_timer: float = 0.0
var last_shot_beat_ms: float = -INF # for one shot per beat

var previous_debug_position: Vector2

@onready var dash_trail: Line2D = $DashTrail

func _ready() -> void:
	# set hp
	hp = max_hp
	health_change.emit(hp, max_hp)

	# set exp
	exp_to_next_level = base_exp_to_level
	exp_changed.emit(current_exp, exp_to_next_level, level)

	# This makes the trail points use the world coordinates
	dash_trail.top_level = true
	dash_trail.global_position = Vector2.ZERO
	
	previous_debug_position = global_position

func _physics_process(delta: float) -> void:
	if cheats_enabled:
		if(Input.is_action_just_pressed("cheat_exp")):
			cheat_exp_level()
		if(Input.is_action_just_pressed("cheat_skip_wave")):
			cheat_skip_wave.emit()
	
	# Cooldown
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)

	# Dash Duration
	if is_dashing:
		dash_timer -= delta

		if dash_timer <= 0.0:
			is_dashing = false
			trail_fade_timer = trail_fade_duration

	# Directional Input (WASD)
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# Starting the dash
	if (
		Input.is_action_just_pressed("dash")
		and not is_dashing
		and dash_cooldown_timer <= 0.0
		and input_dir != Vector2.ZERO
	):
		var dash_judgement : TimingJudge.TimingGrade = TimingJudge.evaluate(
			Conductor.get_song_position_ms(),
			Conductor.last_beat_ms,
			Conductor.current_tempo,
			PlayerStats.good_window_ms,
			PlayerStats.perfect_window_ms
		)

		PlayerStats.record_timing(dash_judgement)
		var cooldown: float = dash_cooldown * PlayerStats.dash_cooldown_mult

		is_dashing = true
		match dash_judgement:
			TimingJudge.TimingGrade.PERFECT:
				# Perfect Dash = Cooldown refund
				dash_cooldown_timer = 0.01
				dash_timer = dash_duration
				dash_trail.default_color = perfect_dash_color
			TimingJudge.TimingGrade.GOOD:
				dash_cooldown_timer = cooldown
				dash_timer = dash_duration * good_dash_duration_multiplier
				dash_trail.default_color = good_dash_color
			TimingJudge.TimingGrade.MISS:
				dash_timer = dash_duration * miss_dash_duration_multiplier
				dash_cooldown_timer = cooldown
				dash_trail.default_color = miss_dash_color

		dashed.emit(dash_judgement)

		# Lock the player into the dash direction (No strafing while dashing)
		dash_direction = input_dir.normalized()

		# Reset the trail
		dash_trail.clear_points()
		dash_trail.modulate.a = 1.0
		trail_fade_timer = 0.0

	# Velocity
	if is_dashing:
		velocity = dash_direction * dash_speed

		# Record the trail position
		dash_trail.add_point($Center.global_position)

		# Limit the trail length (so it isn't infinitely long)
		while dash_trail.get_point_count() > max_trail_points:
			dash_trail.remove_point(0)
	else:
		velocity = input_dir.normalized() * PlayerStats.player_speed

	move_and_slide()
	
	if global_position.distance_to(previous_debug_position) > 200.0:
		print("PLAYER POSITION JUMP!")
		print("Previous: ", previous_debug_position)
		print("Current: ", global_position)

	previous_debug_position = global_position

	# Fade the trail after the dash
	if not is_dashing and trail_fade_timer > 0.0:
		trail_fade_timer -= delta

		var alpha := clampf(
			trail_fade_timer / trail_fade_duration,
			0.0,
			1.0
		)

		dash_trail.modulate.a = alpha

		if trail_fade_timer <= 0.0:
			dash_trail.clear_points()
			dash_trail.modulate.a = 1.0

	# Cursor
	var mouse_pos := get_global_mouse_position()
	$Sprite2D/Aim.look_at(mouse_pos)
	$Sprite2D.flip_h = mouse_pos.x < global_position.x

	# Attack
	if Input.is_action_just_pressed("attack"):
		shoot()

func shoot() -> void:
	if not projectile_scene or Conductor.current_tempo <= 0.0:
		return

	# idea: each shot belongs to a beat. if the new shot is the same beat as
	# the last shot, ignore it. - joshua
	var nearest_beat_ms: float = Conductor.get_nearest_beat_ms()
	if Conductor.is_same_beat(nearest_beat_ms, last_shot_beat_ms):
		# tried firing twice on the same beat, ignore
		return
	last_shot_beat_ms = nearest_beat_ms

	var timing_judgement : TimingJudge.TimingGrade = TimingJudge.evaluate(
		Conductor.get_song_position_ms(),
		Conductor.last_beat_ms,
		Conductor.current_tempo,
		PlayerStats.good_window_ms,
		PlayerStats.perfect_window_ms,
	)

	PlayerStats.record_timing(timing_judgement)

	# fan out bullets evenly
	var bullet_count: int = PlayerStats.projectile_count
	var first_angle: float = -multishot_spread * (bullet_count - 1) / 2.0
	for i in bullet_count:
		var bullet := projectile_scene.instantiate()
		bullet.global_transform = $Sprite2D/Aim/Muzzle.global_transform
		bullet.rotation += deg_to_rad(first_angle + multishot_spread * i)
		bullet.damage = PlayerStats.get_shot_damage(timing_judgement)
		bullet.grade = timing_judgement
		bullet.remaining_pierce = PlayerStats.bullet_pierce
		get_tree().current_scene.add_child(bullet)

	shot_fired.emit(timing_judgement)

func take_damage(damage: float) -> void:
	if hp <= 0.0:
		return
	hp = clampf(hp - damage, 0.0, max_hp)
	health_change.emit(hp, max_hp)
	hurt.emit(damage)
	if hp <= 0.0:
		death.emit()
		queue_free()

## Called by main.gd when a card changes max HP or heals on pick.
func apply_health_card(max_hp_bonus: float, heal_amount: float) -> void:
	max_hp = maxf(1.0, max_hp + max_hp_bonus)
	hp = clampf(hp + maxf(max_hp_bonus, 0.0) + heal_amount, 1.0, max_hp)
	health_change.emit(hp, max_hp)

func gain_exp(amount: float) -> void:
	if amount <= 0.0:
		return

	current_exp += amount

	while current_exp >= exp_to_next_level:
		current_exp -= exp_to_next_level
		level += 1
		exp_to_next_level = snappedf(base_exp_to_level * pow(exp_growth_factor, level - 1), 1.0)
		leveled_up.emit(level)

	exp_changed.emit(current_exp, exp_to_next_level, level)

func cheat_exp_level() -> void:
	gain_exp(100)

# body center
func center() -> Vector2:
	return $Center.global_position
