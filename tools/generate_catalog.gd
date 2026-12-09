extends SceneTree


func _initialize() -> void:
	call_deferred("_generate_all")


func _generate_all() -> void:
	for dir_path: String in [
		"res://data/parts",
		"res://data/tracks",
		"res://data/contracts",
		"res://data/shards",
		"res://data/lore",
	]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))

	_gen_parts()
	_gen_tracks()
	_gen_contracts()
	_gen_shards()
	_gen_lore()

	print("[CATALOG] Generated all Phase 3 .tres resources successfully.")
	quit(0)


func _gen_parts() -> void:
	var p1: PartResource = PartResource.new()
	p1.id = &"salt_bite_cryo_tires"
	p1.display_name = "Salt-Bite Cryo Tires"
	p1.description = "Increases drift_grip by +0.18 on low-friction salt and wet causeways."
	p1.cost_credits = 400
	p1.act_required = 1
	p1.stat_modifiers = {"drift_grip": 0.18}
	ResourceSaver.save(p1, "res://data/parts/salt_bite_cryo_tires.tres")

	var p2: PartResource = PartResource.new()
	p2.id = &"dual_junction_solar_array"
	p2.display_name = "Dual-Junction Solar Array"
	p2.description = "Increases regen_rate by +0.45 and boosts top_speed by +6.0 m/s."
	p2.cost_credits = 750
	p2.act_required = 2
	p2.stat_modifiers = {"regen_rate": 0.45, "top_speed": 6.0}
	ResourceSaver.save(p2, "res://data/parts/dual_junction_solar_array.tres")

	var p3: PartResource = PartResource.new()
	p3.id = &"harmonic_sub_woofer"
	p3.display_name = "Harmonic Sub-Woofer"
	p3.description = "Expands Resonance Horn radius from 35m to 55m and doubles scan speed."
	p3.cost_credits = 900
	p3.act_required = 1
	p3.shards_required = 3
	p3.pulse_radius_override = 55.0
	p3.scan_speed_multiplier = 2.0
	ResourceSaver.save(p3, "res://data/parts/harmonic_sub_woofer.tres")


func _gen_tracks() -> void:
	var specs: Array[Dictionary] = [
		{"id": "solis_salt_sprint", "name": "Solis Salt Sprint", "count": 8, "par": 52.0, "cr": 350, "act": 1, "low": false},
		{"id": "prism_viaduct_loop", "name": "Prism Viaduct Loop", "count": 12, "par": 78.5, "cr": 550, "act": 1, "low": false},
		{"id": "tide_run_gauntlet", "name": "Tide-Run Gauntlet", "count": 15, "par": 95.0, "cr": 950, "act": 2, "low": true},
		{"id": "atoll_ridge_run", "name": "Atoll Ridge Run", "count": 10, "par": 64.0, "cr": 450, "act": 1, "low": false},
		{"id": "lumenite_causeway_dash", "name": "Lumenite Causeway Dash", "count": 10, "par": 68.0, "cr": 600, "act": 2, "low": true},
		{"id": "lighthouse_apex_circuit", "name": "Lighthouse Apex Circuit", "count": 14, "par": 88.0, "cr": 1100, "act": 3, "low": false},
	]
	for idx: int in range(specs.size()):
		var s: Dictionary = specs[idx]
		var tr: TrackResource = TrackResource.new()
		tr.id = StringName(str(s["id"]))
		tr.display_name = str(s["name"])
		tr.par_time_sec = float(s["par"])
		tr.reward_credits = int(s["cr"])
		tr.par_bonus_credits = 200
		tr.act_required = int(s["act"])
		tr.requires_low_tide = bool(s["low"])
		var cps: Array[Vector3] = []
		for c: int in range(int(s["count"])):
			var angle: float = float(c) * 0.45
			cps.append(Vector3(250.0 + cos(angle) * (180.0 + idx * 40.0), 2.0, 250.0 + sin(angle) * (180.0 + idx * 40.0)))
		tr.checkpoints = cps
		ResourceSaver.save(tr, "res://data/tracks/%s.tres" % str(s["id"]))


func _gen_contracts() -> void:
	var types: Array[StringName] = [&"DELIVERY", &"SCAVENGE", &"RESONANCE_SCAN"]
	for i: int in range(12):
		var c: ContractResource = ContractResource.new()
		c.id = StringName("contract_%02d" % (i + 1))
		c.contract_type = types[i % types.size()]
		c.act_required = 1 if i < 4 else (2 if i < 8 else 3)
		c.title = "Aethelgard Run #%02d (%s)" % [i + 1, String(c.contract_type)]
		c.target_position = Vector3(150.0 + float(i) * 85.0, 2.0, -300.0 + float(i) * 140.0)
		c.time_limit_sec = 75.0 + float(i) * 8.0
		c.reward_credits = 250 + i * 50
		c.reward_reputation = 10 + i * 2
		ResourceSaver.save(c, "res://data/contracts/contract_%02d.tres" % (i + 1))


func _gen_shards() -> void:
	var zones: Array[StringName] = [&"Solis Cay", &"North Salt Flats", &"Prism Docks", &"Sunken Causeway", &"Core Lighthouse"]
	for i: int in range(24):
		var sh: ShardResource = ShardResource.new()
		sh.id = StringName("shard_%02d" % (i + 1))
		sh.zone_id = zones[i % zones.size()]
		sh.world_position = Vector3(-400.0 + float(i % 6) * 260.0, 2.5, -600.0 + float(i / 6) * 450.0)
		sh.requires_resonance = (i >= 8)
		ResourceSaver.save(sh, "res://data/shards/shard_%02d.tres" % (i + 1))


func _gen_lore() -> void:
	var l9: LoreLogResource = LoreLogResource.new()
	l9.id = &"log_09"
	l9.title = "Log #09: Observer Culling"
	l9.vault_id = &"prism_vault_b"
	l9.act_required = 2
	l9.transcript_text = "DIAGNOSTIC_LOG_09 // Lumenite structures fail to materialize outside KAELEN_09 sensor frustum. Acoustic ping forces local geometry allocation."
	ResourceSaver.save(l9, "res://data/lore/log_09_observer_culling.tres")
