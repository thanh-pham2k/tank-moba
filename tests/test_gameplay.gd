extends SceneTree

## Comprehensive automated headless gameplay verification for Tank Chaos P5.

const MAIN_SCENE := preload("res://scenes/Main.tscn")
const BIOME_LAYOUTS := preload("res://scripts/Arena/BiomeLayouts.gd")

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)
	else:
		print("PASS: " + msg)


func _step_physics(frames: int) -> void:
	for _i in range(frames):
		await physics_frame


func _initialize() -> void:
	create_timer(35.0).timeout.connect(func():
		push_error("WATCHDOG TIMEOUT")
		quit(1)
	)
	call_deferred("_run_all_tests")


func _aim_cursor(arena: Arena, point: Vector3) -> void:
	point.y = arena.player_tank.turret.global_position.y
	var motion := InputEventMouseMotion.new()
	motion.position = arena.camera.unproject_position(point)
	root.push_input(motion, true)


func _test_intro() -> void:
	var main := MAIN_SCENE.instantiate() as Main
	root.add_child(main)
	_assert(not main.hud.intro_panel.visible, "Intro hint waits for Start")
	var preview_button := main.hud.get_node("ReadyPanel/VBox/MapConcepts") as Button
	var gallery := main.hud.concept_gallery as PanelContainer
	preview_button.pressed.emit()
	_assert(gallery.visible and not main.hud.ready_panel.visible and main.state == Main.MatchState.READY,
		"Viewing concepts preserves the ready state")
	var previous := gallery.get_node("Content/Navigation/Previous") as Button
	var next := gallery.get_node("Content/Navigation/Next") as Button
	var title := gallery.get_node("Content/Title") as Label
	previous.pressed.emit()
	_assert(title.text == "Iron Fortress", "Gallery wraps to the eighth concept")
	next.pressed.emit()
	_assert(title.text == "Green Frontier", "Gallery wraps back to the first concept")
	(gallery.get_node("Content/Navigation/Back") as Button).pressed.emit()
	_assert(not gallery.visible and main.hud.ready_panel.visible, "Back restores the start menu")
	main.begin_match()
	var arena := main.arena
	_assert(arena.enemy_tanks.size() == 1 and arena.get_alive_enemy_count() == 5,
		"Intro starts with one patrol in a five-enemy match")
	_assert(main.hud.intro_panel.visible, "Intro shows the driving objective")
	main.toggle_pause()
	_assert(not main.hud.intro_panel.visible, "Pause hides the intro objective")
	main.toggle_pause()

	var player := arena.player_tank
	Input.action_press("move_up")
	for i in range(120):
		await physics_frame
		if player.progression_component.rapid_fire_level > 0:
			break
	Input.action_release("move_up")
	_assert(player.progression_component.rapid_fire_level == 1 and "shoots faster" in main.hud.toast_label.text,
		"Driving straight with W collects Rapid Fire and explains its effect")
	_assert(main.hud.toast_icon.visible and main.hud.toast_icon.texture == EnergyCatalog.icon_for(
		EnergyCatalog.create(EnergyType.Kind.RAPID_FIRE)), "Pickup notification uses the matching Energy icon")
	main.hud.show_toast("Arena open", Color.WHITE)
	_assert(not main.hud.toast_icon.visible, "A text-only toast clears the previous Energy icon")

	var patrol := arena.enemy_tanks[0]
	var npc := patrol.get_node("NPCController") as NPCController
	var warned := false
	var patrol_fired := [false]
	patrol.weapon_component.fired.connect(func(_shot): patrol_fired[0] = true)
	var auto_fired := [false]
	player.weapon_component.fired.connect(func(_shot): auto_fired[0] = true)
	for i in range(480):
		await physics_frame
		if not is_instance_valid(patrol) or not patrol.is_alive():
			break
		_aim_cursor(arena, patrol.global_position)
		var offset := patrol.position - player.position
		# Approach on the west side of the cover using normal input actions.
		if player.position.z > patrol.position.z + 4.0:
			Input.action_press("move_up")
		else:
			Input.action_release("move_up")
			if offset.x > 1.0 and offset.length() > 3.0:
				Input.action_press("move_right")
			else:
				Input.action_release("move_right")
		warned = warned or (npc.state == NPCController.AIState.AIM and not patrol_fired[0])
	Input.action_release("move_up")
	Input.action_release("move_right")
	await _step_physics(3)
	_assert(warned and patrol_fired[0] and auto_fired[0], "Intro patrol warns before firing and the player fires automatically")
	_assert(arena.enemy_tanks.size() == 5 and arena.get_alive_enemy_count() == 4
		and not main.hud.intro_panel.visible, "Defeating the patrol opens the full arena")
	main.restart_match()
	_assert(main.arena.enemy_tanks.size() == 5, "A completed intro is skipped on restart")
	root.remove_child(main)
	main.queue_free()


func _run_all_tests() -> void:
	print("=== Starting Tank Chaos P5 Automated Gameplay Verification ===")
	var missing := _missing_scene_dependencies("res://scenes") + _missing_scene_dependencies("res://resources")
	_assert(missing.is_empty(), "Scene and resource dependencies resolve (%s)" % ", ".join(missing))

	# 1. Configurable Map Sizes (40x40, 80x80, 100x100)
	var data40 := MapGenerator.generate(40, 5, 123)
	var data80 := MapGenerator.generate(80, 5, 123)
	var data100 := MapGenerator.generate(100, 5, 123)
	_assert(data40.size == 40 and data80.size == 80 and data100.size == 100, "MapGenerator supports 40x40, 80x80, 100x100")

	await _test_intro()

	var main: Main = MAIN_SCENE.instantiate() as Main
	main.intro_enabled = false
	root.add_child(main)
	_assert(main.state == Main.MatchState.READY and paused, "Ready holds simulation until Start")
	main.hud.start_button.pressed.emit()
	await _step_physics(3)

	var arena: Arena = main.arena
	_assert(arena != null and arena.map_size == 80, "Default 80x80 tactical arena initialized")
	_assert(main.hud.minimap != null and main.hud.minimap.visible and main.hud.minimap.position.x < 30.0 and main.hud.minimap.position.y < 30.0, "Top-left Minimap is visible")
	_assert(arena.player_tank != null and arena.player_tank.is_alive(), "Player tank spawned and alive")
	_assert(arena.enemy_tanks.size() == 5 and arena.get_alive_enemy_count() == 5, "5 NPC enemy tanks spawned")

	# Safe player spawn distance from all enemies
	var first_enemy_start := arena.enemy_tanks[0].global_position
	var min_enemy_dist := 9999.0
	for e in arena.enemy_tanks:
		min_enemy_dist = minf(min_enemy_dist, arena.player_tank.global_position.distance_to(e.global_position))
	_assert(min_enemy_dist >= 20.0, "Player spawns safely away from all 5 enemies (dist=%.1f)" % min_enemy_dist)

	# 2. Camera follow, clamping, and zoom
	_assert(arena.camera != null and arena.camera.projection == Camera3D.PROJECTION_ORTHOGONAL, "Orthographic camera active")
	_assert(is_equal_approx(arena.camera.size, 13.0) and is_equal_approx(arena.camera.rotation_degrees.x, -80.0), "Camera starts at 13 units and 80 degrees")
	arena.camera.set_zoom(22.0)
	_assert(is_equal_approx(arena.camera.size, 22.0), "Camera zoom is configurable")
	arena.camera.set_zoom(18.0)
	var bounds := Rect2(-42.251, -42.251, 84.502, 84.502)
	_assert(bounds.encloses(arena.camera.ground_view()), "Projected camera footprint is clamped")
	var start_view := arena.camera.ground_view().get_center()
	var probe := arena.player_tank.global_position + Vector3(3.0, 0.42, -2.0)
	var camera := arena.camera
	_assert(camera.screen_to_plane(camera.unproject_position(probe), probe.y).distance_to(probe) < 0.01,
		"Mouse projection is accurate at the muzzle plane")

	# 3. Navigation connectivity (AStarGrid2D)
	var path := arena.find_path(arena.player_tank.global_position, Vector3(0.0, 0.0, 0.0))
	_assert(path.size() > 2, "AStarGrid2D finds valid path from SW spawn to central combat plaza")

	for side: int in [40, 80, 100]:
		for seed_value: int in [123, 20261127, 1234]:
			var data := MapGenerator.generate(side, 5, seed_value)
			var grid_arena := Arena.new()
			grid_arena._setup_astar(data)
			var connected := true
			var entities := {data.player_spawn: true}
			for patrol: Array in data.enemy_patrols:
				for cell: Vector2i in patrol:
					connected = connected and grid_arena.is_cell_reachable(data.player_spawn, cell)
				connected = connected and not entities.has(patrol[0])
				entities[patrol[0]] = true
			for spec: Dictionary in data.pickup_spawns:
				var cell: Vector2i = spec["cell"]
				connected = connected and not entities.has(cell) and grid_arena.is_cell_reachable(data.player_spawn, cell)
				entities[cell] = true
			_assert(connected, "Spawns, patrols and Energy reachable and distinct (%s, seed %s)" % [side, seed_value])
			_assert(_terrain_is_connected(data), "Every walkable cell connects to spawn (%s, seed %s)" % [side, seed_value])
			_assert(_terrain_groups_are_valid(data), "Terrain has compact 3–8 object groups outside roads and reserves (%s, seed %s)" % [side, seed_value])
			grid_arena.free()
	var first_layout := MapGenerator.generate(80, 5, 41)
	_assert(first_layout.grid == MapGenerator.generate(80, 5, 41).grid
		and first_layout.grid != MapGenerator.generate(80, 5, 42).grid, "Terrain varies by seed and reproduces the same layout")
	for layout in range(1, BIOME_LAYOUTS.LAYOUTS.size()):
		for side in [40, 80, 100]:
			for seed_value in [123, 20261127, 1234]:
				var data := BIOME_LAYOUTS.generate(layout, side, 5, seed_value)
				var points := data.enemy_spawns.duplicate()
				for route: Array in data.enemy_patrols:
					points.append_array(route)
				for pickup: Dictionary in data.pickup_spawns:
					points.append(pickup.cell)
				var walkable := not MapGenerator.is_solid(data.get_cell(data.player_spawn.x, data.player_spawn.y))
				for point in points:
					var kind := data.get_cell(point.x, point.y)
					walkable = walkable and not MapGenerator.is_solid(kind)
					if layout in [4, 6]:
						walkable = walkable and kind != MapGenerator.CellType.HAZARD
				_assert(walkable and _terrain_is_connected(data),
					"Map %d walkable grid, NPC routes and Energy connect (%d, seed %d)" % [layout + 1, side, seed_value])

	# 4. Player Movement & Independent Turret Rotation
	var player: BaseTank = arena.player_tank
	var ctrl: PlayerController = player.get_node("PlayerController") as PlayerController
	_assert(ctrl.auto_fire_enabled and ctrl.auto_focus_enabled, "Cursor-based automatic fire is enabled by default")
	ctrl.auto_fire_enabled = false
	ctrl.auto_focus_enabled = false
	var p_start := player.global_position
	ctrl.set_manual_input(Vector2(1.0, 0.0), p_start + Vector3(0.0, 0.0, -6.0), false)
	await _step_physics(15)
	_assert(player.global_position.x > p_start.x + 0.3, "Player moved along +X")
	_assert(player.weapon_component.get_aim_direction().z < -0.8, "Turret aims independently toward -Z")
	var authored_pickup: EnergyPickup = arena.pickups_root.get_child(1)
	var speed_pickup_pos := authored_pickup.global_position
	ctrl.set_manual_input(Vector2.RIGHT, p_start + Vector3(0.0, 0.0, -6.0), false)
	await _step_physics(58)
	_assert(not is_instance_valid(authored_pickup) and player.progression_component.move_speed_level == 1,
		"Driving over an authored Energy collects it through the physics signal")
	_assert(player.global_position.x >= speed_pickup_pos.x - 0.8, "Player crossed the spawn road")
	_assert(arena.camera.ground_view().get_center().distance_to(start_view) > 2.0, "Camera follows player past dead zone")
	_assert(camera.screen_to_plane(camera.unproject_position(probe), probe.y).distance_to(probe) < 0.01,
		"Projection stays accurate after camera movement")
	ctrl.set_manual_input(Vector2(1.0, 1.0), probe, false)
	await _step_physics(30)
	_assert(is_equal_approx(player.velocity.length(), player.movement_component.move_speed), "Diagonal input preserves top speed")
	ctrl.clear_manual_input()

	# 5. Energy Pickups & Progression (Rapid Fire, Move Speed, Multi-Shot, Damage, Bullet Speed, Repair, Shield, Piercing)
	var prog := player.progression_component
	var test_pickup := arena.spawn_pickup(player.global_position + Vector3(2.0, 0.0, 0.0), EnergyType.Kind.RAPID_FIRE)
	await _step_physics(2)
	_assert(test_pickup.collect_by(player) == true, "EnergyPickup collected by player")
	_assert(test_pickup.collect_by(player) == false, "Duplicate pickup collection prevented")
	_assert(prog.rapid_fire_level == 1 and is_equal_approx(prog.get_fire_rate_multiplier(), 1.25), "Rapid Fire Lv.1 = 125% rate")

	# Cap Rapid Fire at Lv.4
	for _i in range(6):
		player.collect_energy(EnergyCatalog.create(EnergyType.Kind.RAPID_FIRE))
	_assert(prog.rapid_fire_level == 4 and is_equal_approx(prog.get_fire_rate_multiplier(), 2.0), "Rapid Fire capped at Lv.4 (200%)")

	# Move Speed Lv.1 -> Lv.4
	var base_spd := player.movement_component.move_speed
	player.collect_energy(EnergyCatalog.create(EnergyType.Kind.MOVE_SPEED))
	_assert(player.movement_component.move_speed > base_spd, "Move Speed increases on pickup")
	for _i in range(5):
		player.collect_energy(EnergyCatalog.create(EnergyType.Kind.MOVE_SPEED))
	_assert(prog.move_speed_level == 4 and is_equal_approx(prog.get_move_speed_multiplier(), 1.6), "Move Speed capped at Lv.4 (160%)")

	# Damage & Bullet Speed caps
	for _i in range(5):
		player.collect_energy(EnergyCatalog.create(EnergyType.Kind.DAMAGE))
		player.collect_energy(EnergyCatalog.create(EnergyType.Kind.BULLET_SPEED))
	_assert(prog.damage_level == 4 and is_equal_approx(prog.get_damage_multiplier(), 1.6), "Damage capped at Lv.4 (+60%)")
	_assert(prog.bullet_speed_level == 4 and is_equal_approx(prog.get_bullet_speed_multiplier(), 1.6), "Bullet Speed capped at Lv.4 (+60%)")

	# Multi-Shot: Single -> Triple -> Five-Way
	var triple_spawned := [0]
	var count_cb := func(n: Node):
		if n is Projectile:
			triple_spawned[0] += 1
	arena.entities_root.child_entered_tree.connect(count_cb)
	player.collect_energy(EnergyCatalog.create(EnergyType.Kind.MULTI_SHOT))
	_assert(prog.get_projectile_count() == 3, "Multi-Shot Lv.1 = 3 projectiles")
	ctrl.set_manual_input(Vector2.ZERO, player.global_position + Vector3(5.0, 0.0, 0.0), true)
	await _step_physics(2)
	arena.entities_root.child_entered_tree.disconnect(count_cb)
	_assert(triple_spawned[0] >= 3, "Triple Shot spawns 3 projectiles")
	ctrl.clear_manual_input()
	await _step_physics(20)

	player.collect_energy(EnergyCatalog.create(EnergyType.Kind.MULTI_SHOT))
	player.collect_energy(EnergyCatalog.create(EnergyType.Kind.MULTI_SHOT)) # test cap at Lv.2
	_assert(prog.multi_shot_level == 2 and prog.get_projectile_count() == 5, "Multi-Shot capped at Lv.2 (5-way)")

	var hull_top := player.chassis_mesh.get_surface_override_material(1) as StandardMaterial3D
	var turret_top := player.turret_mesh.get_surface_override_material(1) as StandardMaterial3D
	var track := player.get_node("Visual/Chassis/Tracks/TrackLeft") as MeshInstance3D
	var track_top := track.get_surface_override_material(1) as StandardMaterial3D
	_assert(hull_top.albedo_texture == player.top_textures[0] and turret_top.albedo_texture == player.top_textures[1]
		and track_top.albedo_texture == player.top_textures[2], "Each tank face has its own top texture")

	# Repair clamped to max_hp
	_assert(player.take_damage(40.0, 1) == BaseTank.HitResult.DAMAGED, "Hostile hit reports armor damage")
	_assert(hull_top.albedo_texture == null and turret_top.albedo_texture == null
		and track_top.albedo_texture == player.top_textures[2], "Hit flash affects armor faces and preserves track texture")
	await _step_physics(8)
	_assert(hull_top.albedo_texture == player.top_textures[0] and turret_top.albedo_texture == player.top_textures[1],
		"Hit flash restores the face-specific armor textures")
	var hp_after_hit := player.health_component.current_hp
	player.collect_energy(EnergyCatalog.create(EnergyType.Kind.REPAIR))
	_assert(player.health_component.current_hp > hp_after_hit, "Repair restores HP")
	player.collect_energy(EnergyCatalog.create(EnergyType.Kind.REPAIR))
	player.collect_energy(EnergyCatalog.create(EnergyType.Kind.REPAIR))
	_assert(player.health_component.current_hp <= player.health_component.max_hp, "Repair does not exceed max_hp")

	# Shield blocks damage while active
	player.collect_energy(EnergyCatalog.create(EnergyType.Kind.SHIELD))
	_assert(prog.has_shield(), "Shield activates on pickup")
	_assert(main.hud.shield_row.visible and is_equal_approx(main.hud.shield_bar.max_value, 5.0),
		"Shield bar shows the active duration")
	var hp_shielded := player.health_component.current_hp
	_assert(player.take_damage(50.0, 1) == BaseTank.HitResult.SHIELDED, "Absorbed hit reports shield contact")
	_assert(player.take_damage(50.0, player.stats.team) == BaseTank.HitResult.IGNORED, "Friendly fire reports no damage or shield impact")
	_assert(is_equal_approx(player.health_component.current_hp, hp_shielded), "Shield blocks incoming damage")
	prog.shield_timer = 0.01
	await _step_physics(2)
	_assert(not prog.has_shield(), "Shield expires after duration")
	_assert(not main.hud.shield_row.visible and is_zero_approx(main.hud.shield_bar.value),
		"Shield bar hides and resets on expiry")

	# 6. Piercing Shot + Destructible BrickWall + Crate Loot Drop
	player.collect_energy(EnergyCatalog.create(EnergyType.Kind.PIERCING))
	_assert(prog.get_pierce_count() == 1, "Piercing Shot Lv.1 penetrates 1 extra target")

	# Find a BrickWall and a WoodenCrate
	var brick: DestructibleObstacle = null
	var crate: DestructibleObstacle = null
	var boundary: Node3D = null
	for obs in arena.obstacles_root.get_children():
		if obs is DestructibleObstacle:
			if obs.drop_loot and crate == null:
				crate = obs
			elif obs.grid_cell == Vector2i(43, 52):
				brick = obs
		elif obs.is_in_group("indestructible") and boundary == null:
			boundary = obs
	_assert(brick != null and crate != null and boundary != null, "BrickWall, WoodenCrate, and BoundaryWall exist")
	_assert(not boundary.has_method("take_damage"), "Indestructible BoundaryWall cannot be damaged")

	arena.balance = arena.balance.duplicate()
	arena.balance.crate_drop_chance = 1.0
	arena.balance.crate_loot.assign([EnergyType.Kind.REPAIR])
	var pickups_before_crate := arena.pickups_root.get_child_count()
	# Destroy crate (drop_loot = true, 65% chance; also verify brick updates navigation)
	var brick_cell := brick.grid_cell
	var crate_cell := crate.grid_cell
	var shortcut_from := arena.grid_to_world(brick_cell + Vector2i.UP)
	var shortcut_to := arena.grid_to_world(brick_cell + Vector2i.DOWN)
	var detour_length := arena.find_path(shortcut_from, shortcut_to).size()
	var nav_events := [0]
	arena.navigation_updated.connect(func(): nav_events[0] += 1)
	brick.take_damage(999.0, 0)
	crate.take_damage(999.0, 0)
	await _step_physics(2)
	_assert(not is_instance_valid(brick), "Destructible BrickWall destroyed")
	_assert(not arena._astar.is_point_solid(brick_cell) and arena.get_map_data().get_cell(brick_cell.x, brick_cell.y) == MapGenerator.CellType.DIRT, "AStarGrid2D opens navigation cell after BrickWall destruction")

	_assert(detour_length > 3 and arena.find_path(shortcut_from, shortcut_to).size() == 3 and nav_events[0] == 2,
		"Destroying the supply wall creates a shorter route and invalidates NPC navigation")
	_assert(arena.pickups_root.get_child_count() == pickups_before_crate + 1, "Crate drops exactly one configured Energy")
	var crate_drop: EnergyPickup = arena.pickups_root.get_child(-1)
	_assert(crate_drop.energy_type.kind == EnergyType.Kind.REPAIR and arena.world_to_grid(crate_drop.position) == crate_cell,
		"Crate loot table and spawn cell are used")

	# 7. NPC AI Patrol, Detection & Live Damage to Player (not immortal) + Player Auto-Focus
	var ai_enemy: BaseTank = arena.enemy_tanks[0]
	var ai_ctrl := ai_enemy.get_node("NPCController") as NPCController
	_assert(ai_ctrl.state == NPCController.AIState.PATROL and ai_enemy.global_position.distance_to(first_enemy_start) > 1.0,
		"Distant NPC actively follows its patrol")
	# Obstruction interrupts detection even when the player is inside detection radius.
	var sight_wall: StaticBody3D = Arena.BOUNDARY_SCENE.instantiate()
	arena.obstacles_root.add_child(sight_wall)
	sight_wall.position = Vector3(0.0, 0.0, 0.0)
	player.global_position = Vector3(-3.0, 0.0, 0.0)
	ai_enemy.global_position = Vector3(3.0, 0.0, 0.0)
	ctrl.auto_focus_enabled = true
	ctrl.auto_fire_enabled = true
	for i in range(8):
		_aim_cursor(arena, ai_enemy.global_position)
		await physics_frame
	_assert(not ai_ctrl._has_line_of_sight(player) and ai_ctrl.state == NPCController.AIState.PATROL,
		"Close NPC cannot detect through solid cover")
	_assert(ctrl.locked_target == null and not ctrl._lock_marker.visible, "Solid cover prevents auto-targeting and hides the lock marker")
	ctrl.auto_focus_enabled = false
	ctrl.auto_fire_enabled = false
	sight_wall.queue_free()
	await _step_physics(2)

	# Verify live projectiles reach a visible player.
	player.global_position = Vector3(-4.0, 0.0, 0.0)
	ai_enemy.global_position = Vector3(2.0, 0.0, 0.0)
	var player_hp_before := player.health_component.current_hp
	await _step_physics(8)
	_assert(ai_ctrl.state == NPCController.AIState.AIM and ai_enemy.weapon_component.can_fire(),
		"NPC acquires aim before its first shot")
	await _step_physics(85)
	_assert(ctrl.locked_target == null, "Disabling automatic targeting leaves nearby NPCs unlocked")
	arena.balance.enemy_drop_chance = 1.0
	arena.balance.enemy_loot.assign([EnergyType.Kind.DAMAGE])
	_assert(ai_ctrl.state in [NPCController.AIState.AIM, NPCController.AIState.ATTACK,
		NPCController.AIState.CHASE, NPCController.AIState.RETREAT, NPCController.AIState.SEARCH],
		"NPC stays engaged or searches the last known position after losing sight")
	_assert(player.health_component.current_hp < player_hp_before, "Enemy projectile hits and damages Player (not immortal)")
	# Auto-focus needs an unobstructed target regardless of the NPC's previous strafe.
	ai_ctrl.set_physics_process(false)
	ai_enemy.global_position = Vector3(2.0, 0.0, 0.0)
	ctrl.auto_focus_enabled = true
	ctrl.auto_fire_enabled = true
	var auto_shots := [0]
	player.weapon_component.fired.connect(func(_shot): auto_shots[0] += 1)
	for i in range(4):
		_aim_cursor(arena, ai_enemy.global_position)
		await physics_frame
	_assert(ctrl.locked_target == ai_enemy and ctrl._lock_marker.visible and auto_shots[0] == 1, "Aiming at a visible enemy shows the lock and fires without Space")
	ctrl.auto_focus_enabled = false
	ctrl.auto_fire_enabled = false
	await _step_physics(15)

	# Isolate the drop from automatic fire, nearby pickups and collection callbacks.
	ai_enemy.position = Vector3(9.0, 0.0, 4.0)
	var pickups_before_enemy := arena.pickups_root.get_child_count()
	ai_enemy.take_damage(9999.0, 0)
	_assert(arena.pickups_root.get_child_count() == pickups_before_enemy + 1, "Destroyed enemy drops EnergyPickup loot")
	await _step_physics(3)

	# Repeated volleys use automatic targeting with no shoot action.
	_assert(InputMap.action_get_events("shoot").size() == 1 and
		InputMap.action_get_events("shoot")[0] is InputEventKey,
		"Only a keyboard binding triggers continuous fire")
	var volley_target := arena.enemy_tanks[-1]
	var target_controller := volley_target.get_node("NPCController") as NPCController
	target_controller.set_physics_process(false)
	player.position = arena.grid_to_world(arena.get_map_data().player_spawn)
	ctrl.auto_focus_radius = 8.0
	volley_target.position = player.position + Vector3(6.0, 0.0, 0.0)
	volley_target.health_component.setup(10000.0)
	await _step_physics(12)
	var shot_events := [0]
	player.weapon_component.fired.connect(func(_shot): shot_events[0] += 1)
	var max_volley := [0]
	arena.entities_root.child_entered_tree.connect(func(node):
		if node is Projectile:
			max_volley[0] += 1
	)
	ctrl.auto_focus_enabled = true
	ctrl.auto_fire_enabled = true
	_aim_cursor(arena, player.global_position + Vector3.FORWARD * 6.0)
	await _step_physics(4)
	_assert(ctrl.locked_target == null and shot_events[0] == 0,
		"A nearby enemy outside the barrel direction does not trigger automatic fire")
	for i in range(8):
		_aim_cursor(arena, volley_target.global_position)
		await physics_frame
	_assert(shot_events[0] == 1 and max_volley[0] == 5, "Combined upgrades produce five shots and enforce cooldown")
	for i in range(28):
		_aim_cursor(arena, volley_target.global_position)
		await physics_frame
	_assert(shot_events[0] >= 3, "A visible enemy triggers repeated upgraded volleys")
	volley_target.position = Vector3(32.0, 0.0, 32.0)
	await _step_physics(4)
	var after_target_left: int = shot_events[0]
	await _step_physics(16)
	_assert(ctrl.locked_target == null and shot_events[0] == after_target_left,
		"Automatic fire stops when there are no targets nearby")

	var aim_direction := Vector3.FORWARD
	_aim_cursor(arena, player.global_position + aim_direction * 6.0)
	Input.action_press("shoot")
	await _step_physics(24)
	Input.action_release("shoot")
	_assert(shot_events[0] >= after_target_left + 2 and
		player.weapon_component.get_aim_direction().dot(aim_direction) > 0.99,
		"Holding Space fires repeatedly along the cursor direction without a target")
	var after_space: int = shot_events[0]
	await _step_physics(16)
	_assert(shot_events[0] == after_space, "Releasing Space stops fire when the barrel points into open ground")

	var auto_crate := Arena.CRATE_SCENE.instantiate() as DestructibleObstacle
	auto_crate.position = player.position + Vector3(0.0, 0.0, 2.0)
	arena.obstacles_root.add_child(auto_crate)
	_aim_cursor(arena, auto_crate.global_position)
	await _step_physics(40)
	_assert(not is_instance_valid(auto_crate), "Automatic fire opens nearby destructible cover")

	# 8. Pause & Resume
	main.toggle_pause()
	_assert(main.state == Main.MatchState.PAUSED and paused, "Pause freezes game tree and sets PAUSED state")
	main.toggle_pause()
	_assert(main.state == Main.MatchState.PLAYING and not paused, "Resume unfreezes game tree and restores PLAYING")

	# 9. Victory -> Restart -> Defeat
	for e in arena.enemy_tanks:
		if is_instance_valid(e) and e.is_alive():
			e.take_damage(99999.0, 0)
	await _step_physics(3)
	_assert(main.state == Main.MatchState.VICTORY and paused, "Victory stops gameplay and shows VICTORY")

	main.restart_match()
	await _step_physics(4)
	_assert(main.state == Main.MatchState.PLAYING and not paused, "Restart resumes PLAYING")
	_assert(main.arena.get_alive_enemy_count() == 5, "Restart respawns all 5 enemies")
	_assert(main.arena.player_tank.progression_component.rapid_fire_level == 0, "Restart resets all Energy progression")

	main.arena.player_tank.take_damage(9999.0, 1)
	await _step_physics(3)
	_assert(main.state == Main.MatchState.DEFEAT and paused, "Defeat stops gameplay and shows DEFEAT")

	main.restart_match()
	await _step_physics(4)
	_assert(main.state == Main.MatchState.PLAYING and main.arena.entities_root.get_child_count() == 6,
		"Second restart removes projectiles, audio, and effects")
	_assert(main.arena.pickups_root.get_child_count() == main.arena.get_map_data().pickup_spawns.size(),
		"Second restart restores authored pickups without loot from previous matches")

	await _test_swept_piercing(main.arena)
	_test_camera_aspects()
	await _test_npc_recovery(main.arena)
	await _test_concealment(main.arena)
	_test_cover_collision(main.arena)

	if _failures.is_empty():
		print("=== ALL TANK CHAOS P5 TESTS PASSED ===")
		quit(0)
	else:
		push_error("FAILED TESTS: %d" % _failures.size())
		quit(1)


func _test_swept_piercing(arena: Arena) -> void:
	var position := Vector3(-24.0, 0.0, 24.0)
	var targets: Array[DestructibleObstacle] = []
	for distance: float in [1.0, 2.0, 4.0]:
		var target := Arena.BRICK_SCENE.instantiate() as DestructibleObstacle
		arena.obstacles_root.add_child(target)
		target.position = position + Vector3.RIGHT * distance
		targets.append(target)
	var boundary := Arena.BOUNDARY_SCENE.instantiate() as StaticBody3D
	arena.obstacles_root.add_child(boundary)
	boundary.position = position + Vector3.RIGHT * 3.0

	await _step_physics(3)
	var projectile := WeaponComponent.PROJECTILE_SCENE.instantiate() as Projectile
	arena.entities_root.add_child(projectile)
	projectile.launch(position + Vector3.UP * 0.42, Vector3.RIGHT, 480.0, 10.0, 1.0, 0, RID(), 4)
	await _step_physics(3)
	_assert(targets[0].health_component.current_hp == targets[0].max_hp - 10.0
		and targets[1].health_component.current_hp == targets[1].max_hp - 10.0,
		"Swept piercing hits both consecutive obstacles once within one physics tick")
	_assert(not is_instance_valid(projectile) and targets[2].health_component.current_hp == targets[2].max_hp,
		"Indestructible cover stops piercing before the next target")

	# The muzzle can extend beyond a wall edge when the tank is pressed against cover.
	var clipped := WeaponComponent.PROJECTILE_SCENE.instantiate() as Projectile
	arena.entities_root.add_child(clipped)
	var muzzle_pos := position + Vector3(3.65, 0.42, 0.0)
	var turret_pos := position + Vector3(2.45, 0.42, 0.0)
	clipped.launch(muzzle_pos, Vector3.RIGHT, 480.0, 10.0, 1.0, 0, RID(), 4, turret_pos)
	await _step_physics(3)
	_assert(not is_instance_valid(clipped) and targets[2].health_component.current_hp == targets[2].max_hp,
		"Initial turret-to-muzzle sweep prevents shooting through adjacent indestructible cover")


func _test_camera_aspects() -> void:
	var viewport := SubViewport.new()
	root.add_child(viewport)
	var target := Node3D.new()
	viewport.add_child(target)
	var camera := GameCamera.new()
	viewport.add_child(camera)
	camera.make_current()
	camera.set_arena_bounds(Vector2(20.0, 20.0))
	camera.set_zoom(24.0)
	for dimensions: Vector2i in [Vector2i(1920, 540), Vector2i(900, 900)]:
		viewport.size = dimensions
		target.position = Vector3(19.0, 0.0, -19.0)
		camera.set_target(target)
		var view := camera.ground_view()
		var bounds := Rect2(-22.251, -22.251, 44.502, 44.502)
		_assert(bounds.encloses(view) and view.grow(-2.5).has_point(Vector2(19.0, -19.0)),
			"Camera clamps projection and retains edge target at %s" % dimensions)
	viewport.queue_free()


func _test_npc_recovery(arena: Arena) -> void:
	var enemy := arena.enemy_tanks[0]
	var controller := enemy.get_node("NPCController") as NPCController
	var origin := Vector3.ZERO
	enemy.position = origin
	enemy.velocity = Vector3.ZERO
	controller.set_patrol_points([origin + Vector3.RIGHT * 4.0])
	var barricades: Array[StaticBody3D] = []
	for direction: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
		var wall := Arena.BOUNDARY_SCENE.instantiate() as StaticBody3D
		arena.obstacles_root.add_child(wall)
		wall.position = origin + direction * 0.94
		barricades.append(wall)
	await _step_physics(85)
	_assert(controller.state == NPCController.AIState.REPOSITION and enemy.position.distance_to(origin) < 0.15,
		"Blocked NPC detects stalled movement and attempts repositioning")
	for wall in barricades:
		wall.queue_free()
	await _step_physics(90)
	_assert(enemy.position.distance_to(origin) > 1.0, "NPC resumes movement after an obstruction clears")


func _missing_scene_dependencies(directory: String) -> PackedStringArray:
	var missing := PackedStringArray()
	for folder in DirAccess.get_directories_at(directory):
		missing.append_array(_missing_scene_dependencies(directory.path_join(folder)))
	for file in DirAccess.get_files_at(directory):
		if file.get_extension() not in ["tscn", "tres"]:
			continue
		var path := directory.path_join(file)
		for dependency in ResourceLoader.get_dependencies(path):
			var segments := dependency.split("::")
			var resource_path := segments[-1] if segments.size() >= 3 else segments[0]
			if not ResourceLoader.exists(resource_path):
				missing.append(resource_path)
	return missing

func _terrain_is_connected(data: MapGenerator.MapData) -> bool:
	var visited := {data.player_spawn: true}
	var queue: Array[Vector2i] = [data.player_spawn]
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		for direction: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var adjacent := cell + direction
			if visited.has(adjacent) or MapGenerator.is_solid(data.get_cell(adjacent.x, adjacent.y)):
				continue
			visited[adjacent] = true
			queue.append(adjacent)
	var walkable := 0
	for kind in data.grid:
		if not MapGenerator.is_solid(kind):
			walkable += 1
	return walkable == visited.size()


func _terrain_groups_are_valid(data: MapGenerator.MapData) -> bool:
	if data.terrain_clusters.is_empty():
		return false
	var reserved := {data.player_spawn: true}
	for patrol in data.enemy_patrols:
		for cell in patrol:
			reserved[cell] = true
	for pickup in data.pickup_spawns:
		reserved[pickup["cell"]] = true
	for cluster: Array in data.terrain_clusters:
		if cluster.size() < 3 or cluster.size() > 8:
			return false
		for i in range(cluster.size()):
			var cell: Vector2i = cluster[i]
			if reserved.has(cell) or MapGenerator.terrain_at(data, cell) == MapGenerator.Terrain.ROAD:
				return false
			var touches_group := i == 0
			for j in range(i):
				if cell.distance_squared_to(cluster[j]) == 1:
					touches_group = true
			if not touches_group:
				return false
	return true


func _test_concealment(arena: Arena) -> void:
	var player := arena.player_tank
	var controller := player.get_node("PlayerController") as PlayerController
	var enemy := arena.enemy_tanks[0]
	var hunter := enemy.get_node("NPCController") as NPCController
	controller.set_physics_process(false)
	hunter.set_physics_process(false)
	var hideout := Vector2i(40, 39)
	var grid := arena.get_map_data()
	var previous := grid.get_cell(hideout.x, hideout.y)
	grid.set_cell(hideout.x, hideout.y, MapGenerator.CellType.DENSE_BUSH)
	player.position = arena.grid_to_world(hideout)
	enemy.position = player.position + Vector3.RIGHT * 6.0
	await _step_physics(3)
	_assert(arena.is_concealed(player) and not hunter._has_line_of_sight(player)
		and not arena._astar.is_point_solid(hideout), "Dense bush conceals at range while remaining traversable")
	enemy.position = player.position + Vector3.RIGHT * 3.0
	await _step_physics(3)
	_assert(hunter._has_line_of_sight(player), "NPC sees a concealed target at close range")
	enemy.position = player.position + Vector3.RIGHT * 6.0
	player.weapon_component.aim_turret_at(player.position + Vector3.BACK * 6.0, 0.0, true)
	player.weapon_component.fire()
	await _step_physics(3)
	_assert(not arena.is_concealed(player) and hunter._has_line_of_sight(player), "Firing temporarily reveals a tank in cover")
	await _step_physics(80)
	_assert(arena.is_concealed(player), "Concealment returns after the firing reveal expires")
	grid.set_cell(hideout.x, hideout.y, previous)

func _test_cover_collision(arena: Arena) -> void:
	var verified := {}
	var data := arena.get_map_data()
	for cluster: Array in data.terrain_clusters:
		for cell: Vector2i in cluster:
			var kind := data.get_cell(cell.x, cell.y)
			if kind not in [MapGenerator.CellType.TREE, MapGenerator.CellType.ROCK] or verified.has(kind):
				continue
			var center := arena.grid_to_world(cell) + Vector3.UP * 0.42
			var query := PhysicsRayQueryParameters3D.create(center + Vector3.LEFT * 0.49, center + Vector3.RIGHT * 0.49, 1)
			var hit := arena.get_world_3d().direct_space_state.intersect_ray(query)
			var collider := hit.get("collider") as StaticBody3D
			verified[kind] = is_instance_valid(collider) and collider.is_in_group("indestructible") and arena._astar.is_point_solid(cell)
	_assert(verified.get(MapGenerator.CellType.TREE, false), "Trees block shells and occupy solid navigation cells")
	_assert(verified.get(MapGenerator.CellType.ROCK, false), "Rock cover blocks shells and occupies solid navigation cells")
