class_name TrackResource
extends Resource

@export var id: StringName = &""
@export var display_name: String = ""
@export var checkpoints: Array[Vector3] = []
@export var par_time_sec: float = 60.0
@export var reward_credits: int = 350
@export var par_bonus_credits: int = 150
@export var act_required: int = 1
@export var requires_low_tide: bool = false
