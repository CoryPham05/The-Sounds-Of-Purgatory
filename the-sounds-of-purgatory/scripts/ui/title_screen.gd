extends Control

@export_file("*.tscn") var main_scene_path: String = "res://scenes/main.tscn"

@onready var play_button: Button = $CenterContainer/VBoxContainer/PlayButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

func _ready() -> void:
	get_tree().paused = false
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	if OS.has_feature("web"):
		quit_button.hide()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(main_scene_path)

func _on_quit_pressed() -> void:
	get_tree().quit()
