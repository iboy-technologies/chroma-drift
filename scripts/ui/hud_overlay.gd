class_name HudOverlay
extends CanvasLayer

@export var speed_label: Label
@export var boost_bar: ProgressBar
@export var tide_label: Label
@export var act_label: Label
@export var progress_label: Label
@export var credits_label: Label


func _ready() -> void:
	var pt: Node = get_node_or_null("/root/ProgressTracker")
	if pt != null and pt.has_signal(&"progress_updated"):
		pt.connect(&"progress_updated", _on_progress_updated)
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm != null and gm.has_signal(&"act_stage_changed"):
		gm.connect(&"act_stage_changed", _on_act_changed)
	_refresh_meta()


func _process(_delta: float) -> void:
	if get_tree() == null:
		return
	var player: Node = get_tree().get_first_node_in_group(&"player")
	if player is SolarCar:
		var car: SolarCar = player as SolarCar
		if speed_label != null:
			var kmh: int = roundi(car.linear_velocity.length() * 3.6)
			speed_label.text = "%d KM/H" % kmh
		if boost_bar != null:
			boost_bar.value = car.boost_charge

	var tide_node: Node = get_tree().current_scene.get_node_or_null("TidalManager") if get_tree().current_scene != null else null
	if tide_node is TidalManager and tide_label != null:
		var tm: TidalManager = tide_node as TidalManager
		var status: String = "FLOODING" if tm.is_flooded else "NOMINAL"
		tide_label.text = "TIDE: %.1fm [%s]" % [tm.current_height_m, status]

	var pt: Node = get_node_or_null("/root/ProgressTracker")
	if pt != null and credits_label != null:
		credits_label.text = "%d CR" % int(pt.get("credits"))


func _on_progress_updated(total_percent: float) -> void:
	if progress_label != null:
		progress_label.text = "SYNC: %.1f%%" % total_percent


func _on_act_changed(new_stage: int) -> void:
	if act_label != null:
		act_label.text = "ACT %d" % new_stage


func _refresh_meta() -> void:
	var pt: Node = get_node_or_null("/root/ProgressTracker")
	if pt != null and progress_label != null:
		progress_label.text = "SYNC: %.1f%%" % float(pt.call(&"get_completion_percent"))
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm != null and act_label != null:
		act_label.text = "ACT %d" % int(gm.get("act_stage"))
