extends Node

signal inventory_changed

const BASE_STATS: Dictionary = {
	"top_speed": 48.0,
	"drift_grip": 0.65,
	"regen_rate": 1.0,
}

var owned_parts: Dictionary = {} # StringName -> PartResource
var equipped_parts: Dictionary = {} # StringName -> PartResource


func reset_state() -> void:
	owned_parts.clear()
	equipped_parts.clear()


func purchase_part(part: PartResource) -> bool:
	if part == null or owned_parts.has(part.id):
		return false

	var pt: Node = get_node_or_null("/root/ProgressTracker")
	var gm: Node = get_node_or_null("/root/GameManager")
	if pt != null:
		var cr: int = int(pt.get("credits"))
		var shards_count: int = (pt.get("collected_shards") as Dictionary).size()
		if cr < part.cost_credits or shards_count < part.shards_required:
			return false
		if gm != null and int(gm.get("act_stage")) < part.act_required:
			return false
		pt.set("credits", cr - part.cost_credits)

	owned_parts[part.id] = part
	equip_part(part)
	return true


func equip_part(part: PartResource) -> void:
	if part == null or not owned_parts.has(part.id):
		return
	equipped_parts[part.id] = part
	_apply_to_active_player()
	inventory_changed.emit()


func apply_to_car(car: SolarCar) -> void:
	if car == null:
		return
	var computed: Dictionary = BASE_STATS.duplicate()
	var max_pulse: float = 35.0
	for part_var: Variant in equipped_parts.values():
		var part: PartResource = part_var as PartResource
		if part == null:
			continue
		for key: Variant in part.stat_modifiers.keys():
			if computed.has(key):
				computed[key] = float(computed[key]) + float(part.stat_modifiers[key])
		if part.pulse_radius_override > max_pulse:
			max_pulse = part.pulse_radius_override

	car.current_stats = computed
	car.max_pulse_radius = max_pulse


func _apply_to_active_player() -> void:
	if get_tree() == null:
		return
	var player: Node = get_tree().get_first_node_in_group(&"player")
	if player is SolarCar:
		apply_to_car(player as SolarCar)
