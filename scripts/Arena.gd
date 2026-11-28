class_name Arena
extends Node3D

## Builds the tactical 1x1-grid battlefield, manages AStarGrid2D navigation, pickups, loot drops, and entities.

signal player_health_changed(current_hp: float, max_hp: float)
signal player_progression_changed
signal player_energy_collected(energy: EnergyType, summary: String)
signal player_shield_changed(active: bool, remaining: float)
signal enemies_remaining_changed(remaining: int, total: int)
signal player_died
signal all_enemies_defeated
signal navigation_updated
signal intro_completed

const TERRAIN_TEXTURES := [
	[preload("res://assets/textures/tex_meadow_grass.png")],
	[
		preload("res://assets/textures/tex_forest_floor_a.png"),
		preload("res://assets/textures/tex_forest_floor_b.png"),
		preload("res://assets/textures/tex_forest_floor_c.png"),
	],
	[
		preload("res://assets/textures/tex_rocky_ground_a.png"),
		preload("res://assets/textures/tex_rocky_ground_b.png"),
		preload("res://assets/textures/tex_rocky_ground_c.png"),
	],
	[
		preload("res://assets/textures/tex_packed_dirt_a.png"),
		preload("res://assets/textures/tex_packed_dirt_b.png"),
		preload("res://assets/textures/tex_packed_dirt_c.png"),
	],
]
const LOW_BUSH_TEXTURE := preload("res://assets/textures/tex_prop_bush_low.png")
const DENSE_BUSH_TEXTURE := preload("res://assets/textures/tex_prop_bush_dense.png")

const BOUNDARY_SCENE := preload("res://scenes/environment/BoundaryWall.tscn")
const BRICK_SCENE := preload("res://scenes/environment/BrickWall.tscn")
const CRATE_SCENE := preload("res://scenes/environment/WoodenCrate.tscn")
const ROCK_SCENES: Array[PackedScene] = [
	preload("res://scenes/environment/Rock.tscn"),
	preload("res://scenes/environment/RockAngular.tscn"),
	preload("res://scenes/environment/RockSlab.tscn"),
]
const TREE_SCENE := preload("res://scenes/environment/Tree.tscn")
const DENSE_BUSH_SCENE := preload("res://scenes/environment/DenseBush.tscn")
const BUSH_SCENE := preload("res://scenes/environment/Bush.tscn")
const PLAYER_SCENE := preload("res://scenes/tanks/PlayerTank.tscn")
const ENEMY_SCENE := preload("res://scenes/tanks/EnemyTank.tscn")
const PICKUP_SCENE := preload("res://scenes/combat/EnergyPickup.tscn")

@export_enum("40:40", "80:80", "100:100") var map_size: int = 80
@export var enemy_count: int = 5
@export var terrain_texture_preview := true
@export var map_seed: int = 20261127
@export var fortress_stats: TankStats = preload("res://resources/fortress_tank_stats.tres")
@export var balance: ArenaBalance = preload("res://resources/arena_balance.tres")

@onready var ground_root: Node3D = $Ground
@onready var obstacles_root: Node3D = $Obstacles
@onready var pickups_root: Node3D = $Pickups
@onready var entities_root: Node3D = $Entities
@onready var camera: GameCamera = $GameCamera

var intro_enabled := false
var _intro_enemy: BaseTank

var player_tank: BaseTank
var enemy_tanks: Array[BaseTank] = []
var total_enemies: int = 0
var _alive_enemies: int = 0
var _astar: AStarGrid2D
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _half_offset: float = 40.0
var _map_data: MapGenerator.MapData
var _foliage: Dictionary = {}
var _concealment_label: Label3D
var _decoration_rng := RandomNumberGenerator.new()


func _ready() -> void:
	build_arena()


func build_arena(override_size: int = -1, override_enemies: int = -1, override_seed: int = -1) -> void:
	if override_size > 0:
		map_size = override_size
	if override_enemies >= 0:
		enemy_count = override_enemies
	if override_seed >= 0:
		map_seed = override_seed
	_rng.seed = map_seed
	_decoration_rng.seed = map_seed
	_foliage.clear()

	_clear_children(ground_root)
	_clear_children(obstacles_root)
	_clear_children(pickups_root)
	_clear_children(entities_root)
	enemy_tanks.clear()
	player_tank = null

	_intro_enemy = null
	var data := MapGenerator.generate(map_size, enemy_count, map_seed, intro_enabled and enemy_count > 0)
	_map_data = data
	map_size = data.size
	_half_offset = float(data.size) * 0.5 - 0.5

	_setup_astar(data)
	_build_ground_multimeshes(data)
	_build_obstacles(data)
	_spawn_initial_pickups(data)
	_spawn_player(grid_to_world(data.player_spawn))

	total_enemies = data.enemy_spawns.size()
	if intro_enabled and total_enemies > 0:
		_intro_enemy = _spawn_patrol(0)
		var controller := _intro_enemy.get_node("NPCController") as NPCController
		controller.enable_intro_warning()
		(player_tank.get_node("PlayerController") as PlayerController).intro_focus_limit = 5.0
	else:
		for i in range(total_enemies):
			_spawn_patrol(i)
	_alive_enemies = total_enemies
	enemies_remaining_changed.emit(_alive_enemies, total_enemies)

	if camera != null:
		camera.set_arena_bounds(Vector2(float(data.size) * 0.5, float(data.size) * 0.5))
		if player_tank != null:
			camera.set_target(player_tank)

	if player_tank != null:
		player_health_changed.emit(player_tank.health_component.current_hp, player_tank.health_component.max_hp)
		player_progression_changed.emit()


func _clear_children(node: Node) -> void:
	if node == null:
		return
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


func grid_to_world(cell: Vector2i) -> Vector3:
	return Vector3(float(cell.x) - _half_offset, 0.0, float(cell.y) - _half_offset)


func world_to_grid(pos: Vector3) -> Vector2i:
	var gx := clampi(int(roundf(pos.x + _half_offset)), 0, map_size - 1)
	var gz := clampi(int(roundf(pos.z + _half_offset)), 0, map_size - 1)
	return Vector2i(gx, gz)


func _setup_astar(data: MapGenerator.MapData) -> void:
	_astar = AStarGrid2D.new()
	_astar.region = Rect2i(0, 0, data.size, data.size)
	_astar.cell_size = Vector2(1.0, 1.0)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.update()

	for z in range(data.size):
		for x in range(data.size):
			var c := data.get_cell(x, z)
			if MapGenerator.is_solid(c):
				_astar.set_point_solid(Vector2i(x, z), true)


func find_path(from_world: Vector3, to_world: Vector3) -> Array[Vector3]:
	if _astar == null:
		return []
	var start_cell := world_to_grid(from_world)
	var end_cell := world_to_grid(to_world)
	if _astar.is_point_solid(start_cell):
		return []
	var id_path := _astar.get_id_path(start_cell, end_cell)
	var out: Array[Vector3] = []
	for cell in id_path:
		out.append(grid_to_world(cell))
	return out


func is_cell_reachable(from_cell: Vector2i, to_cell: Vector2i) -> bool:
	if _astar == null:
		return false
	return not _astar.get_id_path(from_cell, to_cell).is_empty()


func _build_ground_multimeshes(data: MapGenerator.MapData) -> void:
	var batches: Array[Array] = [[], [], [], []]
	var preview_batches: Array[Array] = []
	for textures: Array in TERRAIN_TEXTURES:
		var variants: Array[Array] = []
		for texture in textures:
			var variant_cells: Array[Vector3] = []
			variants.append(variant_cells)
		preview_batches.append(variants)
	var seeded_offset := Vector2i(map_seed, -map_seed)
	for z in range(data.size):
		for x in range(data.size):
			var cell := Vector2i(x, z)
			var terrain := MapGenerator.terrain_at(data, cell)
			if terrain_texture_preview and not MapGenerator.is_solid(data.get_cell(x, z)):
				var variant := posmod(hash(cell + seeded_offset), TERRAIN_TEXTURES[terrain].size())
				preview_batches[terrain][variant].append(grid_to_world(cell))
			else:
				batches[terrain].append(grid_to_world(cell))
	var colors := [Color(0.20, 0.36, 0.24), Color(0.15, 0.29, 0.19),
		Color(0.30, 0.32, 0.28), Color(0.48, 0.37, 0.23)]
	var texture_tints := [Color(0.78, 0.78, 0.76), Color(0.70, 0.74, 0.71),
		Color(0.76, 0.76, 0.76), Color(0.68, 0.65, 0.62)]
	for i in range(colors.size()):
		var cells: Array[Vector3] = []
		cells.assign(batches[i])
		var name_prefix: String = ["Grass", "Forest", "Rocky", "Road"][i]
		_add_ground_batch(name_prefix, cells, colors[i])
		for variant in range(preview_batches[i].size()):
			_add_ground_batch(name_prefix + "Tile%d" % variant, preview_batches[i][variant],
				texture_tints[i], TERRAIN_TEXTURES[i][variant])

	# A visible verge gives the camera space to show tanks against the wall.
	var verge := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * (map_size + 8.0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.20, 0.25, 0.22)
	plane.material = material
	verge.mesh = plane
	verge.position.y = -0.12
	ground_root.add_child(verge)


func _add_ground_batch(batch_name: String, positions: Array[Vector3], color: Color, texture: Texture2D = null) -> void:
	if positions.is_empty():
		return
	var mm_inst := MultiMeshInstance3D.new()
	mm_inst.name = batch_name
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	var cell_y := -0.05
	if texture != null:
		var tile := PlaneMesh.new()
		tile.size = Vector2.ONE
		mat.albedo_texture = texture
		tile.material = mat
		mm.mesh = tile
		cell_y = 0.0
	else:
		var box := BoxMesh.new()
		box.size = Vector3(1.0, 0.1, 1.0)
		box.material = mat
		mm.mesh = box
	mm.instance_count = positions.size()
	for i in range(positions.size()):
		var p := positions[i]
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(p.x, cell_y, p.z)))
	mm_inst.multimesh = mm
	ground_root.add_child(mm_inst)


func _build_obstacles(data: MapGenerator.MapData) -> void:
	for z in range(data.size):
		for x in range(data.size):
			var cell := Vector2i(x, z)
			var pos := grid_to_world(cell)
			match data.get_cell(x, z):
				MapGenerator.CellType.BOUNDARY:
					_spawn_static_obs(BOUNDARY_SCENE, pos)
				MapGenerator.CellType.ROCK:
					_spawn_terrain(ROCK_SCENES[_decoration_rng.randi_range(0, ROCK_SCENES.size() - 1)], pos, false, true)
				MapGenerator.CellType.TREE:
					_spawn_terrain(TREE_SCENE, pos, true, false)
				MapGenerator.CellType.DENSE_BUSH:
					_spawn_terrain(DENSE_BUSH_SCENE, pos, true, false)
				MapGenerator.CellType.BUSH:
					_spawn_terrain(BUSH_SCENE, pos, false, false)
				MapGenerator.CellType.BRICK:
					_spawn_destructible(BRICK_SCENE, pos, cell)
				MapGenerator.CellType.CRATE:
					_spawn_destructible(CRATE_SCENE, pos, cell)


func _spawn_static_obs(scene: PackedScene, pos: Vector3) -> void:
	var node := scene.instantiate()
	node.position = pos
	obstacles_root.add_child(node)


func _spawn_terrain(scene: PackedScene, pos: Vector3, tall: bool, rock: bool) -> void:
	var node := scene.instantiate() as Node3D
	node.position = pos
	obstacles_root.add_child(node)
	var angle := _decoration_rng.randf_range(0.0, TAU)
	var foliage_material := StandardMaterial3D.new()
	var green := Color(0.18, 0.41, 0.15) if tall else Color(0.35, 0.53, 0.15)
	if scene == TREE_SCENE:
		green = Color(0.26, 0.46, 0.17)
	var tint_variation := _decoration_rng.randf_range(0.0, 0.1)
	foliage_material.albedo_color = green.lightened(tint_variation)
	if scene == BUSH_SCENE or scene == DENSE_BUSH_SCENE:
		foliage_material.albedo_texture = LOW_BUSH_TEXTURE if scene == BUSH_SCENE else DENSE_BUSH_TEXTURE
		foliage_material.albedo_color = Color(0.77, 0.82, 0.69).lightened(tint_variation)
		foliage_material.uv1_triplanar = true
	var faded_material: StandardMaterial3D
	if tall:
		faded_material = foliage_material.duplicate()
		faded_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		faded_material.albedo_color.a = 0.32
	for child in node.get_children():
		var mesh := child as MeshInstance3D
		if mesh == null or mesh.name == &"Trunk":
			continue
		mesh.position = mesh.position.rotated(Vector3.UP, angle)
		mesh.rotation.y = angle + _decoration_rng.randf_range(-0.4, 0.4)
		var scale_x := _decoration_rng.randf_range(0.84, 1.05)
		var scale_z := _decoration_rng.randf_range(0.83, 1.04)
		var height := _decoration_rng.randf_range(0.80, 1.14)
		mesh.scale *= Vector3(scale_x, height, scale_z)
		if scene == BUSH_SCENE or scene == DENSE_BUSH_SCENE:
			mesh.position.y *= height
		if not rock:
			mesh.material_override = foliage_material
		if tall:
			_foliage[mesh] = [foliage_material, faded_material]


func is_concealed(tank: BaseTank) -> bool:
	if tank == null or tank.concealment_reveal_time > 0.0 or _map_data == null:
		return false
	var cell := world_to_grid(tank.global_position)
	return _map_data.get_cell(cell.x, cell.y) == MapGenerator.CellType.DENSE_BUSH


func _process(_delta: float) -> void:
	if is_instance_valid(_concealment_label):
		_concealment_label.visible = is_concealed(player_tank)
	var tanks: Array[BaseTank] = []
	for enemy in enemy_tanks:
		if is_instance_valid(enemy) and enemy.is_alive():
			tanks.append(enemy)
	if is_instance_valid(player_tank):
		tanks.append(player_tank)
	for mesh: MeshInstance3D in _foliage:
		if not camera.is_position_in_frustum(mesh.global_position):
			continue
		var near := false
		for tank: BaseTank in tanks:
			if tank.global_position.distance_squared_to(mesh.global_position) < 2.35:
				near = true
				break
		var material: StandardMaterial3D = _foliage[mesh][1 if near else 0]
		if mesh.material_override != material:
			mesh.material_override = material


func _spawn_destructible(scene: PackedScene, pos: Vector3, cell: Vector2i) -> void:
	var obs := scene.instantiate() as DestructibleObstacle
	obs.position = pos
	obs.grid_cell = cell
	obs.destroyed.connect(_on_obstacle_destroyed)
	obstacles_root.add_child(obs)


func _on_obstacle_destroyed(obs: DestructibleObstacle) -> void:
	if _astar != null and _astar.is_in_bounds(obs.grid_cell.x, obs.grid_cell.y):
		_astar.set_point_solid(obs.grid_cell, false)
		_map_data.set_cell(obs.grid_cell.x, obs.grid_cell.y, MapGenerator.CellType.DIRT)
		navigation_updated.emit()
	if obs.drop_loot:
		_drop_loot(obs.global_position, balance.crate_drop_chance, balance.crate_loot)


func _spawn_initial_pickups(data: MapGenerator.MapData) -> void:
	for spec in data.pickup_spawns:
		spawn_pickup(grid_to_world(spec["cell"]), spec["kind"])


func spawn_pickup(pos: Vector3, kind: EnergyType.Kind) -> EnergyPickup:
	var pickup := PICKUP_SCENE.instantiate() as EnergyPickup
	pickup.position = Vector3(pos.x, 0.0, pos.z)
	pickup.setup(EnergyCatalog.create(kind))
	pickups_root.add_child(pickup)
	return pickup


func _spawn_player(pos: Vector3) -> void:
	player_tank = PLAYER_SCENE.instantiate() as BaseTank
	player_tank.position = pos
	entities_root.add_child(player_tank)
	var listener := AudioListener3D.new()
	player_tank.add_child(listener)
	listener.position.y = 1.0
	listener.make_current()
	_concealment_label = Label3D.new()
	_concealment_label.text = "Concealed"
	_concealment_label.font_size = 24
	_concealment_label.pixel_size = 0.013
	_concealment_label.position = Vector3(0.0, 0.80, 0.76)
	_concealment_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_concealment_label.visible = false
	player_tank.add_child(_concealment_label)
	player_tank.health_component.health_changed.connect(
		func(cur: float, mx: float): player_health_changed.emit(cur, mx)
	)
	player_tank.progression_component.progression_changed.connect(
		func(): player_progression_changed.emit()
	)
	player_tank.progression_component.energy_collected.connect(
		func(e: EnergyType, summary: String): player_energy_collected.emit(e, summary)
	)
	player_tank.progression_component.shield_changed.connect(
		func(active: bool, rem: float): player_shield_changed.emit(active, rem)
	)
	player_tank.died.connect(_on_player_died)


func _spawn_patrol(index: int) -> BaseTank:
	var patrol_world: Array[Vector3] = []
	for cell in _map_data.enemy_patrols[index]:
		patrol_world.append(grid_to_world(cell))
	return _spawn_enemy(grid_to_world(_map_data.enemy_spawns[index]), patrol_world,
		index == MapGenerator.FORTRESS_PATROL_INDEX)


func _spawn_enemy(pos: Vector3, patrol_points: Array[Vector3], fortress: bool) -> BaseTank:
	var enemy := ENEMY_SCENE.instantiate() as BaseTank
	if fortress and fortress_stats != null:
		enemy.stats = fortress_stats
		enemy.team_color = Color(0.75, 0.25, 0.12)
	enemy.position = pos
	entities_root.add_child(enemy)
	var ctrl := enemy.get_node_or_null("NPCController") as NPCController
	if ctrl != null:
		ctrl.set_arena(self)
		ctrl.set_patrol_points(patrol_points)
	enemy_tanks.append(enemy)
	enemy.died.connect(_on_enemy_died)
	return enemy


func get_map_data() -> MapGenerator.MapData:
	return _map_data


func get_alive_enemy_count() -> int:
	return _alive_enemies


func _on_player_died(_tank: BaseTank) -> void:
	player_died.emit()


func _on_enemy_died(tank: BaseTank) -> void:
	if tank == _intro_enemy:
		_intro_enemy = null
		_open_arena.call_deferred(_map_data)
	_alive_enemies = maxi(0, _alive_enemies - 1)
	enemies_remaining_changed.emit(_alive_enemies, total_enemies)
	if is_instance_valid(tank):
		_drop_loot(tank.global_position, balance.enemy_drop_chance, balance.enemy_loot)
	if _alive_enemies == 0:
		all_enemies_defeated.emit()


func _open_arena(data: MapGenerator.MapData) -> void:
	if data != _map_data or not is_inside_tree():
		return
	for i in range(1, total_enemies):
		_spawn_patrol(i)
	(player_tank.get_node("PlayerController") as PlayerController).intro_focus_limit = INF
	intro_completed.emit()


func _drop_loot(origin: Vector3, chance: float, loot: Array[EnergyType.Kind]) -> void:
	if loot.is_empty() or _rng.randf() >= chance:
		return
	var center := world_to_grid(origin)
	for offset: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var cell := center + offset
		if not _astar.is_in_bounds(cell.x, cell.y) or _astar.is_point_solid(cell):
			continue
		if not is_cell_reachable(_map_data.player_spawn, cell):
			continue
		var pos := grid_to_world(cell)
		var occupied := false
		for pickup: Node3D in pickups_root.get_children():
			if not pickup.is_queued_for_deletion() and pickup.position.distance_squared_to(pos) < 1.44:
				occupied = true
				break
		if not occupied:
			spawn_pickup(pos, loot[_rng.randi_range(0, loot.size() - 1)])
			return
