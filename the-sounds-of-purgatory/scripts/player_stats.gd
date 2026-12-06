extends Node

# Base preset values
@export var base_player_speed: float = 250.0
@export var base_attack_rate: float = 0.25
@export var base_projectile_damage: float = 15.0
@export var base_projectile_speed: float = 650.0
@export var base_bullet_pierce: int = 1

@export var perfect_damage_multiplier: float = 1.5
@export var good_damage_multiplier: float = 1.0
@export var miss_damage_multiplier: float = 0.5

# Accumulated card bonuses
var damage_bonus: float = 0.0
var fire_rate_bonus: float = 0.0
var movement_speed_bonus: float = 0.0
var perfect_timing_dmg_bonus: float = 0.0
var bullet_pierce_bonus: int = 0.0

# Current computed values (updated whenever a card is applied)
var player_speed: float = 250.0
var attack_rate: float = 0.25
var projectile_damage: float = 15.0
var projectile_speed: float = 650.0
var current_pt_mult: float = 1.5
var bullet_pierce: int = 1

func _ready() -> void:
	recalculate_stats()

func apply_card(upgrade: CardData) -> void:
	if upgrade == null:
		return
	damage_bonus += upgrade.damage_bonus
	fire_rate_bonus += upgrade.fire_rate_bonus
	movement_speed_bonus += upgrade.movement_speed_bonus
	perfect_timing_dmg_bonus += upgrade.perfect_timing_dmg_bonus
	recalculate_stats()

func recalculate_stats() -> void:
	player_speed = base_player_speed * (1.0 + movement_speed_bonus)
	attack_rate = base_attack_rate / (1.0 + fire_rate_bonus)
	projectile_damage = base_projectile_damage * (1.0 + damage_bonus)
	projectile_speed = base_projectile_speed
	current_pt_mult = perfect_damage_multiplier + perfect_timing_dmg_bonus
	bullet_pierce = base_bullet_pierce + bullet_pierce_bonus

func get_shot_damage(timing_judgement: TimingJudge.TimingGrade) -> float:
	var timing_mult := good_damage_multiplier

	match timing_judgement:
		TimingJudge.TimingGrade.PERFECT:
			timing_mult = current_pt_mult
		TimingJudge.TimingGrade.GOOD:
			timing_mult = good_damage_multiplier
		TimingJudge.TimingGrade.MISS:
			timing_mult = miss_damage_multiplier

	return projectile_damage * timing_mult
