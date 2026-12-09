class_name TidalManager
extends Node3D

signal tide_level_changed(height_m: float, is_flooded: bool)

@export var cycle_duration_sec: float = 600.0
@export var base_height_m: float = 0.3
@export var peak_height_m: float = 4.8
@export var flood_threshold_m: float = 3.8
@export var time_scale: float = 1.0

var elapsed_time_sec: float = 0.0
var current_height_m: float = 0.3
var is_flooded: bool = false


func _process(delta: float) -> void:
	step_tide(delta * time_scale)


func step_tide(delta_sec: float) -> void:
	elapsed_time_sec = fposmod(elapsed_time_sec + delta_sec, cycle_duration_sec)
	var new_height: float = evaluate_tide_height(elapsed_time_sec)
	var new_flooded: bool = new_height >= flood_threshold_m
	if not is_equal_approx(new_height, current_height_m) or new_flooded != is_flooded:
		current_height_m = new_height
		is_flooded = new_flooded
		position.y = current_height_m
		tide_level_changed.emit(current_height_m, is_flooded)


## Models the 10-minute dusk memory-reallocation curve (peak between 4m and 6m).
func evaluate_tide_height(time_sec: float) -> float:
	var norm: float = fposmod(time_sec, cycle_duration_sec) / cycle_duration_sec
	var bell: float = exp(-pow((norm - 0.5) / 0.21, 2.0))
	return lerpf(base_height_m, peak_height_m, bell)
