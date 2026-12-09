class_name ChaseCameraRig
extends Node3D

@export var target_path: NodePath
@export var follow_height: float = 2.0

var trauma: float = 0.0
var _target: Node3D

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D


func _ready() -> void:
	if not target_path.is_empty():
		var target_node: Node = get_node_or_null(target_path)
		if target_node is Node3D:
			_target = target_node as Node3D
		else:
			push_warning("ChaseCameraRig target_path must refer to a Node3D.")
		return

	var player_node: Node = get_tree().get_first_node_in_group(&"player")
	if player_node is Node3D:
		_target = player_node as Node3D
	else:
		push_warning("ChaseCameraRig could not find a Node3D in the 'player' group.")


func _process(delta: float) -> void:
	if is_instance_valid(_target):
		var desired_position: Vector3 = _target.global_position + Vector3.UP * follow_height
		global_position = global_position.lerp(desired_position, 1.0 - exp(-12.0 * delta))

		var forward: Vector3 = -_target.global_basis.z
		forward.y = 0.0
		if forward.length_squared() > 0.0001:
			look_at(global_position + forward.normalized(), Vector3.UP)

		var speed: float = _get_target_speed()
		camera.fov = lerpf(
			camera.fov,
			72.0 + 23.0 * (1.0 - exp(-speed / 28.0)),
			6.0 * delta
		)
		spring_arm.spring_length = lerpf(
			spring_arm.spring_length,
			5.5 + 1.8 * (speed / 65.0),
			5.0 * delta
		)

	trauma = maxf(0.0, trauma - 1.5 * delta)
	var shake_strength: float = trauma * trauma * 0.35
	camera.h_offset = randf_range(-1.0, 1.0) * shake_strength
	camera.v_offset = randf_range(-1.0, 1.0) * shake_strength


func _get_target_speed() -> float:
	if _target is RigidBody3D:
		return (_target as RigidBody3D).linear_velocity.length()
	if _target is CharacterBody3D:
		return (_target as CharacterBody3D).velocity.length()
	return 0.0
