extends Node

var _intro_sent: bool = false
var _zone_lines: Dictionary = {
	&"North Salt Flats": "NADIA: Salt Flats telemetry clear. Watch lateral slip on wet brine.",
	&"Prism Docks": "NADIA: Prism Docks reached. Lumenite vaults ahead—use [E] Resonance Horn.",
	&"Sunken Causeway": "NADIA: Warning—causeway lies below 3.8m flood threshold. Monitor tide buffer.",
	&"Core Lighthouse": "KERNEL_ALERT: KAELEN_09 approaching Core Lighthouse. Low-tide breach window required.",
}


func _ready() -> void:
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm != null and gm.has_signal(&"act_stage_changed"):
		gm.connect(&"act_stage_changed", _on_act_stage_changed)

	if DisplayServer.get_name() != "headless":
		call_deferred("_send_opening_dispatch")


func _send_opening_dispatch() -> void:
	if _intro_sent:
		return
	_intro_sent = true
	var nb: Node = get_node_or_null("/root/NotificationBus")
	if nb != null:
		nb.call(&"push", "AETHELGARD DISPATCH // NADIA", "Unit KAELEN_09 online at Solis Cay. Recover Prismatic Shards before dusk tide reallocates the causeway.", &"info", 6.0)


func notify_zone_entered(zone_id: StringName) -> void:
	var pt: Node = get_node_or_null("/root/ProgressTracker")
	if pt == null:
		return
	var discovered: Dictionary = pt.get("discovered_zones") as Dictionary
	var already: bool = discovered.has(zone_id)
	pt.call(&"record_zone", zone_id)
	if not already and _zone_lines.has(zone_id):
		var nb: Node = get_node_or_null("/root/NotificationBus")
		if nb != null:
			nb.call(&"push", "SECTOR: " + String(zone_id).to_upper(), str(_zone_lines[zone_id]), &"info", 5.0)


func _on_act_stage_changed(new_stage: int) -> void:
	var nb: Node = get_node_or_null("/root/NotificationBus")
	if nb == null:
		return
	if new_stage == 2:
		nb.call(&"push", "ACT II // HARMONIC RESONANCE", "NADIA: Resonance Horn calibrated. Acoustic pulses now phase-shift Lumenite vaults.", &"info", 6.5)
	elif new_stage == 3:
		nb.call(&"push", "ACT III // CORE LIGHTHOUSE BREACH", "DIAGNOSTIC: Frustum culling & VRAM tide buffer exposed. Breach Core Lighthouse at low tide.", &"warn", 7.5)
