extends Node

const DEFAULT_SAVE_PATH: String = "user://save_slot_0.json"


func save_game(path: String = DEFAULT_SAVE_PATH) -> bool:
	var pt: Node = get_node_or_null("/root/ProgressTracker")
	var gm: Node = get_node_or_null("/root/GameManager")
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if pt == null or gm == null or inv == null:
		return false

	var payload: Dictionary = {
		"version": 1,
		"act_stage": int(gm.get("act_stage")),
		"credits": int(pt.get("credits")),
		"reputation": int(pt.get("reputation")),
		"discovered_zones": _keys_to_strings(pt.get("discovered_zones") as Dictionary),
		"collected_shards": _keys_to_strings(pt.get("collected_shards") as Dictionary),
		"completed_contracts": _keys_to_strings(pt.get("completed_contracts") as Dictionary),
		"race_best_times": _dict_keys_to_strings(pt.get("race_best_times") as Dictionary),
		"owned_parts": _keys_to_strings(inv.get("owned_parts") as Dictionary),
		"equipped_parts": _keys_to_strings(inv.get("equipped_parts") as Dictionary),
	}

	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	return true


func load_game(path: String = DEFAULT_SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed as Dictionary

	var pt: Node = get_node_or_null("/root/ProgressTracker")
	var gm: Node = get_node_or_null("/root/GameManager")
	if pt == null or gm == null:
		return false

	pt.set("credits", int(data.get("credits", 250)))
	pt.set("reputation", int(data.get("reputation", 0)))
	pt.set("discovered_zones", _strings_to_dict(data.get("discovered_zones", ["Solis Cay"])))
	pt.set("collected_shards", _strings_to_dict(data.get("collected_shards", [])))
	pt.set("completed_contracts", _strings_to_dict(data.get("completed_contracts", [])))

	var best_times: Dictionary = {}
	var raw_times: Dictionary = data.get("race_best_times", {}) as Dictionary
	for k: Variant in raw_times.keys():
		best_times[StringName(str(k))] = float(raw_times[k])
	pt.set("race_best_times", best_times)

	gm.call(&"set_act_stage", int(data.get("act_stage", 1)))
	return true


func _keys_to_strings(dict: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for k: Variant in dict.keys():
		out.append(str(k))
	return out


func _dict_keys_to_strings(dict: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in dict.keys():
		out[str(k)] = dict[k]
	return out


func _strings_to_dict(arr_var: Variant) -> Dictionary:
	var out: Dictionary = {}
	if arr_var is Array:
		for item: Variant in (arr_var as Array):
			out[StringName(str(item))] = true
	return out
