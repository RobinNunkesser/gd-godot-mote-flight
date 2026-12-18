extends Node3D
## MOTE FLIGHT -- meditative flight prototype using the parametric particle bird
## from Claude Fable 5.2's MOTE + audio/AV score from pypi-agentic-asset-pipeline.

const BirdScript := preload("res://scripts/bird.gd")
const ScoreScript := preload("res://scripts/score.gd")

const CHIME_FREQS: Array[float] = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5] # C5 pentatonic

var bird: Node3D
var camera: Camera3D
var ocean: MeshInstance3D
var ocean_mat: ShaderMaterial
var sky_mat: ShaderMaterial
var music: AudioStreamPlayer
var chime_player: AudioStreamPlayer
var score: RefCounted

var rings: Array[Dictionary] = []
var ring_mat_active: ShaderMaterial
var ring_mat_passed: ShaderMaterial
var next_ring_idx := 0
var rings_passed := 0

var vel := Vector3(0.0, 0.0, -18.0)
var yaw := 0.0
var pitch := 0.0
var bank := 0.0
var speed := 18.0
var boost := 0.0
var sim_time := 0.0

var hud_layer: CanvasLayer
var hud_label: Label
var hud_visible := true

var _shot_mode := false
var _shot_dir := ""
var _shot_times := PackedFloat32Array()


func _ready() -> void:
	_build_environment()
	_build_ocean()
	_build_bird()
	_build_rings()
	_build_audio()
	_build_hud()
	_parse_args()
	if _shot_mode:
		_run_shots.call_deferred()


func _build_environment() -> void:
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/sky.gdshader")
	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 4.0
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_hdr_threshold = 0.9
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	camera = Camera3D.new()
	camera.near = 0.1
	camera.far = 600.0
	camera.fov = 62.0
	camera.current = true
	add_child(camera)


func _build_ocean() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(900.0, 900.0)
	plane.subdivide_width = 160
	plane.subdivide_depth = 160

	ocean_mat = ShaderMaterial.new()
	ocean_mat.shader = load("res://shaders/ocean.gdshader")
	ocean = MeshInstance3D.new()
	ocean.mesh = plane
	ocean.material_override = ocean_mat
	ocean.position = Vector3(0.0, -6.0, 0.0)
	add_child(ocean)


func _build_bird() -> void:
	bird = BirdScript.new()
	bird.shader_path = "res://shaders/bird.gdshader"
	bird.particle_count = 32768
	bird.exposure = 1.6
	bird.point_px = 2.2
	bird.aperture = 6.0
	bird.position = Vector3(0.0, 10.0, 0.0)
	bird.scale = Vector3.ONE * 0.75
	add_child(bird)


func _build_rings() -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 4.4
	torus.outer_radius = 4.85
	torus.rings = 32
	torus.ring_segments = 16

	ring_mat_active = ShaderMaterial.new()
	ring_mat_active.shader = load("res://shaders/ring.gdshader")
	ring_mat_active.set_shader_parameter("ring_color", Vector3(0.45, 0.88, 1.0))
	ring_mat_active.set_shader_parameter("u_glow", 1.25)

	ring_mat_passed = ShaderMaterial.new()
	ring_mat_passed.shader = load("res://shaders/ring.gdshader")
	ring_mat_passed.set_shader_parameter("ring_color", Vector3(1.0, 0.78, 0.42))
	ring_mat_passed.set_shader_parameter("u_glow", 0.35)

	for i in 12:
		var inst := MeshInstance3D.new()
		inst.mesh = torus
		inst.material_override = ring_mat_active
		var pos := _ring_pos(i)
		inst.position = pos
		inst.rotation = Vector3(PI * 0.5, _ring_yaw(i), 0.0)
		add_child(inst)
		rings.append({"node": inst, "index": i, "passed": false})


func _ring_pos(idx: int) -> Vector3:
	var f := float(idx + 1)
	var z := -42.0 * f
	var x := sin(f * 0.65) * 34.0
	var y := 10.0 + sin(f * 0.9) * 6.5
	return Vector3(x, y, z)


func _ring_yaw(idx: int) -> float:
	var p0 := _ring_pos(idx - 1) if idx > 0 else Vector3(0.0, 10.0, 0.0)
	var p1 := _ring_pos(idx)
	var d := (p1 - p0)
	return atan2(-d.x, -d.z)


func _build_audio() -> void:
	score = ScoreScript.new()
	score.load_file("res://assets/mote_score.json")

	music = AudioStreamPlayer.new()
	var stream := load("res://assets/mote.ogg")
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	music.stream = stream
	music.volume_db = -4.0
	add_child(music)
	if DisplayServer.get_name() != "headless":
		music.play()

	chime_player = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 44100.0
	gen.buffer_length = 0.25
	chime_player.stream = gen
	chime_player.volume_db = -8.0
	add_child(chime_player)


func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	hud_label = Label.new()
	hud_label.position = Vector2(20, 18)
	hud_label.add_theme_font_size_override("font_size", 15)
	hud_label.add_theme_color_override("font_color", Color(0.88, 0.93, 1.0, 0.85))
	hud_layer.add_child(hud_label)


func _process(delta: float) -> void:
	if _shot_mode:
		return
	var dt := minf(delta, 0.05)
	sim_time += dt
	_step_flight(dt)
	_step_rings()
	_step_audio_visuals(dt)
	_update_hud()


func _step_flight(dt: float) -> void:
	var turn_in := Input.get_axis("ui_right", "ui_left")
	if Input.is_key_pressed(KEY_A):
		turn_in += 1.0
	if Input.is_key_pressed(KEY_D):
		turn_in -= 1.0

	var pitch_in := Input.get_axis("ui_down", "ui_up")
	if Input.is_key_pressed(KEY_W):
		pitch_in += 1.0
	if Input.is_key_pressed(KEY_S):
		pitch_in -= 1.0

	var flapping := Input.is_key_pressed(KEY_SPACE)
	bird.set_gliding(not flapping)

	yaw += turn_in * 1.35 * dt
	pitch = clampf(lerpf(pitch, pitch_in * 0.55, dt * 3.0), -0.65, 0.65)
	bank = lerpf(bank, turn_in * 0.62, dt * 4.5)

	var target_speed := 24.0 if flapping else 17.5
	target_speed -= pitch * 6.0  # diving accelerates, climbing slows gently
	boost = maxf(0.0, boost - dt * 12.0)
	speed = lerpf(speed, target_speed + boost, dt * 2.5)

	var forward := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)).normalized()
	var lift := 3.2 * dt if flapping else -0.6 * dt
	bird.position += forward * speed * dt + Vector3(0.0, lift, 0.0)
	bird.position.y = maxf(bird.position.y, -2.5)

	bird.rotation = Vector3(pitch, yaw, bank)
	bird.wake_intensity = clampf(speed / 20.0, 0.6, 1.5)

	# Keep ocean centered beneath the bird for endless flight
	ocean.position.x = bird.position.x
	ocean.position.z = bird.position.z

	# Smooth spring camera behind the bird
	var cam_offset := Vector3(sin(yaw) * 11.5, 3.2 - pitch * 2.5, cos(yaw) * 11.5)
	var target_cam := bird.position + cam_offset
	camera.position = camera.position.lerp(target_cam, clampf(dt * 5.0, 0.0, 1.0)) if sim_time > 0.05 else target_cam
	camera.look_at(bird.position + forward * 6.0 + Vector3(0.0, 0.6, 0.0), Vector3.UP)
	camera.fov = lerpf(camera.fov, 60.0 + (speed - 17.0) * 0.65, dt * 3.0)

	# Keep bokeh focus locked on the bird
	if bird.material != null:
		bird.material.set_shader_parameter("focus", camera.position.distance_to(bird.position))


func _step_rings() -> void:
	for r in rings:
		var node: MeshInstance3D = r["node"]
		var d := bird.position.distance_to(node.position)
		if not r["passed"] and d < 6.2:
			r["passed"] = true
			rings_passed += 1
			boost = 11.0
			node.material_override = ring_mat_passed
			_play_chime(CHIME_FREQS[rings_passed % CHIME_FREQS.size()])
		elif node.position.z - bird.position.z > 40.0:
			# Recycle ring far ahead along the endless path
			var max_idx := 0
			for other in rings:
				max_idx = maxi(max_idx, int(other["index"]))
			var new_idx := max_idx + 1
			r["index"] = new_idx
			r["passed"] = false
			node.position = _ring_pos(new_idx)
			node.rotation = Vector3(PI * 0.5, _ring_yaw(new_idx), 0.0)
			node.material_override = ring_mat_active


func _step_audio_visuals(_dt: float) -> void:
	var mt := music.get_playback_position() if (music != null and music.playing) else fmod(sim_time, 84.0)
	var low_env: float = score.envelope("low", mt) if score != null and score.ok else 0.4
	var kick_p: float = ScoreScript.pulse(score.kick_t, score.kick_g, mt, 6.0) if score != null and score.ok else 0.0

	ocean_mat.set_shader_parameter("u_time", sim_time)
	ocean_mat.set_shader_parameter("u_swell", low_env)
	sky_mat.set_shader_parameter("u_pulse", kick_p)
	ring_mat_active.set_shader_parameter("u_time", sim_time)
	ring_mat_passed.set_shader_parameter("u_time", sim_time)


func _play_chime(freq_hz: float) -> void:
	if DisplayServer.get_name() == "headless" or chime_player == null:
		return
	if not chime_player.playing:
		chime_player.play()
	var pb := chime_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames := mini(pb.get_frames_available(), 4096)
	var sr := 44100.0
	for i in frames:
		var t := float(i) / sr
		var env := exp(-t * 9.0) * minf(t / 0.004, 1.0)
		var s := (sin(TAU * freq_hz * t) + 0.35 * sin(TAU * freq_hz * 2.0 * t)) * env * 0.28
		pb.push_frame(Vector2(s, s))


func _update_hud() -> void:
	if hud_label == null:
		return
	hud_label.visible = hud_visible
	if not hud_visible:
		return
	var mode := "FLAP" if Input.is_key_pressed(KEY_SPACE) else "GLIDE"
	hud_label.text = "MOTE FLIGHT  ·  Rings: %d  ·  %s (%.0f m/s)\n[WASD/Arrows] Steer  ·  [Space] Flap  ·  [H] HUD  ·  [R] Reset" % [rings_passed, mode, speed]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_H:
				hud_visible = not hud_visible
			KEY_R:
				bird.position = Vector3(0.0, 10.0, 0.0)
				yaw = 0.0; pitch = 0.0; bank = 0.0; speed = 18.0; boost = 0.0
			KEY_ESCAPE:
				get_tree().quit()


func _parse_args() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			_shot_dir = a.trim_prefix("--shots=")
			_shot_mode = true
		elif a.begins_with("--shot-times="):
			for s in a.trim_prefix("--shot-times=").split(","):
				if s.strip_edges() != "":
					_shot_times.append(s.to_float())


func _run_shots() -> void:
	DirAccess.make_dir_recursive_absolute(_shot_dir)
	hud_visible = false
	_update_hud()
	if _shot_times.is_empty():
		_shot_times = PackedFloat32Array([0.5, 2.0])
	for i in 4:
		await get_tree().process_frame
	for idx in _shot_times.size():
		var t := _shot_times[idx]
		sim_time = t
		bird.position = Vector3(sin(t * 0.5) * 8.0, 10.0 + sin(t) * 2.0, -t * 16.0)
		bird.rotation = Vector3(0.05 * sin(t), -0.15 * cos(t * 0.5), 0.25 * sin(t * 0.7))
		ocean.position.x = bird.position.x
		ocean.position.z = bird.position.z
		camera.position = bird.position + Vector3(0.0, 3.2, 11.5)
		camera.look_at(bird.position + Vector3(0.0, 0.5, -5.0), Vector3.UP)
		if bird.material != null:
			bird.material.set_shader_parameter("focus", camera.position.distance_to(bird.position))
		bird._process(0.016)
		_step_audio_visuals(0.016)
		await get_tree().process_frame
		await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png(_shot_dir.path_join("shot_%02d_%.2fs.png" % [idx, t]))
	get_tree().quit()
