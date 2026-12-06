extends Node

@export_range(-40.0, 6.0, 0.5) var volume: float = -6.0

@export var shot_perfect_sound: AudioStream
@export var shot_good_sound: AudioStream
@export var shot_miss_sound: AudioStream

@export var enemy_hit_sound: AudioStream
@export var enemy_death_sound: AudioStream
@export var player_hurt_sound: AudioStream


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)

	# player already exists in the tree
	for node in get_tree().get_nodes_in_group("player"):
		_on_node_added(node)


func _on_node_added(node: Node) -> void:
	# enemy and player does not know sfx exist, sfx observes when
	# the enemy enters the scene and connects itself to the enemy
	# signal.
	if node is Enemy:
		node.hit.connect(play_enemy_hit)
		node.enemy_death.connect(play_enemy_death)
	elif node is Player:
		node.shot_fired.connect(play_shot)
		node.hurt.connect(play_player_hurt)


func play_shot(grade: TimingJudge.TimingGrade) -> void:
	match grade:
		TimingJudge.TimingGrade.PERFECT:
			play_sound(shot_perfect_sound)
		TimingJudge.TimingGrade.GOOD:
			play_sound(shot_good_sound)
		TimingJudge.TimingGrade.MISS:
			play_sound(shot_miss_sound)


func play_enemy_hit(_damage: float, _hit_pos: Vector2) -> void:
	play_sound(enemy_hit_sound)


func play_enemy_death(_enemy: Enemy) -> void:
	play_sound(enemy_death_sound)


func play_player_hurt(_damage: float) -> void:
	play_sound(player_hurt_sound)


func play_sound(sound: AudioStream) -> void:
	if not sound:
		return
	var audio_player := AudioStreamPlayer.new()
	audio_player.stream = sound
	audio_player.volume_db = volume
	
	# delete player when the sound ends
	audio_player.finished.connect(audio_player.queue_free)
	add_child(audio_player)
	audio_player.play()
