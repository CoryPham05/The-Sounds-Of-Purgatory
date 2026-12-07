class_name CardData
extends Resource

enum CardCategory {
	MELEE,
	RANGED,
	BLASTS,
	MISCELLANEOUS,
}

@export var card_name: String = ""
@export_multiline var description: String = ""
@export var category: CardCategory = CardCategory.MISCELLANEOUS

@export var icon: Texture2D = null
@export var type: Texture2D = null
@export var template_override: Texture2D = null

@export var damage_bonus: float = 0.0
@export var fire_rate_bonus: float = 0.0
@export var movement_speed_bonus: float = 0.0
@export var perfect_timing_dmg_bonus: float = 0.0
