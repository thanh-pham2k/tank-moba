extends SceneTree

## Drives the live controller through pickups, combat, victory, and restart.
## Uses omniscient route selection, so elapsed time is a smoke metric.
const MAIN_SCENE := preload("res://scenes/Main.tscn")
var main: Main
var output := OS.get_environment("TANK_QA")
var path: Array[Vector3] = []
var frame_times: Array[float] = []
var combat_active := false
var draw_call_peak := 0

func _initialize() -> void:
	process_frame.connect(measure_combat_frame)
	call_deferred("run")


func measure_combat_frame() -> void:
	if combat_active and DisplayServer.get_name() != "headless":
		frame_times.append(root.get_process_delta_time() * 1000.0)
		draw_call_peak = maxi(draw_call_peak,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))

func run() -> void:
	root.size = Vector2i(1280, 720)
	main = MAIN_SCENE.instantiate()
	main.intro_enabled = OS.get_environment("TANK_STRESS") != "1"
	root.add_child(main)
	main.begin_match()
	if OS.get_environment("TANK_STRESS") == "1":
		await stress_combat()
		return
	var results: Array[int] = []
	seed(20261127)
	for i in range(2):
		if i > 0:
			main.restart_match()
		results.append(await match_run(i))
	print_frame_metrics()
	main.close_game(0 if results == [Main.MatchState.VICTORY, Main.MatchState.VICTORY] else 1)


func print_frame_metrics() -> void:
	if frame_times.is_empty():
		return
	frame_times.sort()
	var sum := 0.0
	for sample in frame_times:
		sum += sample
	print("Combat frames=", frame_times.size(), " average_fps=", snappedf(1000.0 * frame_times.size() / sum, 0.1),
		" p95_ms=", snappedf(frame_times[ceili(frame_times.size() * 0.95) - 1], 0.01), " peak_draw_calls=", draw_call_peak)


func match_run(index: int) -> int:
	var arena := main.arena
	var player := arena.player_tank
	var controller: PlayerController = player.get_node("PlayerController")
	var elapsed := 0
	var enemy_count := 5
	var captured := false
	var focus_order: Array[EnergyType.Kind] = [EnergyType.Kind.RAPID_FIRE, EnergyType.Kind.MOVE_SPEED, EnergyType.Kind.MULTI_SHOT]
	path.clear()
	while main.state == Main.MatchState.PLAYING and elapsed < 60 * 180:
		await physics_frame
		if not is_instance_valid(player) or main.state != Main.MatchState.PLAYING:
			break
		elapsed += 1
		var pos := player.global_position
		var target: BaseTank
		var distance := INF
		for e in arena.enemy_tanks:
			if is_instance_valid(e) and e.is_alive() and pos.distance_to(e.position) < distance:
				distance = pos.distance_to(e.position)
				target = e
		if not is_instance_valid(target):
			continue
		var aim := target.position + target.velocity * minf(0.55, distance / player.progression_component.get_effective_projectile_speed())
		var line := PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 0.42, target.position + Vector3.UP * 0.42)
		line.collision_mask = 5
		var impact := player.get_world_3d().direct_space_state.intersect_ray(line)
		var shoot: bool = distance < 15.0 and (impact.is_empty() or impact.collider == target or impact.collider.is_in_group("destructible"))
		var goal := target.position
		for pickup: EnergyPickup in arena.pickups_root.get_children():
			if (not focus_order.is_empty() and pickup.energy_type.kind == focus_order[0]) or (
				pickup.energy_type.kind == EnergyType.Kind.REPAIR and player.health_component.current_hp < 83.0
				and pos.distance_to(pickup.position) < 12.0):
				goal = pickup.position
				break
		if not focus_order.is_empty():
			var prog := player.progression_component
			if (focus_order[0] == EnergyType.Kind.RAPID_FIRE and prog.rapid_fire_level > 0
				or focus_order[0] == EnergyType.Kind.MOVE_SPEED and prog.move_speed_level > 0
				or focus_order[0] == EnergyType.Kind.MULTI_SHOT and prog.multi_shot_level > 0):
				print("Match ", index + 1, " upgrade ", focus_order.pop_front(), " at ", snappedf(elapsed / 60.0, 0.01))
		if elapsed % 12 == 1:
			path = arena.find_path(pos, goal)
			if path.size() > 1:
				path.pop_front()
		while not path.is_empty() and path[0].distance_to(pos) < 0.26:
			path.pop_front()
		var next := path[0] if not path.is_empty() else goal
		var move := (next - pos).limit_length()
		if shoot and impact.get("collider") == target and distance < 10.0 and goal == target.position:
			var radial := (target.position - pos).normalized()
			var side := Vector3(radial.z, 0.0, -radial.x) * (1.0 if elapsed % 210 < 105 else -1.0)
			move = (side * 0.85 + radial * clampf((distance - 6.0) * 0.3, -1.0, 1.0)).limit_length()
		combat_active = shoot
		controller.set_manual_input(Vector2(move.x, move.z), aim, shoot)
		if enemy_count != arena.get_alive_enemy_count():
			enemy_count = arena.get_alive_enemy_count()
			print("Match ", index + 1, " remaining ", enemy_count, " at ", snappedf(elapsed / 60.0, 0.01), " sec, HP ", player.health_component.current_hp)
		if not output.is_empty() and shoot and distance < 8.0 and not captured and player.progression_component.get_projectile_count() > 1:
			captured = true
			if index == 0:
				capture_combat()
	combat_active = false
	print("Match ", index + 1, " outcome=", Main.MatchState.keys()[main.state], " simulated seconds=", snappedf(elapsed / 60.0, 0.01))
	return main.state

func capture_combat() -> void:
	await create_timer(0.18).timeout
	capture_image("p5_12_combat.png")


func capture_image(filename: String) -> void:
	RenderingServer.force_draw()
	var error := root.get_texture().get_image().save_png(output.path_join(filename))
	if error != OK:
		push_error("Screenshot failed: %s" % error_string(error))


func stress_combat() -> void:
	var arena := main.arena
	var player := arena.player_tank
	var controller := player.get_node("PlayerController") as PlayerController
	player.position = Vector3(0.0, 0.0, -2.0)
	arena.camera.set_target(player)
	var caps: Array[EnergyType.Kind] = [EnergyType.Kind.RAPID_FIRE, EnergyType.Kind.MOVE_SPEED,
		EnergyType.Kind.DAMAGE, EnergyType.Kind.BULLET_SPEED, EnergyType.Kind.MULTI_SHOT, EnergyType.Kind.PIERCING]
	for kind in caps:
		for i in range(8):
			player.collect_energy(EnergyCatalog.create(kind))
	player.progression_component.shield_timer = 8.0
	for i in range(arena.enemy_tanks.size()):
		var enemy := arena.enemy_tanks[i]
		enemy.position = player.position + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 5.0) * 5.3
		# Keep five live firing opponents active for the entire fixture.
		enemy.health_component.max_hp = 10000.0
		enemy.health_component.current_hp = 10000.0

	var player_volley := [0]
	var enemy_volley := [0]
	var peak_projectiles := 0
	player.weapon_component.fired.connect(func(_shot): player_volley[0] += 1)
	for enemy in arena.enemy_tanks:
		enemy.weapon_component.fired.connect(func(_shot): enemy_volley[0] += 1)
	combat_active = true
	for tick in range(360):
		await physics_frame
		var aim := Vector3.RIGHT.rotated(Vector3.UP, tick * 0.045)
		controller.set_manual_input(Vector2(-aim.z, aim.x) * 0.27, player.position + aim * 8.0, true)
		var active_projectiles := 0
		for entity in arena.entities_root.get_children():
			if entity is Projectile:
				active_projectiles += 1
		peak_projectiles = maxi(peak_projectiles, active_projectiles)
		if tick == 160 and not output.is_empty():
			capture_image("p5_12_stress.png")
	combat_active = false
	print("Maximum-upgrade stress player volleys=", player_volley[0], " NPC shots=", enemy_volley[0],
		" peak_projectiles=", peak_projectiles)
	print_frame_metrics()
	main.close_game(0 if player_volley[0] >= 25 and enemy_volley[0] >= 15 and peak_projectiles >= 20 else 1)
