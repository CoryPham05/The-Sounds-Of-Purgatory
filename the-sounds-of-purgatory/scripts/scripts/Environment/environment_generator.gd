@tool
class_name EnvironmentGenerator
extends Node2D

# random
@export var world_seed: int = 0:
	set(v): world_seed = v; _rebuild()
@export var randomize_seed: bool = false:
	set(v): randomize_seed = v; _rebuild()

# chunks
# noise texels per side of chunk
@export_range(16, 1024) var chunk_texels: int = 256:
	set(v): chunk_texels = v; _rebuild()
# world pixels per texel
@export_range(1, 32) var texel_size: int = 8:
	set(v): texel_size = v; _rebuild()
# number of chunks loaded around the camera
@export_range(1, 4) var load_radius: int = 1

# ground appearances
@export var ground_material: ShaderMaterial:
	set(v): ground_material = v; _rebuild()
@export var grass_patch_noise: NoiseTexture2D:
	set(v): grass_patch_noise = v; _rebuild()
@export var grass_shade_noise: NoiseTexture2D:
	set(v): grass_shade_noise = v; _rebuild()
@export var dirt_shade_noise: NoiseTexture2D:
	set(v): dirt_shade_noise = v; _rebuild()

# scattered objects
@export_group("Scatter")
@export var grass_objects: Array[ScatterObject] = []:
	set(v): grass_objects = v; _rebuild()
@export var dirt_objects: Array[ScatterObject] = []:
	set(v): dirt_objects = v; _rebuild()
# max objects per chunk per surface type
@export var grass_max_per_chunk: int = 8:
	set(v): grass_max_per_chunk = v; _rebuild()
@export var dirt_max_per_chunk: int = 8:
	set(v): dirt_max_per_chunk = v; _rebuild()

@export_group("Beat Pulse")
@export_range(0.0, 3.0) var pulse_strength: float = 0.8
@export_range(0.05, 1.0) var pulse_fade_beats: float = 0.8 # fraction of beat

# threshold for objects to be placed on grass
const GRASS_SURFACE_THRESHOLD := 0.9
const ATTEMPTS_PER_OBJECT := 20

var _noise: FastNoiseLite
var _material: ShaderMaterial
var _chunks := {}
var _chunk_images := {}
var _chunk_objects := {}
var _objects_root: Node2D
var _pulse_tween: Tween


func _ready() -> void:
	# put environment at the back
	z_index = -100
	y_sort_enabled = true
	
	_objects_root = Node2D.new()
	_objects_root.z_as_relative = false
	_objects_root.z_index = 0
	_objects_root.y_sort_enabled = true
	add_child(_objects_root)
	
	# the Conductor autoload doesn't run in the editor
	if not Engine.is_editor_hint():
		Conductor.beat_occurred.connect(_on_beat_occurred)
	
	if randomize_seed and not Engine.is_editor_hint():
		world_seed = randi() # setter rebuilds
		print("EnvironmentGenerator world_seed: ", world_seed)
	else:
		_rebuild()


func _process(_delta: float) -> void:
	_update_chunks(_view_center())


func _view_center() -> Vector2:
	if Engine.is_editor_hint():
		return global_position
	var cam := get_viewport().get_camera_2d()
	return cam.get_screen_center_position() if cam else global_position


func chunk_world_size() -> float:
	return float(chunk_texels * texel_size)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for c in _chunks.values():
		c.queue_free()
	for o in _chunk_objects.values():
		o.queue_free()
	_chunks.clear()
	_chunk_images.clear()
	_chunk_objects.clear()
	_noise = null
	_material = null
	if grass_patch_noise == null or not (grass_patch_noise.noise is FastNoiseLite) or ground_material == null:
		return

	# copy to preserve assets
	_noise = grass_patch_noise.noise.duplicate()
	_noise.seed = world_seed
	
	var grass_shade_noise_copy = grass_shade_noise.duplicate(true)
	grass_shade_noise_copy.noise.seed = world_seed + 1
	
	var dirt_shade_noise_copy = dirt_shade_noise.duplicate(true)
	dirt_shade_noise_copy.noise.seed = world_seed + 2
	
	_material = ground_material.duplicate()
	_material.set_shader_parameter("grass_shade_tex", grass_shade_noise_copy)
	_material.set_shader_parameter("dirt_shade_tex", dirt_shade_noise_copy)
	
	_update_chunks(_view_center())


func _update_chunks(center: Vector2) -> void:
	if _noise == null or _material == null:
		return
	# world to chunk coordinates
	var cc := Vector2i((to_local(center) / chunk_world_size()).floor())

	# spawn new chunks and mark wanted chunks
	var wanted := {}
	for y in range(cc.y - load_radius, cc.y + load_radius + 1):
		for x in range(cc.x - load_radius, cc.x + load_radius + 1):
			var key := Vector2i(x, y)
			wanted[key] = true
			if not _chunks.has(key):
				_spawn_chunk(key)
	
	# despawn unwanted chunks
	for key in _chunks.keys():
		if not wanted.has(key):
			_chunks[key].queue_free()
			_chunks.erase(key)
			_chunk_images.erase(key)
			if _chunk_objects.has(key):
				_chunk_objects[key].queue_free()
				_chunk_objects.erase(key)


func _spawn_chunk(key: Vector2i) -> void:
	# make this chunk's first texel last chunk's last for seamlessness
	_noise.offset = Vector3(key.x * chunk_texels, key.y * chunk_texels, 0)
	
	var img := _noise.get_image(chunk_texels + 1, chunk_texels + 1, false, false, false)
	
	var spr := Sprite2D.new()
	spr.texture = ImageTexture.create_from_image(img)
	spr.material = _material
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	spr.centered = false
	spr.region_enabled = true
	spr.region_rect = Rect2(0.5, 0.5, chunk_texels, chunk_texels)
	spr.scale = Vector2(texel_size, texel_size)
	spr.position = Vector2(key) * chunk_world_size()
	
	add_child(spr)
	_chunks[key] = spr
	_chunk_images[key] = img
	# scatter objects on chunk
	_scatter_chunk(key)


func _scatter_chunk(key: Vector2i) -> void:
	if _objects_root == null or (grass_objects.is_empty() and dirt_objects.is_empty()):
		return
	var size := chunk_world_size()
	var origin := Vector2(key) * size

	# half largest radius per side margins keeps objects in neighbouring chunks
	# at least max_radius apart
	var margin := _max_radius() * 0.5
	if margin * 2.0 >= size:
		return

	# new rng seeded on chunk coordinates and world seed
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, key.x, key.y])

	# create parent for objects
	var holder := Node2D.new()
	holder.y_sort_enabled = true
	_objects_root.add_child(holder)
	_chunk_objects[key] = holder

	var placed: Array = [] # [position, radius]
	var grass_count := 0
	var dirt_count := 0

	for i in (grass_max_per_chunk + dirt_max_per_chunk) * ATTEMPTS_PER_OBJECT:
		if grass_count >= grass_max_per_chunk and dirt_count >= dirt_max_per_chunk:
			break
		var p := origin + Vector2(rng.randf_range(margin, size - margin), rng.randf_range(margin, size - margin))

		# grass at this point
		var wp := to_global(p)
		var g := grass_at(wp)
		if g > 1.0 - GRASS_SURFACE_THRESHOLD and g < GRASS_SURFACE_THRESHOLD:
			# patch edge
			continue
		var on_grass := is_grass(wp)
		if (on_grass and grass_count >= grass_max_per_chunk) or (not on_grass and dirt_count >= dirt_max_per_chunk):
			# surface full
			continue
		var pool := grass_objects if on_grass else dirt_objects

		# pick object from pool
		var obj := _pick_weighted(pool, rng)
		if obj == null or obj.scene == null:
			continue

		# verify object spacing
		var ok := true
		for q in placed:
			var r := maxf(obj.min_radius, q[1])
			if p.distance_squared_to(q[0]) < r * r:
				ok = false
				break
		if not ok:
			# object too close, try again
			continue

		var inst := obj.scene.instantiate()
		if inst is Node2D:
			inst.position = p
		holder.add_child(inst)
		placed.append([p, obj.min_radius])

		if on_grass:
			grass_count += 1
		else:
			dirt_count += 1


func _pick_weighted(pool: Array[ScatterObject], rng: RandomNumberGenerator) -> ScatterObject:
	# count total weight
	var total := 0.0
	for o in pool:
		if o:
			total += maxf(o.frequency, 0.0)
	if total <= 0.0:
		return null
	
	# choose random
	var r := rng.randf() * total
	for o in pool:
		if o:
			r -= maxf(o.frequency, 0.0)
			if r < 0.0:
				return o
	return null


func _max_radius() -> float:
	var m := 0.0
	for o in grass_objects + dirt_objects:
		if o:
			m = maxf(m, o.min_radius)
	return m


func grass_at(world_pos: Vector2) -> float:
	var local := to_local(world_pos)
	var key := Vector2i((local / chunk_world_size()).floor())
	var img: Image = _chunk_images.get(key)
	if img == null:
		# return 0 outside of loaded chunks
		return 0.0

	var t := (local - Vector2(key) * chunk_world_size()) / texel_size
	var x := clampi(roundi(t.x), 0, img.get_width() - 1)
	var y := clampi(roundi(t.y), 0, img.get_height() - 1)
	var threshold := _get_param("grass_threshold", 0.62)
	var soft := _get_param("edge_softness", 0.03)
	# duplicated logic from shader: refer to environment.gdshader for source of truth
	return smoothstep(threshold - soft, threshold + soft, img.get_pixel(x, y).r)


func _get_param(param_name: String, fallback: float) -> float:
	var v = _material.get_shader_parameter(param_name) if _material else null
	return fallback if v == null else float(v)


func is_grass(world_pos: Vector2) -> bool:
	return grass_at(world_pos) > 0.5


func set_pulse(amount: float) -> void:
	if _material:
		_material.set_shader_parameter("pulse", amount)


func _on_beat_occurred(_beat: int, _bar: int) -> void:
	if pulse_strength <= 0.0 or Conductor.current_tempo <= 0.0:
		return
	if _pulse_tween and _pulse_tween.is_valid():
		_pulse_tween.kill()
	
	# jump to full brightness on the beat then ease back down
	var fade_time: float = 60.0 / Conductor.current_tempo * pulse_fade_beats
	_pulse_tween = create_tween()
	_pulse_tween.tween_method(set_pulse, pulse_strength, 0.0, fade_time) \
		.set_trans(Tween.TRANS_QUAD) \
		.set_ease(Tween.EASE_OUT)
