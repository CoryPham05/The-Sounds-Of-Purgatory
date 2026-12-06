extends CanvasLayer

@export_file("*.tscn") var title_scene_path: String = "res://scenes/ui/title_screen.tscn"

@onready var resume_button: Button = $Overlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ResumeButton
@onready var restart_button: Button = $Overlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/RestartButton
@onready var main_menu_button: Button = $Overlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/MainMenuButton

func _ready() -> void:
	hide()
	resume_button.pressed.connect(toggle_pause)
	restart_button.pressed.connect(_on_restart_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	var will_pause := not get_tree().paused
	get_tree().paused = will_pause
	visible = will_pause

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(title_scene_path)
