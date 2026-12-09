extends Node

signal os_toast_enqueued(payload: Dictionary)

const MAX_HISTORY: int = 40

var queue: Array[Dictionary] = []
var history: Array[Dictionary] = []


func push(title: String, body: String, severity: StringName = &"info", duration: float = 4.0) -> void:
	var final_title: String = title
	var final_body: String = body
	var final_severity: StringName = severity

	var gm: Node = get_node_or_null("/root/GameManager")
	if gm != null and int(gm.get("act_stage")) >= 3 and randf() < float(gm.get("simulation_glitch_level")):
		final_severity = &"system_glitch"
		final_title = "[KERNEL_OVERRIDE // " + title + "]"
		final_body += " :: VRAM_TIDAL_GC=ACTIVE"

	var clock_str: String = "00:00:00"
	if gm != null and gm.has_method(&"get_clock_str"):
		clock_str = str(gm.call(&"get_clock_str"))

	var msg: Dictionary = {
		"title": final_title,
		"body": final_body,
		"severity": final_severity,
		"duration": duration,
		"time": clock_str,
	}
	queue.append(msg)
	history.push_front(msg)
	if history.size() > MAX_HISTORY:
		history.pop_back()
	os_toast_enqueued.emit(msg)


func pop_next() -> Dictionary:
	if queue.is_empty():
		return {}
	return queue.pop_front() as Dictionary
