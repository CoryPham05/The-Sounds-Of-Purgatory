extends Node2D

const SAVE_PATH := "user://save_data.cfg"

@export_file("*.tscn") var main_scene_path: String = "res://scenes/main.tscn"
@export var bpm: float = 120.0

enum Step { MOVE, SHOOT_ON_BEAT, DASH_ON_BEAT, PRACTICE_DUMMY, COMPLETE }

var current_step: Step = Step.MOVE
var beat_duration: float = 0.5
var beat_timer: float = 0.0

var move_distance: float = 0.0
var last_player_pos: Vector2 = Vector2.ZERO
var on_beat_shots: int = 0
var on_beat_dashes: int = 0
var dummy_hits: int = 0

@onready var player: CharacterBody2D = $Player
@onready var dummy: StaticBody2D = $TargetDummy
@onready var step_title: Label = $TutorialHUD/TopBanner/MarginContainer/VBoxContainer/StepTitle
@onready var step_desc: Label = $TutorialHUD/TopBanner/MarginContainer/VBoxContainer/StepDesc
@onready var progress_label: Label = $TutorialHUD/TopBanner/MarginContainer/VBoxContainer/ProgressLabel
@onready var beat_cursor: ColorRect = $TutorialHUD/BeatBarContainer/BeatCursor
@onready var feedback_label: Label = $TutorialHUD/FeedbackLabel
@onready var skip_button: Button = $TutorialHUD/SkipButton

func _ready() -> void:
	get_tree().paused = false
	beat_duration = 60.0 / bpm
	skip_button.text = "Skip Tutorial >>"
	skip_button.pressed.connect(_on_skip_or_finish)
	
	if is_instance_valid(player):
		last_player_pos = player.global_position
	
	if is_instance_valid(dummy):
		dummy.hide()
		dummy.process_mode = Node.PROCESS_MODE_DISABLED
	
	feedback_label.text = ""
	_update_step_ui()

func _process(delta: float) -> void:
	beat_timer = fmod(beat_timer + delta, beat_duration)
	var beat_phase := beat_timer / beat_duration
	beat_cursor.position.x = lerpf(-160.0, 150.0, beat_phase)
	
	if not is_instance_valid(player):
		return
	
	match current_step:
		Step.MOVE:
			move_distance += player.global_position.distance_to(last_player_pos)
			last_player_pos = player.global_position
			progress_label.text = "Steps Taken: %d / 250 px" % mini(int(move_distance), 250)
			if move_distance >= 250.0:
				_advance_step(Step.SHOOT_ON_BEAT)
		
		Step.SHOOT_ON_BEAT:
			if Input.is_action_just_pressed("attack"):
				var grade := _evaluate_beat_timing(beat_phase)
				_show_feedback(grade)
				if grade in ["PERFECT!", "GOOD!"]:
					on_beat_shots += 1
					progress_label.text = "Resonant Notes Fired: %d / 3" % on_beat_shots
					if on_beat_shots >= 3:
						_advance_step(Step.DASH_ON_BEAT)
		
		Step.DASH_ON_BEAT:
			if Input.is_action_just_pressed("dash"):
				var grade := _evaluate_beat_timing(beat_phase)
				_show_feedback(grade)
				if grade in ["PERFECT!", "GOOD!"]:
					on_beat_dashes += 1
					progress_label.text = "Tempo Shifts: %d / 2" % on_beat_dashes
					if on_beat_dashes >= 2:
						_enable_dummy()
						_advance_step(Step.PRACTICE_DUMMY)
		
		Step.PRACTICE_DUMMY:
			if Input.is_action_just_pressed("attack"):
				var grade := _evaluate_beat_timing(beat_phase)
				_show_feedback(grade)
				var to_dummy := player.global_position.direction_to(dummy.global_position)
				var aim_dir := Vector2.RIGHT.rotated(player.rotation)
				if to_dummy.dot(aim_dir) > 0.85 and grade in ["PERFECT!", "GOOD!"]:
					dummy_hits += 1
					_flash_dummy()
					progress_label.text = "Shade Banished: %d / 3" % dummy_hits
					if dummy_hits >= 3:
						_mark_tutorial_done()
						_advance_step(Step.COMPLETE)
		
		Step.COMPLETE:
			if Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("ui_accept"):
				_on_skip_or_finish()

func _evaluate_beat_timing(phase: float) -> String:
	var dist_from_center := absf(phase - 0.5)
	if dist_from_center <= 0.08:
		return "PERFECT!"
	elif dist_from_center <= 0.18:
		return "GOOD!"
	else:
		return "DISCORDANT (Off-Beat)"

func _show_feedback(grade: String) -> void:
	feedback_label.text = grade
	match grade:
		"PERFECT!":
			feedback_label.modulate = Color(1.0, 0.85, 0.2)
		"GOOD!":
			feedback_label.modulate = Color(0.4, 1.0, 0.5)
		_:
			feedback_label.modulate = Color(1.0, 0.35, 0.35)

func _enable_dummy() -> void:
	if is_instance_valid(dummy):
		dummy.global_position = player.global_position + Vector2(240, 0)
		dummy.show()
		dummy.process_mode = Node.PROCESS_MODE_INHERIT

func _flash_dummy() -> void:
	if is_instance_valid(dummy):
		var tween := create_tween()
		dummy.modulate = Color(2.5, 0.4, 0.4)
		tween.tween_property(dummy, "modulate", Color.WHITE, 0.2)

func _advance_step(next_step: Step) -> void:
	current_step = next_step
	_update_step_ui()

func _update_step_ui() -> void:
	match current_step:
		Step.MOVE:
			step_title.text = "PROLOGUE: AWAKENING IN PURGATORY"
			step_desc.text = "\"The silence here is suffocating...\" Use [W, A, S, D] to find your footing in the abyss."
			progress_label.text = "Steps Taken: 0 / 250 px"
		Step.SHOOT_ON_BEAT:
			step_title.text = "I. TUNE YOUR INSTRUMENT"
			step_desc.text = "\"Only music can pierce the dark.\" [LEFT CLICK] as the pulse crosses the center mark—off-beat notes falter."
			progress_label.text = "Resonant Notes Fired: 0 / 3"
		Step.DASH_ON_BEAT:
			step_title.text = "II. RIDE THE TEMPO"
			step_desc.text = "\"Move with the rhythm before the horde closes in.\" Hold [WASD] and press [SPACE] on the beat for a full dash."
			progress_label.text = "Tempo Shifts: 0 / 2"
		Step.PRACTICE_DUMMY:
			step_title.text = "III. BANISH THE FIRST SHADE"
			step_desc.text = "\"A lost soul approaches!\" Aim your cursor at the Shade and strike it with 3 on-beat notes."
			progress_label.text = "Shade Banished: 0 / 3"
		Step.COMPLETE:
			step_title.text = "THE PERFORMANCE BEGINS"
			step_desc.text = "\"Your melody holds back the dark. Gather soul EXP to compose stronger upgrades.\" [LEFT CLICK] to face the horde!"
			progress_label.text = "Ready!"
			skip_button.text = "Enter Purgatory >>"

func _mark_tutorial_done() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "tutorial_done", true)
	config.save(SAVE_PATH)

func _on_skip_or_finish() -> void:
	_mark_tutorial_done()
	get_tree().change_scene_to_file(main_scene_path)
