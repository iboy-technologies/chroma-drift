extends Node

signal progress_updated(total_percent: float)

const TOTAL_SHARDS: int = 24
const TOTAL_CONTRACTS: int = 12
const TOTAL_ZONES: int = 5
const TOTAL_TRACKS: int = 6

var discovered_zones: Dictionary = {&"Solis Cay": true}
var collected_shards: Dictionary = {}
var completed_contracts: Dictionary = {}
var race_best_times: Dictionary = {}
var track_par_times: Dictionary = {}
var credits: int = 250
var reputation: int = 0


func reset_state() -> void:
	discovered_zones = {&"Solis Cay": true}
	collected_shards = {}
	completed_contracts = {}
	race_best_times = {}
	credits = 250
	reputation = 0


func count_beaten_par(best_times: Dictionary) -> int:
	var count: int = 0
	for track_id: Variant in best_times.keys():
		var best: float = float(best_times[track_id])
		var par: float = float(track_par_times.get(track_id, INF))
		if best > 0.0 and best <= par:
			count += 1
	return count


func get_completion_percent() -> float:
	var s: float = float(collected_shards.size()) / float(TOTAL_SHARDS)
	var c: float = float(completed_contracts.size()) / float(TOTAL_CONTRACTS)
	var z: float = float(discovered_zones.size()) / float(TOTAL_ZONES)
	var r: float = float(count_beaten_par(race_best_times)) / float(TOTAL_TRACKS)
	return clampf((s * 40.0) + (c * 35.0) + (z * 15.0) + (r * 10.0), 0.0, 100.0)


func record_shard(shard_id: StringName) -> void:
	collected_shards[shard_id] = true
	evaluate_act_progression()
	progress_updated.emit(get_completion_percent())


func record_contract(contract_id: StringName, reward_cr: int, reward_rep: int) -> void:
	if not completed_contracts.has(contract_id):
		completed_contracts[contract_id] = true
		credits += reward_cr
		reputation += reward_rep
		evaluate_act_progression()
		progress_updated.emit(get_completion_percent())


func record_zone(zone_id: StringName) -> void:
	if not discovered_zones.has(zone_id):
		discovered_zones[zone_id] = true
		evaluate_act_progression()
		progress_updated.emit(get_completion_percent())


func record_race_time(track_id: StringName, time_sec: float, par_sec: float) -> void:
	track_par_times[track_id] = par_sec
	var prev_best: float = float(race_best_times.get(track_id, INF))
	if time_sec < prev_best:
		race_best_times[track_id] = time_sec
	evaluate_act_progression()
	progress_updated.emit(get_completion_percent())


func evaluate_act_progression() -> void:
	var pct: float = get_completion_percent()
	var gm: Node = get_node_or_null("/root/GameManager")
	var nb: Node = get_node_or_null("/root/NotificationBus")
	if gm == null:
		return

	var current_act: int = int(gm.get("act_stage"))
	if pct >= 70.0 and current_act < 3:
		gm.call(&"set_act_stage", 3)
		if nb != null:
			nb.call(&"push", "ANOMALY DETECTED", "Core Lighthouse barrier offline. Tide buffer unstable.", &"warn", 6.0)
	elif pct >= 30.0 and current_act < 2:
		gm.call(&"set_act_stage", 2)
		if nb != null:
			nb.call(&"push", "FREQUENCY UNLOCKED", "Resonance Horn calibrated for Lumenite vaults.", &"info", 5.0)
