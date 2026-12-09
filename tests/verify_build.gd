extends SceneTree

var _failures: int = 0


func _assert_true(condition: bool, label: String) -> void:
	if not condition:
		push_error("[CI FAIL] " + label)
		_failures += 1
	else:
		print("[CI PASS] " + label)


func _init() -> void:
	print("[CI] Starting Chroma Drift Autonomous Verification (Phase 0+)...")

	# 1. Verify InputMap actions
	var required_actions: Array[StringName] = [
		&"accelerate",
		&"brake",
		&"steer_left",
		&"steer_right",
		&"handbrake",
		&"boost",
		&"resonance_horn",
	]
	for action: StringName in required_actions:
		_assert_true(InputMap.has_action(action), "InputMap has action: " + String(action))

	# 2. Verify Global Shader Uniforms
	var shader_globals: PackedStringArray = RenderingServer.global_shader_parameter_get_list()
	_assert_true(shader_globals.has(&"player_pos"), "Global shader uniform registered: player_pos")
	_assert_true(shader_globals.has(&"pulse_radius"), "Global shader uniform registered: pulse_radius")
	_assert_true(shader_globals.has(&"sim_wireframe_mix"), "Global shader uniform registered: sim_wireframe_mix")

	if _failures > 0:
		push_error("[CI] Verification failed with %d error(s). Exit 1." % _failures)
		quit(1)
		return

	print("[CI] ALL ASSERTIONS PASSED. Exit 0.")
	quit(0)
