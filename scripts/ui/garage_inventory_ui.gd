class_name GarageInventoryUi
extends Control

@export var credits_label: Label
@export var parts_list: VBoxContainer

var catalog: Array[PartResource] = []


func _ready() -> void:
	visible = false
	_load_catalog_from_disk()
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null and inv.has_signal(&"inventory_changed"):
		inv.connect(&"inventory_changed", refresh_ui)
	refresh_ui()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		if (event as InputEventKey).keycode == KEY_TAB:
			visible = not visible
			if visible:
				refresh_ui()


func _load_catalog_from_disk() -> void:
	if not catalog.is_empty():
		return
	for file_name: String in DirAccess.get_files_at("res://data/parts"):
		if file_name.ends_with(".tres"):
			var part: PartResource = load("res://data/parts/" + file_name) as PartResource
			if part != null:
				catalog.append(part)


func refresh_ui() -> void:
	var pt: Node = get_node_or_null("/root/ProgressTracker")
	if credits_label != null and pt != null:
		credits_label.text = "SOLIS GARAGE // %d CR" % int(pt.get("credits"))
	if parts_list == null:
		return
	for child: Node in parts_list.get_children():
		child.queue_free()
	var inv: Node = get_node_or_null("/root/InventoryManager")
	var owned: Dictionary = (inv.get("owned_parts") as Dictionary) if inv != null else {}
	for part: PartResource in catalog:
		if part == null:
			continue
		var btn: Button = Button.new()
		var suffix: String = " [EQUIPPED]" if owned.has(part.id) else " (%d CR)" % part.cost_credits
		btn.text = "%s%s — %s" % [part.display_name, suffix, part.description]
		btn.disabled = owned.has(part.id)
		btn.pressed.connect(_on_part_pressed.bind(part))
		parts_list.add_child(btn)


func _on_part_pressed(part: PartResource) -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		inv.call(&"purchase_part", part)
		refresh_ui()
