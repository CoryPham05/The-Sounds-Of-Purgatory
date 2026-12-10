extends Node2D

# Sound/UI hooks
signal wave_completed
signal card_picked(card: CardData)

@export var enemy_scenes: Array[PackedScene] = []
@export var spawn_dist: float = 1100.0
@export var wave_timer: float = 50.0 
@export var boss_scenes: Array[PackedScene]

var time_remaining: float

@onready var player: CharacterBody2D = $Player
@onready var wave_manager: WaveManager = $WaveManager
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var health_label: Label = $HUD/HealthBar/HealthLabel
@onready var exp_bar: ProgressBar = $HUD/ExpBar
@onready var exp_label: Label = $HUD/ExpBar/ExpLabel
@onready var timer_label: Label = $HUD/TimerLabel
@onready var boss_health_bar: BossHealthBar = $HUD/BossHealthBar
@onready var boss_banner: BossBanner = $HUD/BossBanner
@onready var heart_label: Label = $HUD/HeartLabel
@onready var death_screen: DeathScreen = $DeathScreen
@onready var win_screen: WinScreen = $WinScreen

@export var card_scene: PackedScene = preload("res://scenes/card.tscn")
## Cards added by hand in the Inspector. Every card in `card_folder` is added too.
@export var card_pool: Array[CardData] = []
## Every CardData .tres in this folder joins the pool automatically.
@export_dir var card_folder: String = "res://resources/cards"
## Number of cards offered per level-up.
@export var hand_size: int = 3
## 0 = random run. Set a number to replay the same card draws (useful for testing).
@export var run_seed: int = 0
@export var card_pick_delay: float = 1.0 # seconds

var card_deck: CardDeck
# Level-ups waiting for a pick (gain_exp can level up several times at once)
var pending_level_ups: int = 0
var card_pick_unlock_ms: int = 0
var is_opening_card_ui: bool = false

@onready var level_up_screen: CanvasLayer = $LevelUpScreen
@onready var card_container: Control = $LevelUpScreen/CardContainer

func _ready() -> void:
	wave_manager.player = player
	
	time_remaining = wave_timer
	wave_manager.wave_done.connect(wave_finish)
	wave_manager.ui_time_change.connect(update_timer_ui)
	wave_manager.boss_incoming.connect(boss_banner.play)

	#Maybe can combine these two?
	wave_manager.boss_spawned.connect(announce_boss)
	wave_manager.boss_spawned.connect(_on_boss_spawned)
	_setup_card_deck()
	
	if is_instance_valid(player):
		player.health_change.connect(health_change)
		player.death.connect(dead)
		player.exp_changed.connect(_on_player_exp_changed)
		player.leveled_up.connect(_on_player_leveled_up)
		health_change(player.hp, player.max_hp)
		_on_player_exp_changed(player.current_exp, 
		player.exp_to_next_level, player.level)
		
	RunProgress.reset_progress()
	RunProgress.heart_progress_changed.connect(_on_heart_progress_changed)
	_on_heart_progress_changed(RunProgress.heart_halves)

func _process(delta: float) -> void:
	#Time functionality moved to wave_manager
	pass
	#if time_remaining > 0.0 and is_instance_valid(player):
	#	time_remaining = maxf(0.0, time_remaining - delta)
	#update_timer_ui(3)
	#	
	#	if time_remaining == 0.0:
	#		wave_finish()

func timeout() -> void:
	if enemy_scenes.is_empty() or not is_instance_valid(player):
		return
	
	var chosen_scene: PackedScene = enemy_scenes.pick_random()
	var enemy := chosen_scene.instantiate()
	var random_angle := randf() * TAU
	var spawn_diff := Vector2.RIGHT.rotated(random_angle) * spawn_dist
	enemy.global_position = player.global_position + spawn_diff
	add_child(enemy)

func health_change(current_hp: float, max_hp: float) -> void:
	health_bar.max_value = max_hp
	health_bar.value = clampf(current_hp, 0.0, max_hp)
	health_label.text = "%d/%d" % [roundi(clampf(current_hp, 0.0, max_hp)), roundi(max_hp)]

func _on_player_exp_changed(exp_val: float, needed_exp: float, current_lvl: int) -> void:
	exp_bar.max_value = needed_exp
	exp_bar.value = clampf(exp_val, 0.0, needed_exp)
	exp_label.text = "EXP: %.0f / %.0f (Lv. %d)" % [exp_val, needed_exp, current_lvl]

func _setup_card_deck() -> void:
	PlayerStats.reset_run()
	var cards: Array[CardData] = []
	cards.assign(card_pool)
	for card in CardDeck.load_cards_from_folder(card_folder):
		if card not in cards:
			cards.append(card)
	card_deck = CardDeck.new(cards, run_seed)
	print("Card pool: %d cards, run seed: %d" % [cards.size(), card_deck.rng.seed])

func _on_player_leveled_up(new_level: int) -> void:
	print("Leveled up to %d!" % new_level)
	pending_level_ups += 1
	# If the card screen is already open, this level-up waits its turn
	if not level_up_screen.visible and not is_opening_card_ui:
		open_card_selection()

func open_card_selection() -> void:
	if is_opening_card_ui:
		return
		
	if not is_instance_valid(player):
		pending_level_ups = 0
		return

	is_opening_card_ui = true
	
	for child in card_container.get_children():
		card_container.remove_child(child)
		child.queue_free()

	var hp_ratio: float = player.hp / player.max_hp
	var hand := card_deck.generate_hand(player.level, hp_ratio, hand_size)
	# Start measuring performance fresh for the next hand
	PlayerStats.reset_performance()

	# Every card is maxed out: nothing to offer
	if hand.is_empty():
		pending_level_ups = 0
		level_up_screen.visible = false
		get_tree().paused = false
		is_opening_card_ui = false
		return

	for card_data in hand:
		var card_instance: Card = card_scene.instantiate()
		card_container.add_child(card_instance)
		card_instance.apply_data(card_data)
		card_instance.card_selected.connect(_on_card_chosen)

	level_up_screen.visible = true
	get_tree().paused = true
	
	card_pick_unlock_ms = Time.get_ticks_msec() + roundi(card_pick_delay * 1000.0)
	is_opening_card_ui = false
	
func _on_card_chosen(chosen_card: Card) -> void:
	# ignore clicks pressed too fast (likely misclick)
	if Time.get_ticks_msec() < card_pick_unlock_ms:
		return

	if chosen_card and chosen_card.data:
		apply_card_upgrade(chosen_card.data)

	for child in card_container.get_children():
		child.queue_free()

	pending_level_ups = maxi(pending_level_ups - 1, 0)
	if pending_level_ups > 0:
		open_card_selection()
	else:
		level_up_screen.visible = false
		get_tree().paused = false

func apply_card_upgrade(upgrade: CardData) -> void:
	if upgrade == null:
		return

	# Apply stat upgrades
	PlayerStats.apply_card(upgrade)

	# HP lives on the player, so health cards are applied there
	if is_instance_valid(player) and (upgrade.max_hp_bonus != 0.0 or upgrade.heal_on_pick > 0.0):
		player.apply_health_card(upgrade.max_hp_bonus, upgrade.heal_on_pick)

	card_picked.emit(upgrade)
	print("Selected upgrade: ", upgrade.card_name)

func update_timer_ui(total_seconds: int) -> void:
	print("update timer with ", total_seconds)
	var minutes := floori(total_seconds / 60.0)
	var seconds := total_seconds % 60
	timer_label.text = "Survive: %02d:%02d" % [minutes, seconds]

# boss bar takes the timer label's place for teh fight
func _on_boss_spawned(boss: Enemy) -> void:
	timer_label.visible = false
	boss_health_bar.track(boss)
	boss.enemy_death.connect(_on_boss_died)

func _on_boss_died(_boss: Enemy) -> void:
	timer_label.visible = true

func dead() -> void:
	#TODO Signal to wave manager to stop spawning things
	#$SpawnTimer.stop()
	death_screen.open()

func announce_boss(_boss: Enemy = null) -> void:
	timer_label.text = "BOSS INCOMING!"
	await get_tree().create_timer(2.0).timeout
	timer_label.text = ""

func wave_finish() -> void:
	timer_label.text = "WAVE COMPLETE!"
	wave_completed.emit()
	
func spawn_boss() -> void:
	if boss_scenes.is_empty():
		return

	var selected_boss_scene: PackedScene = boss_scenes.pick_random()
	var boss = selected_boss_scene.instantiate()

	boss.global_position = player.global_position + Vector2(randf_range(600.0, 1000.0), randf_range(600.0, 1000.0))

	get_tree().current_scene.add_child(boss)

func _on_heart_progress_changed(halves_collected: int) -> void:
	var heart_display := ""

	for i in range(RunProgress.MAX_HEART_HALVES):
		if i < halves_collected:
			heart_display += "♥ "
		else:
			heart_display += "♡ "

	heart_label.text = "HEART: " + heart_display
	if halves_collected >= RunProgress.MAX_HEART_HALVES and win_screen:
		win_screen.open()
