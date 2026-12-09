class_name ContractManager
extends Node

signal contract_started(contract: ContractResource)
signal contract_completed(contract: ContractResource)
signal contract_failed(contract: ContractResource, reason: String)

var active_contract: ContractResource = null
var time_remaining_sec: float = 0.0


func start_contract(contract: ContractResource) -> bool:
	if contract == null:
		return false
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm != null and int(gm.get("act_stage")) < contract.act_required:
		return false
	active_contract = contract
	time_remaining_sec = contract.time_limit_sec
	contract_started.emit(contract)
	return true


func step_contract(delta: float, player_pos: Vector3) -> void:
	if active_contract == null:
		return
	if active_contract.time_limit_sec > 0.0:
		time_remaining_sec -= delta
		if time_remaining_sec <= 0.0:
			var failed: ContractResource = active_contract
			active_contract = null
			contract_failed.emit(failed, "TIME_EXPIRED")
			return

	if player_pos.distance_to(active_contract.target_position) <= 18.0:
		complete_active_contract()


func complete_active_contract() -> void:
	if active_contract == null:
		return
	var done: ContractResource = active_contract
	active_contract = null
	var pt: Node = get_node_or_null("/root/ProgressTracker")
	if pt != null:
		pt.call(&"record_contract", done.id, done.reward_credits, done.reward_reputation)
	contract_completed.emit(done)
