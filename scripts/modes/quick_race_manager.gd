class_name QuickRaceManager
extends Node

signal race_started(track: TrackResource)
signal checkpoint_reached(index: int, total: int)
signal race_finished(track: TrackResource, elapsed_sec: float, beat_par: bool)
signal race_failed(track: TrackResource, reason: String)

var active_track: TrackResource = null
var current_checkpoint_idx: int = 0
var elapsed_sec: float = 0.0


func start_race(track: TrackResource) -> bool:
	if track == null or track.checkpoints.is_empty():
		return false
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm != null and int(gm.get("act_stage")) < track.act_required:
		return false
	active_track = track
	current_checkpoint_idx = 0
	elapsed_sec = 0.0
	race_started.emit(track)
	return true


func step_race(delta: float, player_pos: Vector3, is_flooded: bool = false) -> void:
	if active_track == null:
		return
	elapsed_sec += delta
	if active_track.requires_low_tide and is_flooded:
		var failed: TrackResource = active_track
		active_track = null
		race_failed.emit(failed, "CAUSEWAY_FLOODED")
		return

	var target: Vector3 = active_track.checkpoints[current_checkpoint_idx]
	if player_pos.distance_to(target) <= 15.0:
		current_checkpoint_idx += 1
		checkpoint_reached.emit(current_checkpoint_idx, active_track.checkpoints.size())
		if current_checkpoint_idx >= active_track.checkpoints.size():
			finish_race(elapsed_sec)


func finish_race(final_time_sec: float) -> void:
	if active_track == null:
		return
	var finished_track: TrackResource = active_track
	active_track = null
	var beat_par: bool = final_time_sec <= finished_track.par_time_sec
	var pt: Node = get_node_or_null("/root/ProgressTracker")
	if pt != null:
		pt.call(&"record_race_time", finished_track.id, final_time_sec, finished_track.par_time_sec)
		var payout: int = finished_track.reward_credits + (finished_track.par_bonus_credits if beat_par else 0)
		pt.set("credits", int(pt.get("credits")) + payout)
	race_finished.emit(finished_track, final_time_sec, beat_par)
