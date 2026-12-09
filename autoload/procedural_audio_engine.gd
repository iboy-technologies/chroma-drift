extends Node

@export var sample_rate: float = 22050.0

var _player: AudioStreamPlayer = null
var _playback: AudioStreamGeneratorPlayback = null
var _phase_a: float = 0.0
var _phase_b: float = 0.0
var _chime_env: float = 0.0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var gen: AudioStreamGenerator = AudioStreamGenerator.new()
	gen.mix_rate = sample_rate
	gen.buffer_length = 0.08

	_player = AudioStreamPlayer.new()
	_player.stream = gen
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func trigger_resonance_chime() -> void:
	_chime_env = 1.0


func _process(delta: float) -> void:
	if _playback == null:
		return

	var speed: float = 0.0
	var slip: float = 0.0
	if get_tree() != null:
		var car_node: Node = get_tree().get_first_node_in_group(&"player")
		if car_node is SolarCar:
			var car: SolarCar = car_node as SolarCar
			speed = car.linear_velocity.length()
			slip = car.lateral_slip_ratio

	_chime_env = maxf(0.0, _chime_env - delta * 1.4)
	var base_freq: float = 70.0 + speed * 3.2
	var frames_available: int = _playback.get_frames_available()

	for _i: int in range(frames_available):
		_phase_a = fmod(_phase_a + base_freq / sample_rate, 1.0)
		_phase_b = fmod(_phase_b + (base_freq * 1.498) / sample_rate, 1.0)
		var motor: float = (sin(_phase_a * TAU) * 0.14 + sin(_phase_b * TAU) * 0.08)
		var skid: float = (randf() * 2.0 - 1.0) * slip * 0.18
		var chime: float = sin(_phase_a * TAU * 4.0) * _chime_env * 0.22
		var sample: float = clampf(motor + skid + chime, -0.8, 0.8)
		_playback.push_frame(Vector2(sample, sample))
