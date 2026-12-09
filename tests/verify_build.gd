extends SceneTree

var _failures: int = 0


func _assert_true(condition: bool, label: String) -> void:
	if not condition:
		push_error("[CI FAIL] " + label)
		_failures += 1
	else:
		print("[CI PASS] " + label)


func _init() -> void:
	print("[CI] Starting Chroma Drift Autonomous Verification (Phase 0 + Phase 1)...")

	_verify_phase_0()
	_verify_phase_1_solar_car()
	_verify_phase_1_chunk_streamer()
	_verify_phase_1_object_pool()
	_verify_phase_1_tidal_manager()
	_verify_phase_1_world_root()

	if _failures > 0:
		push_error("[CI] Verification failed with %d error(s). Exit 1." % _failures)
		quit(1)
		return

	print("[CI] ALL ASSERTIONS PASSED. Exit 0.")
	quit(0)


func _verify_phase_0() -> void:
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

	var shader_globals: PackedStringArray = RenderingServer.global_shader_parameter_get_list()
	_assert_true(shader_globals.has(&"player_pos"), "Global shader uniform registered: player_pos")
	_assert_true(shader_globals.has(&"pulse_radius"), "Global shader uniform registered: pulse_radius")
	_assert_true(shader_globals.has(&"sim_wireframe_mix"), "Global shader uniform registered: sim_wireframe_mix")


func _verify_phase_1_solar_car() -> void:
	var car_scene: PackedScene = load("res://scenes/solar_car.tscn") as PackedScene
	_assert_true(car_scene != null, "SolarCar scene loads")
	if car_scene == null:
		return

	var car: SolarCar = car_scene.instantiate() as SolarCar
	_assert_true(car != null, "SolarCar instantiates with SolarCar script")
	_assert_true(is_equal_approx(car.max_engine_force, 2800.0), "SolarCar max_engine_force == 2800.0")
	_assert_true(is_equal_approx(car.boost_charge, 100.0), "SolarCar boost_charge == 100.0")
	_assert_true(car.get_wheel_count() == 4, "SolarCar has 4 RayCast3D wheels")

	# Verify boost drain and drift regen math
	car.step_drive(0.5, 1.0, 0.0, false, true, false)
	_assert_true(car.boost_charge < 100.0, "SolarCar boost drains boost_charge")

	var post_boost_charge: float = car.boost_charge
	car.linear_velocity = Vector3(0.0, 0.0, -25.0)
	car.step_drive(0.5, 1.0, 0.0, true, false, false)
	_assert_true(car.boost_charge > post_boost_charge, "SolarCar drift regenerates boost_charge")

	# Verify resonance horn pulse
	car.step_drive(0.1, 0.0, 0.0, false, false, true)
	_assert_true(car.is_pulsing and car.pulse_radius > 0.1, "SolarCar resonance horn triggers pulse")
	car.free()


func _verify_phase_1_chunk_streamer() -> void:
	var streamer: ChunkStreamer = ChunkStreamer.new()
	streamer.update_streaming(Vector3(10.0, 0.0, 10.0))
	_assert_true(streamer.loaded_chunks.size() == 9, "ChunkStreamer loads 3x3 (9) chunks around origin")

	streamer.update_streaming(Vector3(600.0, 0.0, 10.0))
	_assert_true(streamer.loaded_chunks.size() == 9, "ChunkStreamer maintains 9 active chunks after cell transition")
	_assert_true(streamer.current_cell == Vector2i(1, 0), "ChunkStreamer updates current_cell to (1, 0)")

	for child: Node in streamer.get_children():
		child.free()
	streamer.free()


func _verify_phase_1_object_pool() -> void:
	var pool: ObjectPool = ObjectPool.new()
	var packed: PackedScene = PackedScene.new()
	var proto: Node3D = Node3D.new()
	packed.pack(proto)
	proto.free()

	pool.register_pool(&"test_fx", packed, 4)
	_assert_true(pool.get_available_count(&"test_fx") == 4, "ObjectPool pre-allocates 4 instances")

	var first: Node = pool.acquire(&"test_fx")
	_assert_true(first != null and pool.get_available_count(&"test_fx") == 3, "ObjectPool acquire pops 1 instance")

	pool.release(&"test_fx", first)
	_assert_true(pool.get_available_count(&"test_fx") == 4, "ObjectPool release restores pool count")

	var reused: Node = pool.acquire(&"test_fx")
	_assert_true(reused == first, "ObjectPool reuses released instance")

	for child: Node in pool.get_children():
		child.free()
	pool.free()


func _verify_phase_1_tidal_manager() -> void:
	var tide: TidalManager = TidalManager.new()
	var low_h: float = tide.evaluate_tide_height(0.0)
	var peak_h: float = tide.evaluate_tide_height(300.0)
	_assert_true(low_h < tide.flood_threshold_m, "TidalManager low tide is below flood threshold")
	_assert_true(peak_h >= tide.flood_threshold_m, "TidalManager peak tide (5m) exceeds flood threshold (3.8m)")
	tide.free()


func _verify_phase_1_world_root() -> void:
	var world_scene: PackedScene = load("res://scenes/world/world_root.tscn") as PackedScene
	_assert_true(world_scene != null, "WorldRoot scene loads")
	if world_scene == null:
		return
	var world: Node3D = world_scene.instantiate() as Node3D
	_assert_true(world != null, "WorldRoot instantiates")
	_assert_true(world.get_node_or_null("ChunkStreamer") is ChunkStreamer, "WorldRoot has ChunkStreamer")
	_assert_true(world.get_node_or_null("ObjectPool") is ObjectPool, "WorldRoot has ObjectPool")
	_assert_true(world.get_node_or_null("TidalManager") is TidalManager, "WorldRoot has TidalManager")
	_assert_true(world.get_node_or_null("SolarCar") is SolarCar, "WorldRoot has SolarCar")
	world.free()
