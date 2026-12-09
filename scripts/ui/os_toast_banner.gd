class_name OsToastBanner
extends Control

@export var panel: PanelContainer
@export var title_label: Label
@export var body_label: Label
@export var clock_label: Label

var _active_tween: Tween = null


func _ready() -> void:
	visible = false
	var nb: Node = get_node_or_null("/root/NotificationBus")
	if nb != null and nb.has_signal(&"os_toast_enqueued"):
		nb.connect(&"os_toast_enqueued", _on_toast_enqueued)


func _on_toast_enqueued(payload: Dictionary) -> void:
	display_toast(payload)


func display_toast(payload: Dictionary) -> void:
	if title_label != null:
		title_label.text = str(payload.get("title", "OS NOTICE"))
	if body_label != null:
		body_label.text = str(payload.get("body", ""))
	if clock_label != null:
		clock_label.text = str(payload.get("time", "00:00:00"))

	var severity: StringName = StringName(str(payload.get("severity", "info")))
	if panel != null:
		match severity:
			&"system_glitch":
				panel.modulate = Color(1.0, 0.32, 0.45, 1.0)
			&"warn":
				panel.modulate = Color(1.0, 0.78, 0.25, 1.0)
			_:
				panel.modulate = Color(0.31, 0.95, 0.90, 1.0)

	visible = true
	if DisplayServer.get_name() == "headless":
		return

	if _active_tween != null:
		_active_tween.kill()
	modulate.a = 0.0
	_active_tween = create_tween()
	_active_tween.tween_property(self, "modulate:a", 1.0, 0.22)
	_active_tween.tween_interval(float(payload.get("duration", 4.0)))
	_active_tween.tween_property(self, "modulate:a", 0.0, 0.3)
	_active_tween.tween_callback(func() -> void: visible = false)
