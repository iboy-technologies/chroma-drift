class_name CoreLighthouseTerminal
extends Area3D

signal terminal_breached

var breached: bool = false


func can_breach(tide_height_m: float) -> bool:
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm == null:
		return false
	return int(gm.get("act_stage")) >= 3 and tide_height_m < 3.8


func attempt_breach(tide_height_m: float) -> bool:
	if breached or not can_breach(tide_height_m):
		return false
	breached = true
	RenderingServer.global_shader_parameter_set(&"sim_wireframe_mix", 1.0)
	var nb: Node = get_node_or_null("/root/NotificationBus")
	if nb != null:
		nb.call(&"push", "MASTER SAVE-STATE TERMINAL", "KAELEN_09 pathfinding loop verified. Coastline simulation stabilized.", &"system_glitch", 8.0)
	terminal_breached.emit()
	return true
