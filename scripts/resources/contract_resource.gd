class_name ContractResource
extends Resource

@export var id: StringName = &""
@export var title: String = ""
@export var contract_type: StringName = &"DELIVERY" # &"DELIVERY", &"SCAVENGE", &"RESONANCE_SCAN"
@export var act_required: int = 1
@export var target_position: Vector3 = Vector3.ZERO
@export var time_limit_sec: float = 0.0
@export var reward_credits: int = 250
@export var reward_reputation: int = 10
