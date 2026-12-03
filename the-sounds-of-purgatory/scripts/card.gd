class_name Card
extends Button

signal card_selected(card: Card)

@onready var template: TextureRect = $Template
@onready var card_icon: TextureRect = $Icon
@onready var card_name: Label = $Name
@onready var desc: Label = $Description
@onready var card_type: TextureRect = $Type

var data: CardData = null

func _ready() -> void:
	pressed.connect(_on_pressed)
	if data != null:
		_apply_to_nodes(data)

func apply_data(card_data: CardData) -> void:
	data = card_data
	if data == null:
		return

	if is_node_ready():
		_apply_to_nodes(data)

func _apply_to_nodes(card_data: CardData) -> void:
	if card_data.template_override != null and template != null:
		template.texture = card_data.template_override

	if card_icon != null:
		card_icon.texture = card_data.icon

	if card_type != null:
		card_type.texture = card_data.type

	if card_name != null:
		card_name.text = card_data.card_name

	if desc != null:
		desc.text = card_data.description

func _on_pressed() -> void:
	card_selected.emit(self)
