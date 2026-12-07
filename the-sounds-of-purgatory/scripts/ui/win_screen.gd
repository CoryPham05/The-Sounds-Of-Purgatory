class_name WinScreen
extends CanvasLayer

@export_file("*.tscn") var title_scene_path: String = "res://scenes/ui/title_screen.tscn"
# ignore button for seconds to avoid misclicks (same as upgrade UI)
@export var button_delay: float = 1.0

@onready var replay_button: Button = $Overlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ReplayButton
@onready var exit_button: Button = $Overlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ExitButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	replay_button.pressed.connect(_on_replay_pressed)
	exit_button.pressed.connect(_on_exit_pressed)


func open() -> void:
	show()
	get_tree().paused = true
	replay_button.disabled = true
	exit_button.disabled = true
	await get_tree().create_timer(button_delay).timeout
	replay_button.disabled = false
	exit_button.disabled = false


func _on_replay_pressed() -> void:
	get_tree().paused = false
	RunProgress.reset_progress()
	get_tree().reload_current_scene()


func _on_exit_pressed() -> void:
	get_tree().paused = false
	RunProgress.reset_progress()
	get_tree().change_scene_to_file(title_scene_path)
