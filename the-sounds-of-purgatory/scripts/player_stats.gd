extends Node

# Base preset values
@export var base_player_speed: float = 250.0
@export var base_projectile_damage: float = 15.0
@export var base_projectile_speed: float = 650.0

@export var perfect_damage_multiplier: float = 1.5
@export var good_damage_multiplier: float = 1.0
@export var miss_damage_multiplier: float = 0.5
@export var base_bullet_pierce: int = 1
@export var base_projectile_count: int = 1
@export var base_good_window: float = 100.0
@export var base_perfect_window: float = 50.0

# Accumulated card bonuses
var damage_bonus: float = 0.0
var movement_speed_bonus: float = 0.0
var perfect_timing_dmg_bonus: float = 0.0
var projectile_speed_bonus: float = 0.0
var dash_cooldown_reduction: float = 0.0
var miss_timing_dmg_bonus: float = 0.0
var bullet_pierce_bonus: int = 0
var projectile_count_bonus: int = 0
var good_window_multiplier: float = 1.0
var perfect_window_multiplier: float = 1.0

# Current computed values (updated whenever a card is applied)
var player_speed: float = 250.0
var projectile_damage: float = 15.0
var projectile_speed: float = 650.0
var current_pt_mult: float = 1.5
var current_miss_mult: float = 0.5
var dash_cooldown_mult: float = 1.0
var bullet_pierce: int = 1
var projectile_count: int = 1
var good_window_ms: float = 100.0
var perfect_window_ms: float = 50.0

# Cards taken this run: CardData -> number of stacks
var owned_cards: Dictionary = {}

# Performance tracking, read by CardDeck to shape the next hand.
# These reset after every level-up so each hand reflects recent play.
var perfects_since_level: int = 0
var goods_since_level: int = 0
var misses_since_level: int = 0


func _ready() -> void:
	recalculate_stats()

## Call when a new run starts (for example from a restart button).
func reset_run() -> void:
	damage_bonus = 0.0
	movement_speed_bonus = 0.0
	perfect_timing_dmg_bonus = 0.0
	projectile_speed_bonus = 0.0
	dash_cooldown_reduction = 0.0
	miss_timing_dmg_bonus = 0.0
	bullet_pierce_bonus = 0
	projectile_count_bonus = 0
	good_window_multiplier = 1.0
	perfect_window_multiplier = 1.0
	owned_cards.clear()
	reset_performance()
	recalculate_stats()

func apply_card(upgrade: CardData) -> void:
	if upgrade == null:
		return
	owned_cards[upgrade] = get_stacks(upgrade) + 1

	damage_bonus += upgrade.damage_bonus
	movement_speed_bonus += upgrade.movement_speed_bonus
	perfect_timing_dmg_bonus += upgrade.perfect_timing_dmg_bonus
	projectile_speed_bonus += upgrade.projectile_speed_bonus
	dash_cooldown_reduction += upgrade.dash_cooldown_reduction
	miss_timing_dmg_bonus += upgrade.miss_timing_dmg_bonus
	good_window_multiplier += upgrade.good_window_multiplier
	perfect_window_multiplier += upgrade.perfect_window_multiplier
	
	bullet_pierce_bonus += upgrade.pierce_bonus
	projectile_count_bonus += upgrade.projectile_count_bonus
	

	recalculate_stats()

func get_stacks(card: CardData) -> int:
	return owned_cards.get(card, 0)

func recalculate_stats() -> void:
	player_speed = base_player_speed * maxf(0.1, 1.0 + movement_speed_bonus)
	projectile_damage = base_projectile_damage * maxf(0.1, 1.0 + damage_bonus)
	projectile_speed = base_projectile_speed * maxf(0.1, 1.0 + projectile_speed_bonus)
	current_pt_mult = perfect_damage_multiplier + perfect_timing_dmg_bonus
	current_miss_mult = minf(miss_damage_multiplier + miss_timing_dmg_bonus, good_damage_multiplier)
	
	# Cap maximum windows
	good_window_ms = minf(base_good_window * good_window_multiplier, 200.0)
	perfect_window_ms = minf(base_perfect_window * perfect_window_multiplier, 100.0)
	
	
	
	# Never drop the dash cooldown below 25% of its base value
	dash_cooldown_mult = maxf(0.25, 1.0 - dash_cooldown_reduction)
	bullet_pierce = base_bullet_pierce + bullet_pierce_bonus
	# never less than 1 bullet
	projectile_count = maxi(1, base_projectile_count + projectile_count_bonus)
	

func get_shot_damage(timing_judgement: TimingJudge.TimingGrade) -> float:
	var timing_mult := good_damage_multiplier

	match timing_judgement:
		TimingJudge.TimingGrade.PERFECT:
			timing_mult = current_pt_mult
		TimingJudge.TimingGrade.GOOD:
			timing_mult = good_damage_multiplier
		TimingJudge.TimingGrade.MISS:
			timing_mult = current_miss_mult

	return projectile_damage * timing_mult

## Call for every timed action (shots and dashes) so CardDeck knows how well
## the player is keeping the beat.
func record_timing(grade: TimingJudge.TimingGrade) -> void:
	match grade:
		TimingJudge.TimingGrade.PERFECT:
			perfects_since_level += 1
		TimingJudge.TimingGrade.GOOD:
			goods_since_level += 1
		TimingJudge.TimingGrade.MISS:
			misses_since_level += 1

## Skill score from 0 (all Misses) to 1 (all Perfects). Good counts as half.
## Returns 0.5 when there is no data yet, so the first hand is neutral.
func get_accuracy() -> float:
	var total := perfects_since_level + goods_since_level + misses_since_level
	if total == 0:
		return 0.5
	return (perfects_since_level + goods_since_level * 0.5) / float(total)

func reset_performance() -> void:
	perfects_since_level = 0
	goods_since_level = 0
	misses_since_level = 0
