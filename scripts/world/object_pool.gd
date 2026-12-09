class_name ObjectPool
extends Node

var _pools: Dictionary = {}
var _scenes: Dictionary = {}


func register_pool(pool_id: StringName, scene: PackedScene, initial_count: int = 8) -> void:
	if scene == null:
		push_warning("ObjectPool.register_pool called with null scene for: " + String(pool_id))
		return
	_scenes[pool_id] = scene
	if not _pools.has(pool_id):
		_pools[pool_id] = [] as Array[Node]

	var bucket: Array = _pools[pool_id]
	for _i: int in range(initial_count):
		var instance: Node = scene.instantiate()
		_deactivate_node(instance)
		add_child(instance)
		bucket.append(instance)


func acquire(pool_id: StringName) -> Node:
	if not _pools.has(pool_id):
		push_warning("ObjectPool.acquire requested unregistered pool: " + String(pool_id))
		return null

	var bucket: Array = _pools[pool_id]
	var node: Node = null
	while not bucket.is_empty():
		var candidate: Variant = bucket.pop_back()
		if is_instance_valid(candidate):
			node = candidate as Node
			break

	if node == null:
		var scene: PackedScene = _scenes.get(pool_id, null) as PackedScene
		if scene == null:
			return null
		node = scene.instantiate()
		add_child(node)

	_activate_node(node)
	return node


func release(pool_id: StringName, node: Node) -> void:
	if not is_instance_valid(node):
		return
	if not _pools.has(pool_id):
		_pools[pool_id] = [] as Array[Node]

	_deactivate_node(node)
	if node.get_parent() != self:
		if node.get_parent() != null:
			node.get_parent().remove_child(node)
		add_child(node)

	var bucket: Array = _pools[pool_id]
	if not bucket.has(node):
		bucket.append(node)


func get_available_count(pool_id: StringName) -> int:
	if not _pools.has(pool_id):
		return 0
	return (_pools[pool_id] as Array).size()


func _activate_node(node: Node) -> void:
	if node is Node3D:
		(node as Node3D).visible = true
	node.process_mode = Node.PROCESS_MODE_INHERIT


func _deactivate_node(node: Node) -> void:
	if node.has_method(&"reset_item"):
		node.call(&"reset_item")
	if node is Node3D:
		(node as Node3D).visible = false
	node.process_mode = Node.PROCESS_MODE_DISABLED
