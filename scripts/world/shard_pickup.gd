class_name ShardPickup
extends Area3D

@export var shard_id: StringName = &"shard_01"
@export var zone_id: StringName = &"Solis Cay"

@onready var _mesh: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	add_to_group(&"shard")
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _mesh != null:
		_mesh.rotate_y(delta * 1.8)
		_mesh.position.y = 1.2 + sin(Time.get_ticks_msec() * 0.003) * 0.25


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group(&"player"):
		return
	var pt: Node = get_node_or_null("/root/ProgressTracker")
	if pt != null:
		pt.call(&"record_shard", shard_id)
		pt.set("credits", int(pt.get("credits")) + 100)
	var nb: Node = get_node_or_null("/root/NotificationBus")
	if nb != null:
		nb.call(&"push", "PRISMATIC SHARD RECOVERED", "%s synchronized (+100 CR)." % String(shard_id).to_upper(), &"info", 3.5)
	var pae: Node = get_node_or_null("/root/ProceduralAudioEngine")
	if pae != null and pae.has_method(&"trigger_resonance_chime"):
		pae.call(&"trigger_resonance_chime")
	queue_free()
