extends Node2D

const SAVE_PATH := "user://save_data.cfg"

@export_file("*.tscn") var main_scene_path: String = "res://scenes/main.tscn"
@export var practice_enemy_scene: PackedScene = preload("res://scenes/enemies/melee_enemy.tscn")

enum Step { 
	MOVE, 
	SHOOT_ON_BEAT, 
	DASH_ON_BEAT, 
	BANISH_ENEMY, 
	COMPLETE 
}

var current_step: Step = Step.MOVE
var move_distance: float = 0.0
var last_player_pos: Vector2 = Vector2.ZERO
var on_beat_shots: int = 0
var on_beat_dashes: int = 0
var spawned_enemy: Enemy = null

@onready var player: Player = $Player
@onready var dummy_spawn: Marker2D = $DummySpawnPoint
@onready var step_title: Label = $TutorialHUD/TopBanner/MarginContainer/VBoxContainer/StepTitle
@onready var step_desc: Label = $TutorialHUD/TopBanner/MarginContainer/VBoxContainer/StepDesc
@onready var progress_label: Label = $TutorialHUD/TopBanner/MarginContainer/VBoxContainer/ProgressLabel
@onready var feedback_label: Label = $TutorialHUD/FeedbackLabel
@onready var skip_button: Button = $TutorialHUD/SkipButton

func _ready() -> void:
	get_tree().paused = false
	skip_button.text = "Skip Tutorial >>"
	skip_button.pressed.connect(skip_or_finish)
	
	if Conductor and Conductor.has_method("start_music"):
		Conductor.start_music()
	
	if is_instance_valid(player):
		last_player_pos = player.global_position
		player.shot_fired.connect(_on_player_shot_fired)
		player.dashed.connect(_on_player_dashed)
		
		var indicator := player.get_node_or_null("TimingIndicator")
		if not indicator:
			indicator = get_node_or_null("TimingIndicator")
		if indicator:
			if indicator.has_method("_on_player_shot_fired") and not player.shot_fired.is_connected(indicator._on_player_shot_fired):
				player.shot_fired.connect(indicator._on_player_shot_fired)
			if indicator.has_method("_on_player_dashed") and not player.dashed.is_connected(indicator._on_player_dashed):
				player.dashed.connect(indicator._on_player_dashed)
	
	feedback_label.text = ""
	update_step_ui()

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	
	if current_step == Step.MOVE:
		move_distance += player.global_position.distance_to(last_player_pos)
		last_player_pos = player.global_position
		progress_label.text = "Steps Taken: %d / 500 px" % mini(int(move_distance), 500)
		if move_distance >= 500.0:
			next_step(Step.SHOOT_ON_BEAT)

func _unhandled_input(event: InputEvent) -> void:
	if current_step == Step.COMPLETE:
		if event.is_action_pressed("attack") or event.is_action_pressed("ui_accept"):
			skip_or_finish()

func _on_player_shot_fired(grade: TimingJudge.TimingGrade) -> void:
	_show_grade_feedback(grade)
	if current_step == Step.SHOOT_ON_BEAT:
		if grade == TimingJudge.TimingGrade.PERFECT or grade == TimingJudge.TimingGrade.GOOD:
			on_beat_shots += 1
			progress_label.text = "Resonant Notes Fired: %d / 5" % on_beat_shots
			if on_beat_shots >= 5:
				next_step(Step.DASH_ON_BEAT)

func _on_player_dashed(grade: TimingJudge.TimingGrade) -> void:
	_show_grade_feedback(grade)
	if current_step == Step.DASH_ON_BEAT:
		if grade == TimingJudge.TimingGrade.PERFECT or grade == TimingJudge.TimingGrade.GOOD:
			on_beat_dashes += 1
			progress_label.text = "Perfect Dashes: %d / 3" % on_beat_dashes
			if on_beat_dashes >= 3:
				_spawn_practice_enemy()
				next_step(Step.BANISH_ENEMY)

func _spawn_practice_enemy() -> void:
	if not practice_enemy_scene:
		tutorial_done()
		next_step(Step.COMPLETE)
		return
	
	spawned_enemy = practice_enemy_scene.instantiate() as Enemy
	spawned_enemy.collision_damage = 0.0
	if "lunge_speed" in spawned_enemy:
		spawned_enemy.lunge_speed = 0.0
	if "speed" in spawned_enemy:
		spawned_enemy.speed = 45.0
	
	var spawn_pos := dummy_spawn.global_position if is_instance_valid(dummy_spawn) else player.global_position + Vector2(260, 0)
	spawned_enemy.global_position = spawn_pos
	add_child(spawned_enemy)
	spawned_enemy.enemy_death.connect(practice_enemy_defeated)

func practice_enemy_defeated(_enemy: Enemy) -> void:
	tutorial_done()
	next_step(Step.COMPLETE)

func _show_grade_feedback(grade: TimingJudge.TimingGrade) -> void:
	match grade:
		TimingJudge.TimingGrade.PERFECT:
			feedback_label.text = "PERFECT! (Bonus Damage & Dash Reset)"
			feedback_label.modulate = Color("f4e153")
		TimingJudge.TimingGrade.GOOD:
			feedback_label.text = "GOOD!"
			feedback_label.modulate = Color.WHITE
		TimingJudge.TimingGrade.MISS:
			feedback_label.text = "DISCORDANT (Off-Beat)"
			feedback_label.modulate = Color("e0303a")

func next_step(next_step: Step) -> void:
	current_step = next_step
	update_step_ui()

func update_step_ui() -> void:
	match current_step:
		Step.MOVE:
			step_title.text = "PROLOGUE: AWAKENING IN PURGATORY"
			step_desc.text = "A sudden accident cut your life short, leaving your soul trapped in Purgatory. You are now consumed by the regret of your unfulfilled potential. Use [W, A, S, D] to find your footing in the abyss."
			progress_label.text = "Steps Taken: 0 / 500 px"
		Step.SHOOT_ON_BEAT:
			step_title.text = "I. TUNE YOUR INSTRUMENT"
			step_desc.text =  "\"Only music can pierce the darkness. Survive the wave trials, fallen musician, and earn your rebirth.\" [LEFT CLICK] as the beat hits the center for extra damage"
			progress_label.text = "Resonant Notes Fired: 0 / 5"
		Step.DASH_ON_BEAT:
			step_title.text = "II. DASH WITH TEMPO"
			step_desc.text = "Lost souls wish to drag you down into eternal agony. Hold [WASD] and press [SPACE] on the beat to dash out of danger (Perfect dashes refund cooldown!)."
			progress_label.text = "Perfect Dashes: 0 / 3"
		Step.BANISH_ENEMY:
			step_title.text = "III. BANISH THE LOST SOUL"
			step_desc.text = "A restless soul closes in! Aim with your cursor and strike on the beat to banish it."
			progress_label.text = "Defeat the Soul"
		Step.COMPLETE:
			step_title.text = "RECLAIM YOUR HEART"
			step_desc.text = "Draft upgrade cards wisely and gather fragments of your heart to earn a second chance at life. Fail, and your soul remains trapped forever. [LEFT CLICK] or press the button to enter Purgatory!"
			progress_label.text = "Trial Ready!"
			skip_button.text = "Enter Purgatory >>"
			skip_button.modulate = Color("f4e153")

func tutorial_done() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "tutorial_done", true)
	config.save(SAVE_PATH)

func skip_or_finish() -> void:
	tutorial_done()
	if Conductor and Conductor.has_method("stop_music"):
		Conductor.stop_music()
	get_tree().change_scene_to_file(main_scene_path)
