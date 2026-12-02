extends CharacterBody2D

signal health_change(current_hp: float, max_hp: float)
signal death
signal exp_changed(current_exp: float, exp_to_next_level: float, current_level: int)
signal leveled_up(new_level: int)

@export var speed: float = 250.0

# Dash settings
@export var dash_speed: float = 600.0
@export var dash_duration: float = 0.3
@export var dash_cooldown: float = 1.2

@export var perfect_dash_color: Color = Color("f4e153b8")
@export var perfect_dash_duration_multiplier: float = 1.0

@export var good_dash_color: Color = Color("877a39b8")
@export var good_dash_duration_multiplier: float = 0.5

@export var miss_dash_color: Color = Color("3a3404b8")
@export var miss_dash_duration_multiplier: float = 0.25

# Trail Settings
@export var max_trail_points: int = 14
@export var trail_fade_duration: float = 0.18

#HP and Attack Rate
@export var max_hp: float = 100.0
@export var attack_rate: float = 0.25
@export var projectile_scene: PackedScene

#EXP base growth and value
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
var attack_cd: float = 0.0

var perfect_damage_multiplier: float = 1.5
var good_damage_multiplier: float = 1.0
var miss_damage_multiplier: float = 0.5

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


func _physics_process(delta: float) -> void:
	# Cooldown 
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)
	
	# Attack Cooldown
	if attack_cd > 0.0:
		attack_cd -= delta
	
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
		var dash_judgement : TimingJudge.TimingGrade = TimingJudge.evaluate(Conductor.get_song_position_ms(), Conductor.last_beat_ms, Conductor.current_tempo)
		
		is_dashing = true
		match dash_judgement:
			TimingJudge.TimingGrade.PERFECT:
				#Perfect Dash = Cooldown refund
				dash_cooldown_timer = 0.01;
				
				dash_timer = dash_duration
				dash_trail.default_color = perfect_dash_color
			TimingJudge.TimingGrade.GOOD:
				dash_cooldown_timer = dash_cooldown;
				
				dash_timer = dash_duration * good_dash_duration_multiplier
				dash_trail.default_color = good_dash_color
			TimingJudge.TimingGrade.MISS:
				
				dash_timer = dash_duration * miss_dash_duration_multiplier
				dash_cooldown_timer = dash_cooldown
				dash_trail.default_color = miss_dash_color

		

		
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
		dash_trail.add_point(global_position)
		
		# Limit the trail length (so it isn't infitietly long)
		while dash_trail.get_point_count() > max_trail_points:
			dash_trail.remove_point(0)
			
	else: 
		velocity = input_dir.normalized() * speed
	
	move_and_slide()
	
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
	if Input.is_action_pressed("attack") and attack_cd <= 0.0:
		shoot()


func shoot() -> void:
	if not projectile_scene:
		return

	var timing_judgement : TimingJudge.TimingGrade = TimingJudge.evaluate(
	Conductor.get_song_position_ms(), 
	Conductor.last_beat_ms, 
	Conductor.current_tempo
	)
	
	attack_cd = attack_rate
	var bullet := projectile_scene.instantiate()
	bullet.global_transform = $Sprite2D/Aim/Muzzle.global_transform
	
	match timing_judgement:
		TimingJudge.TimingGrade.PERFECT:
			#print("Perfect")
			bullet.damage *= perfect_damage_multiplier
		TimingJudge.TimingGrade.GOOD:
			#print("Good")
			bullet.damage *= good_damage_multiplier
		TimingJudge.TimingGrade.MISS:
			#print("Miss")
			bullet.damage *= miss_damage_multiplier

	get_tree().current_scene.add_child(bullet)


func take_damage(damage: float) -> void:
	hp = clampf(hp - damage, 0.0, max_hp)
	health_change.emit(hp, max_hp)
	if hp <= 0.0:
		death.emit()
		queue_free()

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
