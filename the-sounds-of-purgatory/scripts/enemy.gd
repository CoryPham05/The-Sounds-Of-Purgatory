extends CharacterBody2D


@export var speed: float = 100.0
@export var max_hp: float = 50.0
@export var collision_damage: float = 10.0
@export var damage_interval: float = 0.5
@export var flash_duration: float = 0.2
@export var damage_popup_scene: PackedScene

var hp: float
var player: Node2D = null
var damage_cd: float = 0.0
var flash_tween: Tween = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox: Area2D = get_node_or_null("Hitbox")

func _ready() -> void:
	hp = max_hp
	player = get_tree().get_first_node_in_group("player")


func _physics_process(delta: float) -> void:
	if is_instance_valid(player):
		var direction := global_position.direction_to(player.global_position)
		velocity = direction * speed
		move_and_slide()
	
	if damage_cd > 0.0:
		damage_cd -= delta
	elif hitbox:
		for body in hitbox.get_overlapping_bodies():
			if body.is_in_group("player") and body.has_method("take_damage"):
				body.take_damage(collision_damage)
				damage_cd = damage_interval
				break


func take_damage(damage: float, 
hit_pos: Vector2 = global_position) -> void:
	hp -= damage
	flash_hit()
	spawn_damage_popup(damage, hit_pos)
	if hp <= 0.0:
		queue_free()
		
func spawn_damage_popup(amount: float, spawn_pos: Vector2) -> void:
	if not damage_popup_scene:
		return
	var popup := damage_popup_scene.instantiate()
	popup.global_position = spawn_pos
	get_tree().current_scene.add_child(popup)
	popup.setup(amount)

func flash_hit() -> void:
	if sprite and sprite.material is ShaderMaterial:
		if flash_tween and flash_tween.is_valid():
			flash_tween.kill()
		sprite.material.set_shader_parameter("flash_amount", 1.0)
		flash_tween = create_tween()
		flash_tween.tween_property(sprite.material, "shader_parameter/flash_amount", 0.0, flash_duration)
