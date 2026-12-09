class_name DriftParticlesPoolItem
extends GPUParticles3D


func _ready() -> void:
	one_shot = true
	emitting = false


func reset_item() -> void:
	emitting = false
	restart()
	emitting = false


func trigger_burst() -> void:
	emitting = true
	restart()
