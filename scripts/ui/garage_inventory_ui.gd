class_name GarageInventoryUi
extends Control

@export var credits_label: Label
@export var parts_list: VBoxContainer

var catalog: Array[PartResource] = []


func _ready() -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null and inv.has_signal(&"inventory_changed"):
		inv.connect(&"inventory_changed", refresh_ui)
	refresh_ui()


func refresh_ui() -> void:
	var pt: Node = get_node_or_null("/root/ProgressTracker")
	if credits_label != null and pt != null:
		credits_label.text = "%d CR" % int(pt.get("credits"))
	if parts_list == null:
		return
	for child: Node in parts_list.get_children():
		child.queue_free()
	for part: PartResource in catalog:
		if part == null:
			continue
		var btn: Button = Button.new()
		btn.text = "%s (%d CR)" % [part.display_name, part.cost_credits]
		btn.pressed.connect(_on_part_pressed.bind(part))
		parts_list.add_child(btn)


func _on_part_pressed(part: PartResource) -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		inv.call(&"purchase_part", part)
		refresh_ui()
