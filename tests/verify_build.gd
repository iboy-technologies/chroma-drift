extends SceneTree

var _failures: int = 0


func _assert_true(condition: bool, label: String) -> void:
	if not condition:
		push_error("[CI FAIL] " + label)
		_failures += 1
	else:
		print("[CI PASS] " + label)


func _initialize() -> void:
	call_deferred("_run_all_tests")


func _run_all_tests() -> void:
	print("[CI] Starting Chroma Drift Autonomous Verification (Phase 0 - Phase 2)...")

	_verify_phase_0()
	_verify_phase_1_solar_car()
	_verify_phase_1_chunk_streamer()
	_verify_phase_1_object_pool()
	_verify_phase_1_tidal_manager()
	_verify_phase_1_world_root()
	_verify_phase_2_progression_and_save()
	_verify_phase_2_ui_scenes()
	_verify_phase_3_shaders_and_catalog()
	_verify_phase_4_core_lighthouse()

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


func _verify_phase_2_progression_and_save() -> void:
	var pt: Node = get_root().get_node_or_null("ProgressTracker")
	var gm: Node = get_root().get_node_or_null("GameManager")
	var nb: Node = get_root().get_node_or_null("NotificationBus")
	var inv: Node = get_root().get_node_or_null("InventoryManager")
	var sm: Node = get_root().get_node_or_null("SaveManager")

	_assert_true(pt != null, "Autoload ProgressTracker registered")
	_assert_true(gm != null, "Autoload GameManager registered")
	_assert_true(nb != null, "Autoload NotificationBus registered")
	_assert_true(inv != null, "Autoload InventoryManager registered")
	_assert_true(sm != null, "Autoload SaveManager registered")
	if pt == null or gm == null or nb == null or inv == null or sm == null:
		return

	pt.call(&"reset_state")
	inv.call(&"reset_state")
	gm.set("act_stage", 1)
	_assert_true(is_equal_approx(float(pt.call(&"get_completion_percent")), 3.0), "Fresh ProgressTracker equals 3.0% (1/5 zones)")

	# Test InventoryManager upgrade math
	var cryo_tires: PartResource = PartResource.new()
	cryo_tires.id = &"salt_bite_cryo_tires"
	cryo_tires.display_name = "Salt-Bite Cryo Tires"
	cryo_tires.cost_credits = 400
	cryo_tires.stat_modifiers = {"drift_grip": 0.18}
	pt.set("credits", 500)
	_assert_true(bool(inv.call(&"purchase_part", cryo_tires)), "InventoryManager purchases Salt-Bite Cryo Tires")
	var car: SolarCar = (load("res://scenes/solar_car.tscn") as PackedScene).instantiate() as SolarCar
	inv.call(&"apply_to_car", car)
	_assert_true(is_equal_approx(float(car.current_stats["drift_grip"]), 0.83), "Equipped Cryo Tires boost drift_grip to 0.83")
	car.free()

	# Test Act III trigger at >= 70%
	var shards: Dictionary = pt.get("collected_shards") as Dictionary
	var contracts: Dictionary = pt.get("completed_contracts") as Dictionary
	for i: int in range(24):
		shards["shard_" + str(i)] = true
	for i: int in range(12):
		contracts["c_" + str(i)] = true
	pt.call(&"evaluate_act_progression")
	_assert_true(float(pt.call(&"get_completion_percent")) >= 75.0, "24 shards + 12 contracts >= 75.0%")
	_assert_true(int(gm.get("act_stage")) == 3, "Act III unlocks at >= 70% completion")

	# Test SaveManager round-trip
	var test_save_path: String = "user://test_ci_save.json"
	pt.set("credits", 1337)
	_assert_true(bool(sm.call(&"save_game", test_save_path)), "SaveManager saves JSON")
	pt.set("credits", 0)
	_assert_true(bool(sm.call(&"load_game", test_save_path)), "SaveManager loads JSON")
	_assert_true(int(pt.get("credits")) == 1337, "SaveManager round-trips credits == 1337")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path))


func _verify_phase_2_ui_scenes() -> void:
	for path: String in [
		"res://scenes/ui/hud_overlay.tscn",
		"res://scenes/ui/os_toast_banner.tscn",
		"res://scenes/ui/garage_inventory_ui.tscn",
	]:
		var packed: PackedScene = load(path) as PackedScene
		_assert_true(packed != null, "UI scene loads: " + path)
		if packed != null:
			var inst: Node = packed.instantiate()
			_assert_true(inst != null, "UI scene instantiates: " + path)
			inst.free()


func _verify_phase_3_shaders_and_catalog() -> void:
	for shader_path: String in [
		"res://shaders/lumenite_glass.gdshader",
		"res://shaders/memory_tide.gdshader",
		"res://shaders/salt_flat_crust.gdshader",
		"res://shaders/solar_ion_chassis.gdshader",
		"res://shaders/act3_glitch_post.gdshader",
	]:
		var sh: Shader = load(shader_path) as Shader
		_assert_true(sh != null and not sh.code.is_empty(), "Shader loads: " + shader_path)

	var pae: Node = get_root().get_node_or_null("ProceduralAudioEngine")
	_assert_true(pae != null, "Autoload ProceduralAudioEngine registered")

	_assert_true(_count_tres("res://data/parts") == 3, "Catalog has 3 PartResource files")
	_assert_true(_count_tres("res://data/tracks") == 6, "Catalog has 6 TrackResource files")
	_assert_true(_count_tres("res://data/contracts") == 12, "Catalog has 12 ContractResource files")
	_assert_true(_count_tres("res://data/shards") == 24, "Catalog has 24 ShardResource files")
	_assert_true(_count_tres("res://data/lore") >= 1, "Catalog has LoreLogResource files")


func _count_tres(dir_path: String) -> int:
	var count: int = 0
	for f: String in DirAccess.get_files_at(dir_path):
		if f.ends_with(".tres"):
			count += 1
	return count


func _verify_phase_4_core_lighthouse() -> void:
	var gm: Node = get_root().get_node_or_null("GameManager")
	if gm != null:
		gm.set("act_stage", 3)
	var packed: PackedScene = load("res://scenes/world/core_lighthouse_vault.tscn") as PackedScene
	_assert_true(packed != null, "CoreLighthouseVault scene loads")
	if packed != null:
		var vault: CoreLighthouseTerminal = packed.instantiate() as CoreLighthouseTerminal
		get_root().add_child(vault)
		_assert_true(vault.attempt_breach(1.0), "CoreLighthouseTerminal breaches at low tide in Act III")
		vault.queue_free()
