extends RefCounted

enum Cue { FIRE, HIT, BREAK, PICKUP }

static var _sounds: Dictionary = {}


static func sound(parent: Node3D, position: Vector3, cue: Cue) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if not _sounds.has(cue):
		_sounds[cue] = _make_sound(cue)
	var player := AudioStreamPlayer3D.new()
	player.stream = _sounds[cue]
	player.volume_db = -13.0
	player.max_distance = 28.0
	player.max_polyphony = 1
	parent.add_child(player)
	player.global_position = position
	player.finished.connect(player.queue_free)
	player.play()


static func burst(parent: Node3D, position: Vector3, color: Color, count: int) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var fragment := BoxMesh.new()
	fragment.size = Vector3.ONE * 0.15
	fragment.material = material
	var burst_root := Node3D.new()
	parent.add_child(burst_root)
	burst_root.global_position = position + Vector3.UP * 0.46
	var tween := burst_root.create_tween().set_parallel()
	for i in range(count):
		var part := MeshInstance3D.new()
		part.mesh = fragment
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		burst_root.add_child(part)
		var angle := TAU * float(i) / float(count)
		var direction := Vector3(cos(angle), 0.22, sin(angle))
		tween.tween_property(part, "position", direction * (0.55 + 0.1 * (i % 3)), 0.24)
		tween.tween_property(part, "scale", Vector3.ZERO, 0.24)
	tween.chain().tween_callback(burst_root.queue_free)


static func _make_sound(cue: Cue) -> AudioStreamWAV:
	const SAMPLE_RATE := 22050
	var duration: float = [0.08, 0.065, 0.23, 0.18][cue]
	var start_hz: float = [180.0, 115.0, 95.0, 500.0][cue]
	var sweep_hz: float = [-125.0, -55.0, -70.0, 460.0][cue]
	var noise_mix: float = [0.32, 0.6, 0.55, 0.0][cue]
	var samples := PackedByteArray()
	var count := roundi(SAMPLE_RATE * duration)
	samples.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in range(count):
		var time := float(i) / SAMPLE_RATE
		var age := time / duration
		var wave := sin(TAU * time * (start_hz + 0.5 * sweep_hz * age))
		var sample := lerpf(wave, rng.randf_range(-1.0, 1.0), noise_mix)
		var envelope := minf(1.0, age * 25.0) * pow(1.0 - age, 2.0)
		samples.encode_s16(i * 2, roundi(20000.0 * sample * envelope))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = SAMPLE_RATE
	clip.data = samples
	return clip
