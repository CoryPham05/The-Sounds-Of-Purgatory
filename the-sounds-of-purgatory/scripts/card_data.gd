class_name CardData
extends Resource

enum CardCategory {
	MELEE,
	RANGED,
	BLASTS,
	MISCELLANEOUS,
}

# Rarity decides how often a card shows up. CardDeck rolls a rarity for each
# slot first, then picks a card of that rarity.
enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	LEGENDARY,
}

@export var card_name: String = ""
@export_multiline var description: String = ""
@export var category: CardCategory = CardCategory.MISCELLANEOUS

@export var icon: Texture2D = null
@export var type: Texture2D = null
@export var template_override: Texture2D = null

@export_group("Generation")
@export var rarity: Rarity = Rarity.COMMON
## Base chance compared with other cards of the same rarity. 2.0 = twice as likely.
@export var weight: float = 1.0
## The card cannot appear before this player level.
@export var min_level: int = 1
## How many times the card can be taken in one run. 0 = no limit.
@export var max_stacks: int = 3
## Tags drive synergy and performance weighting.
## Recognised by CardDeck: "safety" (helps struggling players) and "risk" (rewards skilled players).
## Any other tag (attack, perfect, movement, dash, defense...) is used for synergy.
@export var tags: Array[String] = []
## The player must own every card listed here before this one can appear (evolutions).
@export var requires: Array[CardData] = []

@export_group("Stat Bonuses")
## Fractions: 0.1 = +10%.
@export var damage_bonus: float = 0.0
@export var movement_speed_bonus: float = 0.0
@export var perfect_timing_dmg_bonus: float = 0.0

@export var projectile_speed_bonus: float = 0.0
## Fraction of dash cooldown removed: 0.15 = 15% shorter cooldown.
@export var dash_cooldown_reduction: float = 0.0
## Added to the damage multiplier for Miss shots (base 0.5).
@export var miss_timing_dmg_bonus: float = 0.0

## 0.0 = Keep window the same. #0.5 = Increase window by +(0.5 * base_window_ms)
## Stacks Additively
@export var perfect_window_multiplier: float = 0.0
## 0.0 = Keep window the same. #0.5 = Increase window by +(0.5 * base_window_ms)
## Stacks Additively
@export var good_window_multiplier: float = 0.0

@export_group("Health")
## Flat HP added to max HP.
@export var max_hp_bonus: float = 0.0
## HP restored immediately when the card is picked.
@export var heal_on_pick: float = 0.0

@export var pierce_bonus: int = 0
## Bullets added to every shot. Can be negative; a shot always fires at least one.
@export var projectile_count_bonus: int = 0
