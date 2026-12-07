extends Control

const SAVE_PATH := "user://save_data.cfg"

@export_file("*.tscn") var main_scene_path: String = "res://scenes/main.tscn"
@export_file("*.tscn") var tutorial_scene_path: String = "res://scenes/ui/tutorial.tscn"
@export var pan_speed: Vector2 = Vector2(35.0, 20.0)

@onready var bg_rect: ColorRect = $WorldBackdrop/SubViewport/Background
@onready var play_button: Button = $CenterContainer/VBoxContainer/PlayButton
@onready var tutorial_button: Button = $CenterContainer/VBoxContainer/TutorialButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

func _ready() -> void:
	get_tree().paused = false
	play_button.pressed.connect(on_play)
	tutorial_button.pressed.connect(tutorial_pressed)
	quit_button.pressed.connect(on_quit)
	
	if completed_tutorial():
		tutorial_button.text = "Replay Tutorial"
	else:
		tutorial_button.text = "Tutorial"
	
	if OS.has_feature("web"):
		quit_button.hide()

func _process(delta: float) -> void:
	if is_instance_valid(bg_rect):
		bg_rect.position -= pan_speed * delta
		if bg_rect.position.x <= -640.0:
			bg_rect.position.x = 0.0
		if bg_rect.position.y <= -360.0:
			bg_rect.position.y = 0.0

func completed_tutorial() -> bool:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		return config.get_value("progress", "tutorial_done", false)
	return false

func on_play() -> void:
	if completed_tutorial():
		get_tree().change_scene_to_file(main_scene_path)
	else:
		get_tree().change_scene_to_file(tutorial_scene_path)

func tutorial_pressed() -> void:
	get_tree().change_scene_to_file(tutorial_scene_path)

func on_quit() -> void:
	get_tree().quit()
