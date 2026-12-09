class_name SolarCar
extends RigidBody3D

signal resonance_pulsed(origin: Vector3, max_radius: float)

@export var max_engine_force: float = 2800.0
@export var max_steer_torque: float = 1600.0
@export var boost_charge: float = 100.0
@export var input_enabled: bool = true

@export_group("Suspension")
@export var rest_length: float = 0.65
@export var suspension_stiffness: float = 28000.0
@export var suspension_damping: float = 2600.0

@export_group("Resonance")
@export var max_pulse_radius: float = 35.0
@export var pulse_speed: float = 28.0

var current_stats: Dictionary = {
	"top_speed": 48.0,
	"drift_grip": 0.65,
	"regen_rate": 1.0,
}

var pulse_radius: float = 0.0
var is_pulsing: bool = false
var lateral_slip_ratio: float = 0.0

var _wheel_raycasts: Array[RayCast3D] = []
var _prev_compressions: Dictionary = {}


func _ready() -> void:
	add_to_group(&"player")
	_collect_wheel_raycasts()


func _collect_wheel_raycasts() -> void:
	_wheel_raycasts.clear()
	for child: Node in get_children():
		if child is RayCast3D:
			var ray: RayCast3D = child as RayCast3D
			ray.target_position = Vector3(0.0, -(rest_length + 0.1), 0.0)
			_wheel_raycasts.append(ray)
			_prev_compressions[ray.get_instance_id()] = 0.0


func get_wheel_count() -> int:
	if _wheel_raycasts.is_empty():
		_collect_wheel_raycasts()
	return _wheel_raycasts.size()


func get_surface_friction(collider: Object) -> float:
	if collider != null and collider.has_meta(&"surface_friction"):
		return float(collider.get_meta(&"surface_friction"))
	return 0.85


func _physics_process(delta: float) -> void:
	if not input_enabled:
		return

	var throttle: float = Input.get_axis(&"brake", &"accelerate")
	var steer: float = Input.get_axis(&"steer_right", &"steer_left")
	var drifting: bool = Input.is_action_pressed(&"handbrake")
	var boosting: bool = Input.is_action_pressed(&"boost")
	var horn_pressed: bool = Input.is_action_just_pressed(&"resonance_horn")

	step_drive(delta, throttle, steer, drifting, boosting, horn_pressed)


## Deterministic drive step usable both in live physics and headless unit tests.
func step_drive(
	delta: float,
	throttle: float,
	steer: float,
	drifting: bool,
	boosting: bool,
	horn_pressed: bool
) -> void:
	if _wheel_raycasts.is_empty():
		_collect_wheel_raycasts()

	var is_boosting: bool = boosting and boost_charge > 5.0
	var grounded: int = 0
	var total_slip: float = 0.0
	var xform: Transform3D = global_transform if is_inside_tree() else transform
	var right_axis: Vector3 = xform.basis.x.normalized()

	for ray: RayCast3D in _wheel_raycasts:
		if ray.is_colliding():
			grounded += 1
			var hit_point: Vector3 = ray.get_collision_point()
			var hit_distance: float = ray.global_position.distance_to(hit_point)
			var comp: float = clampf(1.0 - (hit_distance / rest_length), 0.0, 1.0)
			var ray_id: int = ray.get_instance_id()
			var prev_comp: float = float(_prev_compressions.get(ray_id, 0.0))
			var rel_vel: float = (comp - prev_comp) / maxf(delta, 0.0001)
			_prev_compressions[ray_id] = comp

			var spring_f: float = (comp * suspension_stiffness) + (rel_vel * suspension_damping)
			var offset: Vector3 = ray.global_position - global_position
			apply_force(ray.get_collision_normal() * spring_f, offset)

			var mu: float = get_surface_friction(ray.get_collider())
			var grip: float = float(current_stats["drift_grip"]) * (0.45 if drifting else 1.0) * mu
			var lat_vel: float = linear_velocity.dot(right_axis)
			total_slip += absf(lat_vel)
			apply_force(-right_axis * lat_vel * grip * mass, offset)
		else:
			_prev_compressions[ray.get_instance_id()] = 0.0

	lateral_slip_ratio = clampf(total_slip / 40.0, 0.0, 1.0)

	if grounded > 0:
		var force: float = throttle * max_engine_force * (1.45 if is_boosting else 1.0)
		var top_speed: float = float(current_stats["top_speed"]) * (1.3 if is_boosting else 1.0)
		if linear_velocity.length() < top_speed:
			apply_central_force(-global_transform.basis.z * force)
		if absf(steer) > 0.01:
			apply_torque(Vector3.UP * steer * max_steer_torque)

	_update_boost_charge(delta, is_boosting, drifting)
	_update_resonance_pulse(delta, horn_pressed)


func _update_boost_charge(delta: float, is_boosting: bool, drifting: bool) -> void:
	if is_boosting:
		boost_charge = maxf(0.0, boost_charge - 28.0 * delta)
	else:
		var drift_bonus: float = 12.0 if (drifting and linear_velocity.length() > 15.0) else 0.0
		var regen_rate: float = float(current_stats["regen_rate"])
		boost_charge = minf(100.0, boost_charge + (3.5 + drift_bonus) * regen_rate * delta)


func _update_resonance_pulse(delta: float, horn_pressed: bool) -> void:
	var pos: Vector3 = global_position if is_inside_tree() else position
	if horn_pressed and not is_pulsing:
		is_pulsing = true
		pulse_radius = 0.1
		resonance_pulsed.emit(pos, max_pulse_radius)

	if is_pulsing:
		pulse_radius += pulse_speed * delta
		RenderingServer.global_shader_parameter_set(&"player_pos", pos)
		RenderingServer.global_shader_parameter_set(&"pulse_radius", pulse_radius)
		if pulse_radius >= max_pulse_radius:
			is_pulsing = false
			pulse_radius = 0.0
			RenderingServer.global_shader_parameter_set(&"pulse_radius", 0.0)
