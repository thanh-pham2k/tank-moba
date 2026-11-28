extends SceneTree

## Drives the live controller through pickups, combat, victory, and restart.
## Uses omniscient route selection, so elapsed time is a smoke metric.
const MAIN_SCENE := preload("res://scenes/Main.tscn")
var main: Main
var output := OS.get_environment("TANK_QA")
var use_player_input := OS.get_environment("TANK_PLAYER_INPUT") == "1"
var map_seed_override := OS.get_environment("TANK_MAP_SEED")
var map_size_override := OS.get_environment("TANK_MAP_SIZE")
var prioritize_upgrades := OS.get_environment("TANK_COMBAT_PROFILE") != "direct"
var path: Array[Vector3] = []
var frame_times: Array[float] = []
var last_render_usec := 0
var combat_active := false
var draw_call_peak := 0

func _initialize() -> void:
	process_frame.connect(measure_combat_frame)
	call_deferred("run")


func measure_combat_frame() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var now := Time.get_ticks_usec()
	if combat_active and last_render_usec > 0:
		frame_times.append((now - last_render_usec) / 1000.0)
		draw_call_peak = maxi(draw_call_peak,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	last_render_usec = now

func run() -> void:
	root.size = Vector2i(1280, 720)
	main = MAIN_SCENE.instantiate()
	main.intro_enabled = OS.get_environment("TANK_STRESS") != "1"
	root.add_child(main)
	main.begin_match()
	if OS.get_environment("TANK_STRESS") == "1":
		await stress_combat()
		return
	if OS.get_environment("TANK_ALL_MAPS") == "1":
		await run_all_maps()
		return
	var results: Array[int] = []
	seed(20261127)
	for i in range(2):
		if i > 0:
			main.restart_match()
		results.append(await match_run(i))
	print_frame_metrics()
	main.close_game(0 if results == [Main.MatchState.VICTORY, Main.MatchState.VICTORY] else 1)


func run_all_maps() -> void:
	var failures := 0
	main.intro_enabled = false
	for index in range(8):
		seed(20261127 + index)
		main._return_to_map_menu()
		(main.hud.get_node("ReadyPanel/VBox/MapConcepts") as Button).pressed.emit()
		if index > 0:
			(main.hud.concept_gallery.get_node("Content/Navigation/Next") as Button).pressed.emit()
		(main.hud.concept_gallery.get_node("Content/Navigation/Select") as Button).pressed.emit()
		var arena := main.arena
		if arena.layout_id != index or main.state != Main.MatchState.READY:
			push_error("Gallery did not apply selected arena %d" % index)
			failures += 1
		apply_map_overrides(arena)
		var data := arena.get_map_data()
		var points := data.enemy_spawns.duplicate()
		for route: Array in data.enemy_patrols:
			points.append_array(route)
		for pickup: Dictionary in data.pickup_spawns:
			points.append(pickup.cell)
		for point in points:
			if not arena.is_cell_reachable(data.player_spawn, point):
				push_error("Map %d has unreachable cell %s" % [index, point])
				failures += 1
		if index in [4, 6] and not check_safe_crossing(arena):
			push_error("Map %d has no connected safe crossing over its hazard" % (index + 1))
			failures += 1
		if not data.encounter_yard.has_point(data.boss_spawn) or not data.enemy_spawns.has(data.boss_spawn):
			push_error("Map %d has no fortress tank inside its encounter yard" % (index + 1))
			failures += 1
		main.hud.start_button.pressed.emit()
		if main.state != Main.MatchState.PLAYING:
			push_error("Start Match did not start map %d" % (index + 1))
			failures += 1
		if not output.is_empty():
			await process_frame
			capture_image("p8_arena_%02d.png" % (index + 1))
		if await match_run(index) != Main.MatchState.VICTORY:
			failures += 1
		main.hud.restart_button.pressed.emit()
		if main.arena.layout_id != index:
			push_error("Restart changed selected map")
			failures += 1
		apply_map_overrides(main.arena)
		if await check_map_mechanics(index):
			print("Map ", index + 1, " mechanic verified")
		else:
			push_error("Map %d mechanic check failed" % (index + 1))
			failures += 1
	print_frame_metrics()
	main.close_game(1 if failures > 0 else 0)


func apply_map_overrides(arena: Arena) -> void:
	if map_seed_override.is_empty() and map_size_override.is_empty():
		return
	var width := -1 if map_size_override.is_empty() else map_size_override.to_int()
	var terrain_seed := -1 if map_seed_override.is_empty() else map_seed_override.to_int()
	arena.build_arena(width, -1, terrain_seed)
	main.hud.set_arena(arena)


func bridge_waypoints(arena: Arena) -> Array[Vector2i]:
	var anchors: Array[Vector2i] = [Vector2i(40, 41), Vector2i(57, 41)]
	if arena.layout_id == 6:
		anchors = [Vector2i(27, 27), Vector2i(43, 35), Vector2i(48, 39)]
	for i in range(anchors.size()):
		anchors[i] = Vector2i(Vector2(anchors[i]) * arena.map_size / 80.0)
	return anchors


func check_safe_crossing(arena: Arena) -> bool:
	var data := arena.get_map_data()
	var anchors := bridge_waypoints(arena)
	var left: Vector2i = anchors.front()
	var right: Vector2i = anchors.back()
	var pending: Array[Vector2i] = [left]
	var visited := {left: true}
	var borders_hazard := false
	if data.get_cell(left.x, left.y) != MapGenerator.CellType.BRIDGE:
		return false
	while not pending.is_empty():
		var cell: Vector2i = pending.pop_back()
		for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var neighbor := cell + offset
			var kind := data.get_cell(neighbor.x, neighbor.y)
			if kind == MapGenerator.CellType.HAZARD:
				borders_hazard = true
			elif kind == MapGenerator.CellType.BRIDGE and not visited.has(neighbor):
				visited[neighbor] = true
				pending.append(neighbor)
	if arena.layout_id == 4:
		var rewards_crossing := false
		for pickup: Dictionary in data.pickup_spawns:
			rewards_crossing = rewards_crossing or (pickup.kind == EnergyType.Kind.MULTI_SHOT and visited.has(pickup.cell))
		if not rewards_crossing:
			return false
	return borders_hazard and visited.has(right) and arena.is_cell_reachable(data.player_spawn, left)


func check_map_mechanics(index: int) -> bool:
	var arena := main.arena
	var player := arena.player_tank
	var data := arena.get_map_data()
	var controller := player.get_node("PlayerController") as PlayerController
	controller.set_manual_input(Vector2.ZERO, player.position + Vector3.RIGHT, false)
	# Each fixture measures terrain on a fresh restart without enemy fire.
	for enemy in arena.enemy_tanks:
		enemy.get_node("NPCController").set_physics_process(false)
	var expected := [
		MapGenerator.CellType.DENSE_BUSH, MapGenerator.CellType.MINE, MapGenerator.CellType.HAZARD,
		MapGenerator.CellType.CONVEYOR, MapGenerator.CellType.HAZARD, MapGenerator.CellType.GATE,
		MapGenerator.CellType.MUD, MapGenerator.CellType.GATE,
	]
	if index == 1 and data.grid.count(MapGenerator.CellType.MINE) != 3:
		return false
	if index in [4, 6] and not await drive_crossing(arena, controller):
		return false
	if index == 7:
		var turrets := 0
		for tank in arena.enemy_tanks:
			if tank.get_node("NPCController").stationary:
				turrets += 1
		if turrets != 2:
			return false
	if index in [0, 1, 2, 3, 4, 7]:
		await physics_frame
		var cover_kind := MapGenerator.CellType.CLIFF if index in [0, 1, 2, 4] else MapGenerator.CellType.STRUCTURE
		var structure_index := data.grid.find(cover_kind)
		if structure_index < 0:
			return false
		var solid := Vector2i(structure_index % data.size, floori(float(structure_index) / data.size))
		if index == 0:
			solid = MapGenerator._scaled(data, Vector2i(37, 36))
		var solid_pos := arena.grid_to_world(solid)
		var query := PhysicsRayQueryParameters3D.create(solid_pos + Vector3.UP * 3.0, solid_pos, 1)
		var hit := arena.get_world_3d().direct_space_state.intersect_ray(query)
		if not arena._astar.is_point_solid(solid) or not hit.has("collider"):
			return false
		if not hit.collider.is_in_group("indestructible"):
			return false
	var cell_index := data.grid.find(expected[index])
	if index == 2:
		# Measure drift inside the ice sheet clear of its solid perimeter.
		while cell_index >= 0 and data.grid[cell_index + 1] != MapGenerator.CellType.HAZARD:
			cell_index = data.grid.find(expected[index], cell_index + 1)
	if cell_index < 0:
		return false
	var cell := Vector2i(cell_index % data.size, floori(float(cell_index) / data.size))
	if index in [5, 7]:
		for item in arena.obstacles_root.get_children():
			if item is DestructibleObstacle and item.grid_cell == cell:
				var position := arena.grid_to_world(cell)
				var start := position + Vector3(0, 0.42, 1)
				var finish := position + Vector3(0, 0.42, -1)
				var through := PhysicsRayQueryParameters3D.create(start, finish, 1)
				var space := arena.get_world_3d().direct_space_state
				var before := arena.find_path(start, finish)
				if before.size() <= 3 or space.intersect_ray(through).get("collider") != item:
					return false
				player.global_position = start + Vector3(0, -0.42, 0.35)
				player.velocity = Vector3.ZERO
				controller.set_manual_input(Vector2.ZERO, position, true)
				for frame in range(160):
					await physics_frame
					if not arena._astar.is_point_solid(cell):
						break
				controller.set_manual_input(Vector2.ZERO, position, false)
				await physics_frame
				return arena.find_path(start, finish).size() == 3 and space.intersect_ray(through).is_empty()
		return false
	player.position = arena.grid_to_world(cell)
	if index == 0:
		return arena.is_concealed(player)
	var hp := player.health_component.current_hp
	if index == 2:
		player.velocity = Vector3.RIGHT * 5
	if index == 6:
		controller.set_manual_input(Vector2.RIGHT, player.position + Vector3.RIGHT, false)
	else:
		controller.set_manual_input(Vector2.ZERO, player.position + Vector3.RIGHT, false)
	var frames := 45 if index == 1 else 20
	for frame in range(frames):
		await physics_frame
	match index:
		1:
			return arena.terrain_for(player) != MapGenerator.CellType.MINE and player.health_component.current_hp < hp
		2:
			return player.position.x > arena.grid_to_world(cell).x + 0.4
		3:
			if player.position.x <= arena.grid_to_world(cell).x + 0.25:
				push_error("Conveyor failed to move the tank")
				return false
			for item in arena.obstacles_root.get_children():
				if item is DestructibleObstacle and data.get_cell(item.grid_cell.x, item.grid_cell.y) == MapGenerator.CellType.EXPLOSIVE:
					player.position = item.global_position + Vector3.BACK * 1.5
					hp = player.health_component.current_hp
					item.take_damage(999.0)
					for frame in range(20):
						if player.health_component.current_hp != hp:
							push_error("Drum damaged the tank before the blast warning ended")
							return false
						await physics_frame
					for frame in range(16):
						await physics_frame
						if player.health_component.current_hp < hp:
							return true
					push_error("Drum blast did not damage the tank")
					return false
			return false
		4:
			return player.health_component.current_hp < hp
		6:
			if player.velocity.length() <= 0.0 or player.velocity.length() >= player.movement_component.move_speed * 0.65:
				return false
			var pool_index := data.grid.find(MapGenerator.CellType.HAZARD)
			if pool_index < 0:
				return false
			player.position = arena.grid_to_world(Vector2i(pool_index % data.size, floori(float(pool_index) / data.size)))
			controller.set_manual_input(Vector2.ZERO, player.position + Vector3.RIGHT, false)
			hp = player.health_component.current_hp
			for frame in range(18):
				await physics_frame
			return player.health_component.current_hp < hp
	return false


func drive_crossing(arena: Arena, controller: PlayerController) -> bool:
	var player := arena.player_tank
	var points := bridge_waypoints(arena)
	player.global_position = arena.grid_to_world(points.pop_front())
	player.velocity = Vector3.ZERO
	var health := player.health_component.current_hp
	for cell in points:
		var destination := arena.grid_to_world(cell)
		var arrived := false
		for frame in range(420):
			var offset := destination - player.global_position
			if offset.length() < 0.25:
				arrived = true
				break
			controller.set_manual_input(Vector2(offset.x, offset.z).limit_length(), destination, false)
			await physics_frame
			if arena.terrain_for(player) != MapGenerator.CellType.BRIDGE:
				return false
		if not arrived:
			return false
	controller.set_manual_input(Vector2.ZERO, player.global_position + Vector3.RIGHT, false)
	return is_equal_approx(health, player.health_component.current_hp)


func print_frame_metrics() -> void:
	if frame_times.is_empty():
		return
	frame_times.sort()
	var sum := 0.0
	for sample in frame_times:
		sum += sample
	print("Combat frames=", frame_times.size(), " wall_clock_fps=", snappedf(1000.0 * frame_times.size() / sum, 0.1),
		" wall_clock_p95_ms=", snappedf(frame_times[ceili(frame_times.size() * 0.95) - 1], 0.01), " peak_draw_calls=", draw_call_peak)


func match_run(index: int) -> int:
	var arena := main.arena
	var player := arena.player_tank
	var controller: PlayerController = player.get_node("PlayerController")
	var elapsed := 0
	var enemy_count := 5
	var captured := false
	var focus_order: Array[EnergyType.Kind] = [EnergyType.Kind.RAPID_FIRE, EnergyType.Kind.MOVE_SPEED, EnergyType.Kind.MULTI_SHOT]
	if not prioritize_upgrades:
		focus_order.clear()
	var lowest_hp := player.health_component.current_hp
	var repair_target: EnergyPickup
	var player_volleys := [0]
	if use_player_input:
		player.weapon_component.fired.connect(func(_shot): player_volleys[0] += 1)
	path.clear()
	while main.state == Main.MatchState.PLAYING and elapsed < 60 * 180:
		await physics_frame
		if not is_instance_valid(player) or main.state != Main.MatchState.PLAYING:
			break
		elapsed += 1
		lowest_hp = minf(lowest_hp, player.health_component.current_hp)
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
		if not is_instance_valid(repair_target) and player.health_component.current_hp < 83.0:
			for pickup: EnergyPickup in arena.pickups_root.get_children():
				if pickup.energy_type.kind == EnergyType.Kind.REPAIR and pos.distance_to(pickup.position) < 12.0:
					repair_target = pickup
					break
		if is_instance_valid(repair_target):
			goal = repair_target.position
		elif not focus_order.is_empty():
			for pickup: EnergyPickup in arena.pickups_root.get_children():
				if pickup.energy_type.kind == focus_order[0]:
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
		if use_player_input:
			_play_with_input(Vector2(move.x, move.z), target.global_position + Vector3.UP * player.turret.position.y)
		else:
			controller.set_manual_input(Vector2(move.x, move.z), aim, shoot)
		if enemy_count != arena.get_alive_enemy_count():
			enemy_count = arena.get_alive_enemy_count()
			print("Match ", index + 1, " remaining ", enemy_count, " at ", snappedf(elapsed / 60.0, 0.01), " sec, HP ", player.health_component.current_hp)
		if not output.is_empty() and shoot and distance < 8.0 and not captured and player.progression_component.get_projectile_count() > 1:
			captured = true
			if index == 0:
				capture_combat()
	combat_active = false
	if use_player_input:
		_play_with_input(Vector2.ZERO, Vector3.ZERO)
		print("Map ", index + 1, " auto-fire volleys=", player_volleys[0])
		if player_volleys[0] == 0:
			push_error("No automatic shots fired on map %d" % (index + 1))
			return Main.MatchState.DEFEAT
	if main.state == Main.MatchState.DEFEAT:
		lowest_hp = 0.0
	print("Match ", index + 1, " outcome=", Main.MatchState.keys()[main.state], " simulated seconds=", snappedf(elapsed / 60.0, 0.01),
		" lowest HP=", lowest_hp, " seed=", arena.map_seed)
	return main.state


func _play_with_input(move: Vector2, aim: Vector3) -> void:
	var actions := {
		"move_left": -move.x, "move_right": move.x,
		"move_up": -move.y, "move_down": move.y,
	}
	for action: String in actions:
		if actions[action] > 0.0:
			Input.action_press(action, actions[action])
		else:
			Input.action_release(action)
	var motion := InputEventMouseMotion.new()
	motion.position = main.arena.camera.unproject_position(aim)
	root.push_input(motion, true)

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
