extends Node

@export_range(-40.0, 6.0, 0.5) var volume: float = -6.0
## Audio bus for all sound effects (created at startup if missing), so a
## settings menu can change SFX volume separately from music.
@export var bus: StringName = &"SFX"
## Max copies of the same sound playing at once. Stops 20 bullet hits in
## one frame from stacking into one loud, distorted sound.
@export_range(1, 16) var max_voices_per_sound: int = 5
## Small random pitch change on every sound so repeats don't sound identical.
## Set to 0 to turn it off.
@export_range(0.0, 0.3, 0.01) var pitch_variation: float = 0.05
## Card select sound goes up in pitch by this much per rarity step.
@export_range(0.0, 0.5, 0.01) var rarity_pitch_step: float = 0.1

# Tip: any slot also accepts an AudioStreamRandomizer (New AudioStreamRandomizer
# in the Inspector) to pick between several versions of a sound.

@export_group("Player")
@export var shot_perfect_sound: AudioStream
@export var shot_good_sound: AudioStream
@export var shot_miss_sound: AudioStream
@export var dash_perfect_sound: AudioStream
@export var dash_good_sound: AudioStream
@export var dash_miss_sound: AudioStream
@export var player_hurt_sound: AudioStream
@export var player_death_sound: AudioStream
@export var level_up_sound: AudioStream

@export_group("Enemies")
@export var enemy_hit_sound: AudioStream
@export var enemy_death_sound: AudioStream
@export var melee_windup_sound: AudioStream
@export var ranged_shoot_sound: AudioStream
@export var summon_sound: AudioStream

@export_group("Boss")
@export var boss_spawn_sound: AudioStream
@export var boss_lunge_windup_sound: AudioStream
@export var boss_slam_warning_sound: AudioStream
@export var hazard_explode_sound: AudioStream
@export var boss_death_sound: AudioStream

@export_group("UI")
@export var card_hover_sound: AudioStream
@export var card_select_sound: AudioStream
@export var button_sound: AudioStream

@export_group("Stingers")
@export var wave_complete_sound: AudioStream
@export var boss_incoming_sound: AudioStream

# How many copies of each sound are playing right now
var _active_voices: Dictionary = {}


func _ready() -> void:
	_ensure_bus(bus)
	get_tree().node_added.connect(_on_node_added)

	# Nodes that were already in the scene before this manager was ready
	# (the player, the pause menu buttons) never trigger node_added, so
	# connect to them now.
	for node in get_tree().root.find_children("*", "", true, false):
		_on_node_added(node)

	# Main scene signals (wave end, card picked)
	var main = get_parent()
	if main and main.has_signal("wave_completed"):
		main.wave_completed.connect(play_ui_sound.bind(wave_complete_sound))
		main.card_picked.connect(play_card_select)


func _on_node_added(node: Node) -> void:
	# enemy and player does not know sfx exist, sfx observes when
	# the enemy enters the scene and connects itself to the enemy
	# signal.
	if node is MeleeBoss:
		play_sound(boss_spawn_sound)
		node.hit.connect(play_enemy_hit)
		node.enemy_death.connect(play_sound.bind(boss_death_sound).unbind(1))
		node.lunge_windup_started.connect(play_sound.bind(boss_lunge_windup_sound))
		node.slam_windup_started.connect(play_sound.bind(boss_slam_warning_sound))
	elif node is Enemy:
		node.hit.connect(play_enemy_hit)
		node.enemy_death.connect(play_enemy_death)
		if node is MeleeEnemy:
			node.windup_started.connect(play_sound.bind(melee_windup_sound))
		elif node is RangedEnemy:
			node.fired.connect(play_sound.bind(ranged_shoot_sound))
		elif node is SummonerEnemy:
			node.summoned.connect(play_sound.bind(summon_sound))
	elif node is WaveManager:
		node.boss_incoming.connect(play_ui_sound.bind(boss_incoming_sound).unbind(1))
	elif node is MeleeBossHazard:
		node.exploded.connect(play_sound.bind(hazard_explode_sound))
	elif node is Player:
		node.shot_fired.connect(play_shot)
		node.dashed.connect(play_dash)
		node.hurt.connect(play_player_hurt)
		node.death.connect(play_sound.bind(player_death_sound))
		# The game pauses right after levelling up, so this is a UI sound
		# (unbind drops the level number the signal sends; bind adds the sound)
		node.leveled_up.connect(play_ui_sound.bind(level_up_sound).unbind(1))
	elif node is Card:
		node.mouse_entered.connect(play_ui_sound.bind(card_hover_sound))
		# The select sound comes from main's card_picked signal instead, so
		# clicks ignored by the card pick delay don't make a sound.
	elif node is Button:
		# Pause menu buttons
		node.pressed.connect(play_ui_sound.bind(button_sound))


func play_shot(grade: TimingJudge.TimingGrade) -> void:
	match grade:
		TimingJudge.TimingGrade.PERFECT:
			play_sound(shot_perfect_sound)
		TimingJudge.TimingGrade.GOOD:
			play_sound(shot_good_sound)
		TimingJudge.TimingGrade.MISS:
			play_sound(shot_miss_sound)


func play_dash(grade: TimingJudge.TimingGrade) -> void:
	match grade:
		TimingJudge.TimingGrade.PERFECT:
			play_sound(dash_perfect_sound)
		TimingJudge.TimingGrade.GOOD:
			play_sound(dash_good_sound)
		TimingJudge.TimingGrade.MISS:
			play_sound(dash_miss_sound)


func play_enemy_hit(_damage: float, _hit_pos: Vector2) -> void:
	play_sound(enemy_hit_sound)


func play_enemy_death(_enemy: Enemy) -> void:
	play_sound(enemy_death_sound)


func play_player_hurt(_damage: float) -> void:
	play_sound(player_hurt_sound)


func play_card_select(card: CardData) -> void:
	var rarity: int = card.rarity if card else 0
	# Rarer cards play the same sound at a higher pitch
	play_ui_sound(card_select_sound, 1.0 + rarity * rarity_pitch_step)


## UI sounds keep playing while the game is paused (card screen, pause menu).
func play_ui_sound(sound: AudioStream, pitch: float = 1.0) -> void:
	play_sound(sound, pitch, true)


## Gameplay sounds pause with the game; set ignore_pause for UI sounds.
func play_sound(sound: AudioStream, pitch: float = 1.0, ignore_pause: bool = false) -> void:
	if not sound:
		return
	if _active_voices.get(sound, 0) >= max_voices_per_sound:
		return

	var audio_player := AudioStreamPlayer.new()
	audio_player.stream = sound
	audio_player.volume_db = volume
	audio_player.bus = bus
	audio_player.pitch_scale = pitch * randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
	audio_player.process_mode = Node.PROCESS_MODE_ALWAYS if ignore_pause else Node.PROCESS_MODE_PAUSABLE

	_active_voices[sound] = _active_voices.get(sound, 0) + 1
	# delete player when the sound ends
	audio_player.finished.connect(_on_sound_finished.bind(sound, audio_player))
	add_child(audio_player)
	audio_player.play()


func _on_sound_finished(sound: AudioStream, audio_player: AudioStreamPlayer) -> void:
	_active_voices[sound] = maxi(_active_voices.get(sound, 1) - 1, 0)
	audio_player.queue_free()


## Creates the bus at runtime if the project doesn't have it yet.
func _ensure_bus(bus_name: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, &"Master")
