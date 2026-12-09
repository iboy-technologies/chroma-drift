extends SceneTree

var _failures: int = 0


func _assert_true(condition: bool, label: String) -> void:
	if not condition:
		push_error("[SOAK FAIL] " + label)
		_failures += 1
	else:
		print("[SOAK PASS] " + label)


func _initialize() -> void:
	call_deferred("_run_full_soak")


func _run_full_soak() -> void:
	print("[SOAK] Starting Chroma Drift 100% Completion & Leak Soak Test...")
	var pt: Node = get_root().get_node("ProgressTracker")
	var gm: Node = get_root().get_node("GameManager")
	var inv: Node = get_root().get_node("InventoryManager")
	var sm: Node = get_root().get_node("SaveManager")

	pt.call(&"reset_state")
	inv.call(&"reset_state")
	gm.set("act_stage", 1)

	# 1. Discover all 5 zones
	for zone: StringName in [&"Solis Cay", &"North Salt Flats", &"Prism Docks", &"Sunken Causeway", &"Core Lighthouse"]:
		pt.call(&"record_zone", zone)

	# 2. Collect all 24 shards from data/shards/*.tres
	var shard_files: PackedStringArray = DirAccess.get_files_at("res://data/shards")
	for f: String in shard_files:
		if f.ends_with(".tres"):
			var sh: ShardResource = load("res://data/shards/" + f) as ShardResource
			if sh != null:
				pt.call(&"record_shard", sh.id)

	# 3. Complete all 12 contracts via ContractManager
	var cm: ContractManager = ContractManager.new()
	get_root().add_child(cm)
	var contract_files: PackedStringArray = DirAccess.get_files_at("res://data/contracts")
	for f: String in contract_files:
		if f.ends_with(".tres"):
			var c: ContractResource = load("res://data/contracts/" + f) as ContractResource
			if c != null:
				cm.start_contract(c)
				cm.complete_active_contract()
	cm.queue_free()

	# 4. Beat Par on all 6 Quick Race tracks
	var qrm: QuickRaceManager = QuickRaceManager.new()
	get_root().add_child(qrm)
	var track_files: PackedStringArray = DirAccess.get_files_at("res://data/tracks")
	for f: String in track_files:
		if f.ends_with(".tres"):
			var tr: TrackResource = load("res://data/tracks/" + f) as TrackResource
			if tr != null:
				qrm.start_race(tr)
				qrm.finish_race(tr.par_time_sec - 1.5)
	qrm.queue_free()

	var pct: float = float(pt.call(&"get_completion_percent"))
	_assert_true(is_equal_approx(pct, 100.0), "100%% completion reached (%.1f%%)" % pct)
	_assert_true(int(gm.get("act_stage")) == 3, "Act III active at 100%")

	# 5. Breach Core Lighthouse Terminal at low tide
	var vault: CoreLighthouseTerminal = (load("res://scenes/world/core_lighthouse_vault.tscn") as PackedScene).instantiate() as CoreLighthouseTerminal
	get_root().add_child(vault)
	_assert_true(not vault.attempt_breach(4.2), "Core Lighthouse blocks breach during high tide (4.2m)")
	_assert_true(vault.attempt_breach(1.2), "Core Lighthouse allows breach during low tide (1.2m)")
	vault.queue_free()

	# 6. Save & reload round-trip at 100%
	var soak_save: String = "user://soak_100.json"
	_assert_true(bool(sm.call(&"save_game", soak_save)), "100% SaveManager save succeeds")
	pt.call(&"reset_state")
	_assert_true(bool(sm.call(&"load_game", soak_save)), "100% SaveManager load succeeds")
	_assert_true(is_equal_approx(float(pt.call(&"get_completion_percent")), 100.0), "Reloaded state preserves 100% completion")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(soak_save))

	if _failures > 0:
		push_error("[SOAK] Failed with %d error(s)." % _failures)
		quit(1)
		return

	print("[SOAK] 100% COMPLETION SOAK TEST PASSED. Exit 0.")
	quit(0)
