class_name ChunkStreamer
extends Node3D

signal chunk_loaded(coord: Vector2i, chunk: Node3D)
signal chunk_unloaded(coord: Vector2i)

const DEFAULT_CHUNK_PATH: String = "res://scenes/world/chunks/chunk_template.tscn"

@export var chunk_size: float = 500.0
@export var active_radius: int = 1
@export var chunk_scene_override: PackedScene = null
@export var target_group: StringName = &"player"

var loaded_chunks: Dictionary = {}
var current_cell: Vector2i = Vector2i(999999, 999999)

var _cached_chunk_scene: PackedScene = null


func _process(_delta: float) -> void:
	var player_node: Node = get_tree().get_first_node_in_group(target_group)
	if player_node is Node3D:
		update_streaming((player_node as Node3D).global_position)


func update_streaming(player_world_pos: Vector3) -> void:
	var cell: Vector2i = Vector2i(
		floori(player_world_pos.x / chunk_size),
		floori(player_world_pos.z / chunk_size)
	)
	if cell == current_cell:
		return
	current_cell = cell

	var desired: Dictionary = {}
	for dx: int in range(-active_radius, active_radius + 1):
		for dz: int in range(-active_radius, active_radius + 1):
			desired[cell + Vector2i(dx, dz)] = true

	var existing_coords: Array = loaded_chunks.keys()
	for coord_var: Variant in existing_coords:
		var coord: Vector2i = coord_var as Vector2i
		if not desired.has(coord):
			var old_chunk: Node3D = loaded_chunks[coord] as Node3D
			loaded_chunks.erase(coord)
			if is_instance_valid(old_chunk):
				old_chunk.queue_free()
			chunk_unloaded.emit(coord)

	for coord_var: Variant in desired.keys():
		var coord: Vector2i = coord_var as Vector2i
		if not loaded_chunks.has(coord):
			var chunk_node: Node3D = _instantiate_chunk(coord)
			add_child(chunk_node)
			loaded_chunks[coord] = chunk_node
			chunk_loaded.emit(coord, chunk_node)


func _instantiate_chunk(coord: Vector2i) -> Node3D:
	var scene: PackedScene = _resolve_chunk_scene()
	var chunk_node: Node3D
	if scene != null:
		chunk_node = scene.instantiate() as Node3D
	else:
		chunk_node = _create_fallback_chunk()

	chunk_node.name = "Chunk_%d_%d" % [coord.x, coord.y]
	chunk_node.position = Vector3((float(coord.x) + 0.5) * chunk_size, 0.5, (float(coord.y) + 0.5) * chunk_size)
	return chunk_node


func _resolve_chunk_scene() -> PackedScene:
	if chunk_scene_override != null:
		return chunk_scene_override
	if _cached_chunk_scene == null and ResourceLoader.exists(DEFAULT_CHUNK_PATH):
		_cached_chunk_scene = load(DEFAULT_CHUNK_PATH) as PackedScene
	return _cached_chunk_scene


func _create_fallback_chunk() -> Node3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.set_meta(&"surface_friction", 0.65)
	var col: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(chunk_size, 1.0, chunk_size)
	col.shape = box
	col.position = Vector3(chunk_size * 0.5, -0.5, chunk_size * 0.5)
	body.add_child(col)
	return body
