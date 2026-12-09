extends Node

signal act_stage_changed(new_stage: int)

var act_stage: int = 1
var simulation_glitch_level: float = 0.0
var sim_clock_seconds: float = 16.0 * 3600.0 + 42.0 * 60.0 # Starts at 16:42 (late afternoon)


func _process(delta: float) -> void:
	sim_clock_seconds = fposmod(sim_clock_seconds + delta * 12.0, 86400.0)


func set_act_stage(stage: int) -> void:
	if stage == act_stage:
		return
	act_stage = stage
	if act_stage >= 3:
		simulation_glitch_level = 0.65
		RenderingServer.global_shader_parameter_set(&"sim_wireframe_mix", 0.45)
	act_stage_changed.emit(act_stage)


func get_clock_str() -> String:
	var total_sec: int = int(sim_clock_seconds) % 86400
	var hours: int = total_sec / 3600
	var minutes: int = (total_sec % 3600) / 60
	var seconds: int = total_sec % 60
	return "%02d:%02d:%02d" % [hours, minutes, seconds]
