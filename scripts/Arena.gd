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
const ROAD_EDGE_MASKS: Array[Texture2D] = [
	preload("res://assets/textures/mask_edge_straight.png"),
	preload("res://assets/textures/mask_edge_wavy.png"),
	preload("res://assets/textures/mask_edge_broken.png"),
	preload("res://assets/textures/mask_grass_intrusion_small.png"),
	preload("res://assets/textures/mask_grass_intrusion_cluster.png"),
	preload("res://assets/textures/mask_dirt_intrusion.png"),
]
const LOW_BUSH_TEXTURE := preload("res://assets/textures/tex_prop_bush_low_detail.png")
const DENSE_BUSH_TEXTURE := preload("res://assets/textures/tex_prop_bush_dense_detail.png")
const TREE_NEEDLE_TEXTURE := preload("res://assets/textures/tex_p8_green_frontier_needle_clusters.png")
const SWAMP_BARK_TEXTURE := preload("res://assets/textures/tex_p8_toxic_swamp_roots_and_bark.png")
const SWAMP_REEDS_TEXTURE := preload("res://assets/textures/tex_p8_toxic_swamp_reeds_surface.png")

const BIOME_STONE := preload("res://assets/textures/tex_rocky_ground_a.png")
const BIOME_SAND := preload("res://assets/textures/tex_supply_dirt.png")
const BIOME_PAVING := preload("res://assets/textures/tex_fortress_paving.png")
const BIOME_MUD := preload("res://assets/textures/tex_bare_earth.png")
const BIOME_SURFACE := preload("res://scripts/Arena/BiomeSurface.gdshader")
const TEX_DESERT_MINE_FACE := preload("res://assets/textures/tex_p8_desert_outpost_mine_face.png")
const TEX_CITY_PLASTER := preload("res://assets/textures/tex_p8_abandoned_city_facade_plaster.png")
const TEX_CITY_MASONRY := preload("res://assets/textures/tex_p8_abandoned_city_facade_masonry.png")
const TEX_CITY_BREACH := preload("res://assets/textures/tex_p8_abandoned_city_breach_panel.png")
const P8_BIOME_TEXTURES := {
	0: {
		"cover": preload("res://assets/textures/tex_p8_green_frontier_mossy_slate_top.png"),
		"boundary": preload("res://assets/textures/tex_p8_green_frontier_mossy_boundary_stone.png"),
	},
	1: {
		"grass": preload("res://assets/textures/tex_p8_desert_outpost_compact_sand.png"),
		"forest": preload("res://assets/textures/tex_p8_desert_outpost_canyon_rubble.png"),
		"road": preload("res://assets/textures/tex_p8_desert_outpost_outpost_paving.png"),
		"hazard": preload("res://assets/textures/tex_p8_desert_outpost_dune_ripples.png"),
		"cover": preload("res://assets/textures/tex_p8_desert_outpost_sandstone_top.png"),
		"boundary": preload("res://assets/textures/tex_p8_desert_outpost_sandstone_strata.png"),
	},
	2: {
		"grass": preload("res://assets/textures/tex_p8_frozen_industrial_trim_frozen_powder_snow.png"),
		"forest": preload("res://assets/textures/tex_p8_frozen_valley_snow_gravel.png"),
		"road": preload("res://assets/textures/tex_p8_frozen_industrial_trim_frozen_compacted_lane.png"),
		"hazard": preload("res://assets/textures/tex_p8_frozen_industrial_trim_frozen_ice_surface.png"),
		"cover": preload("res://assets/textures/tex_p8_frozen_valley_switchback_rock.png"),
		"boundary": preload("res://assets/textures/tex_p8_frozen_industrial_trim_frozen_rock_edge_trim.png"),
	},
	3: {
		"grass": preload("res://assets/textures/tex_p8_frozen_industrial_trim_industrial_concrete.png"),
		"forest": preload("res://assets/textures/tex_p8_industrial_zone_drain_grate.png"),
		"road": preload("res://assets/textures/tex_p8_frozen_industrial_trim_industrial_service_lane.png"),
		"hazard": preload("res://assets/textures/tex_p8_industrial_zone_conveyor_tread.png"),
		"cover": preload("res://assets/textures/tex_p8_frozen_industrial_trim_industrial_machine_trim.png"),
		"boundary": preload("res://assets/textures/tex_p8_frozen_industrial_trim_industrial_beam_joints.png"),
	},
	4: {
		"grass": preload("res://assets/textures/tex_p8_volcanic_wasteland_basalt_ground.png"),
		"forest": preload("res://assets/textures/tex_p8_volcanic_wasteland_black_gravel.png"),
		"road": preload("res://assets/textures/tex_p8_volcanic_wasteland_arena_paving.png"),
		"hazard": preload("res://assets/textures/tex_p8_volcanic_wasteland_lava_albedo.png"),
		"cover": preload("res://assets/textures/tex_p8_volcanic_wasteland_basalt_top.png"),
		"boundary": preload("res://assets/textures/tex_p8_volcanic_wasteland_basalt_side.png"),
	},
	5: {
		"grass": preload("res://assets/textures/tex_p8_abandoned_city_sidewalk_concrete.png"),
		"forest": preload("res://assets/textures/tex_p8_abandoned_city_roof_gravel.png"),
		"road": preload("res://assets/textures/tex_p8_abandoned_city_road_asphalt.png"),
		"hazard": preload("res://assets/textures/tex_p8_abandoned_city_roundabout_stone.png"),
		"cover": preload("res://assets/textures/tex_p8_abandoned_city_facade_cut_concrete.png"),
		"boundary": preload("res://assets/textures/tex_p8_abandoned_city_facade_cut_concrete.png"),
	},
	6: {
		"grass": preload("res://assets/textures/tex_p8_toxic_swamp_dry_bank.png"),
		"forest": preload("res://assets/textures/tex_p8_toxic_swamp_slow_mud.png"),
		"road": preload("res://assets/textures/tex_p8_toxic_swamp_wet_shore.png"),
		"hazard": preload("res://assets/textures/tex_p8_toxic_swamp_toxic_pool.png"),
		"cover": preload("res://assets/textures/tex_p8_toxic_swamp_swamp_stone.png"),
		"boundary": preload("res://assets/textures/tex_p8_toxic_swamp_swamp_stone.png"),
	},
	7: {
		"grass": preload("res://assets/textures/tex_p8_iron_fortress_approach_paving.png"),
		"forest": preload("res://assets/textures/tex_p8_iron_fortress_service_bulkhead.png"),
		"road": preload("res://assets/textures/tex_p8_iron_fortress_yard_paving.png"),
		"hazard": preload("res://assets/textures/tex_p8_iron_fortress_gate_safety.png"),
		"cover": preload("res://assets/textures/tex_p8_iron_fortress_rampart_shell.png"),
		"boundary": preload("res://assets/textures/tex_p8_iron_fortress_rampart_shell.png"),
	},
}

const DRUM_SCENE := preload("res://scenes/environment/ExplosiveDrum.tscn")
const GATE_SCENE := preload("res://scenes/environment/FortressGate.tscn")
const CITY_FACADE_SCENE := preload("res://scenes/environment/CityFacade.tscn")
const CITY_FACADE_MESHES := preload("res://scripts/environment/CityFacade.gd")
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
const BIOMES := preload("res://scripts/Arena/BiomeLayouts.gd")
const BIOME_DRESSING := preload("res://scripts/Arena/BiomeDressing.gd")

var layout_id := 0
var player_loadout: Dictionary = {}
var _hazard_tick := 0.0
var _biome_cover_material: StandardMaterial3D
var _city_facade_meshes: Array[ArrayMesh] = []
var _mine_timers: Dictionary = {}
var _mine_markers: Dictionary = {}
var _arena_generation := 0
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
	var data: MapGenerator.MapData
	if layout_id == 0:
		data = MapGenerator.generate(map_size, enemy_count, map_seed, intro_enabled and enemy_count > 0)
	else:
		data = BIOMES.generate(layout_id, map_size, enemy_count, map_seed)
	_arena_generation += 1
	_mine_timers.clear()
	_mine_markers.clear()
	_hazard_tick = 0.0
	_map_data = data
	map_size = data.size
	_half_offset = float(data.size) * 0.5 - 0.5

	_biome_cover_material = null
	_city_facade_meshes.clear()
	if layout_id == 5:
		_city_facade_meshes = CITY_FACADE_MESHES.build_variants()
	if layout_id > 0:
		var cover_tints := {
			1: Color(0.84, 0.80, 0.74),
			2: Color(0.46, 0.55, 0.68),
			3: Color(0.44, 0.50, 0.58),
			4: Color(0.36, 0.32, 0.38),
			5: Color(0.56, 0.58, 0.62),
			6: Color(0.44, 0.48, 0.44),
			7: Color(0.48, 0.54, 0.64),
		}
		_biome_cover_material = StandardMaterial3D.new()
		_biome_cover_material.albedo_color = cover_tints.get(layout_id, Color(0.84, 0.84, 0.84))
		_biome_cover_material.albedo_texture = P8_BIOME_TEXTURES[layout_id]["cover"]
		_biome_cover_material.uv1_triplanar = true
		_biome_cover_material.roughness = 0.82
	_apply_biome_lighting(layout_id)
	_setup_astar(data)
	_build_ground_multimeshes(data)
	_build_obstacles(data)
	BIOME_DRESSING.build(ground_root, data, layout_id, map_seed)
	if layout_id == 1:
		_add_sand_gusts(data)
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


func terrain_for(tank: BaseTank) -> int:
	var cell := world_to_grid(tank.global_position)
	return _map_data.get_cell(cell.x, cell.y)


func _physics_process(delta: float) -> void:
	if layout_id == 0:
		return
	_hazard_tick += delta
	var damage_tick := _hazard_tick >= 0.25
	if damage_tick:
		_hazard_tick -= 0.25
	var tanks := enemy_tanks.duplicate()
	tanks.append(player_tank)
	for tank in tanks:
		if not is_instance_valid(tank) or not tank.is_alive():
			continue
		var cell := world_to_grid(tank.global_position)
		var kind := _map_data.get_cell(cell.x, cell.y)
		if kind == MapGenerator.CellType.HAZARD and layout_id in [4, 6] and damage_tick:
			tank.take_damage(5.0 if layout_id == 4 else 3.0)
		elif kind == MapGenerator.CellType.MINE and not _mine_timers.has(cell):
			_mine_timers[cell] = 0.65
			CombatFeedback.flash_ground(ground_root, grid_to_world(cell), 1.35, 0.65)
	for cell: Vector2i in _mine_timers.keys():
		_mine_timers[cell] -= delta
		if _mine_timers[cell] <= 0.0:
			_mine_timers.erase(cell)
			_mine_markers[cell].queue_free()
			_mine_markers.erase(cell)
			_map_data.set_cell(cell.x, cell.y, MapGenerator.CellType.GRASS)
			_astar.set_point_weight_scale(cell, 1.0)
			navigation_updated.emit()
			_blast(grid_to_world(cell), 1.35, 28.0)


func _blast(center: Vector3, radius: float, damage: float) -> void:
	CombatFeedback.burst(ground_root, center, Color("#f4ac48"), 10)
	var tanks := enemy_tanks.duplicate()
	tanks.append(player_tank)
	for tank in tanks:
		if is_instance_valid(tank) and tank.is_alive() and tank.global_position.distance_to(center) < radius:
			tank.take_damage(damage)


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
			elif layout_id > 0 and (c == MapGenerator.CellType.MINE or (c == MapGenerator.CellType.HAZARD and layout_id in [4, 6])):
				_astar.set_point_weight_scale(Vector2i(x, z), 7.0)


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


func _apply_biome_lighting(biome_id: int) -> void:
	var sun := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	var world_env := get_node_or_null("WorldEnvironment") as WorldEnvironment
	var env := world_env.environment if world_env != null else null
	if sun == null or env == null:
		return

	# Preset table: [sun_color, sun_energy, ambient_color, ambient_energy, exposure, contrast, saturation]
	var presets := {
		0: [Color(1.0, 0.98, 0.92), 1.06, Color(0.90, 0.95, 1.0), 0.36, 1.0, 1.08, 1.14],
		1: [Color(1.0, 0.93, 0.82), 1.08, Color(0.98, 0.90, 0.78), 0.34, 1.0, 1.08, 1.12],
		2: [Color(0.88, 0.94, 1.0), 0.82, Color(0.74, 0.84, 0.98), 0.34, 0.94, 1.10, 1.12],
		3: [Color(0.90, 0.94, 1.0), 0.96, Color(0.68, 0.78, 0.92), 0.30, 1.02, 1.12, 1.08],
		4: [Color(1.0, 0.82, 0.68), 0.94, Color(0.82, 0.56, 0.48), 0.28, 1.02, 1.14, 1.16],
		5: [Color(0.98, 0.96, 0.92), 1.02, Color(0.84, 0.88, 0.94), 0.34, 1.0, 1.08, 1.06],
		6: [Color(0.92, 0.98, 0.84), 0.94, Color(0.68, 0.82, 0.66), 0.30, 1.0, 1.12, 1.16],
		7: [Color(0.94, 0.95, 1.0), 0.98, Color(0.70, 0.76, 0.88), 0.30, 1.02, 1.10, 1.10],
	}
	var p: Array = presets.get(biome_id, presets[0])
	sun.light_color = p[0]
	sun.light_energy = p[1]
	sun.shadow_blur = 0.85
	env.ambient_light_color = p[2]
	env.ambient_light_energy = p[3]
	env.tonemap_exposure = p[4]
	env.adjustment_enabled = true
	env.adjustment_contrast = p[5]
	env.adjustment_saturation = p[6]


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
			if layout_id > 0:
				var kind := data.get_cell(x, z)
				terrain = MapGenerator.Terrain.GRASS
				match kind:
					MapGenerator.CellType.DIRT, MapGenerator.CellType.BRIDGE:
						terrain = MapGenerator.Terrain.ROAD
					MapGenerator.CellType.MUD: terrain = MapGenerator.Terrain.FOREST
					MapGenerator.CellType.HAZARD, MapGenerator.CellType.CONVEYOR:
						terrain = MapGenerator.Terrain.ROCKY
				if layout_id == 2 and kind == MapGenerator.CellType.GRASS:
					for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
						var edge := cell + step
						if data.get_cell(edge.x, edge.y) == MapGenerator.CellType.HAZARD:
							terrain = MapGenerator.Terrain.FOREST
							break
				batches[terrain].append(grid_to_world(cell))
				continue
			if terrain_texture_preview and not MapGenerator.is_solid(data.get_cell(x, z)):
				var variant := posmod(hash(cell + seeded_offset), TERRAIN_TEXTURES[terrain].size())
				preview_batches[terrain][variant].append(grid_to_world(cell))
			else:
				batches[terrain].append(grid_to_world(cell))
	var colors := [Color(0.20, 0.36, 0.24), Color(0.15, 0.29, 0.19),
		Color(0.30, 0.32, 0.28), Color(0.48, 0.37, 0.23)]
	if layout_id > 0:
		colors = BIOMES.PALETTES[layout_id]
	var texture_tints: Array[Color] = [Color(0.78, 0.78, 0.76), Color(0.70, 0.74, 0.71),
		Color(0.76, 0.76, 0.76), Color(0.68, 0.65, 0.62)]
	for i in range(colors.size()):
		var cells: Array[Vector3] = []
		cells.assign(batches[i])
		var name_prefix: String = ["Grass", "Forest", "Rocky", "Road"][i]
		var surface: Texture2D
		var tint: Color = colors[i]
		var terrain_material: ShaderMaterial
		if layout_id > 0:
			var p8_tex: Dictionary = P8_BIOME_TEXTURES[layout_id]
			var tex_keys := ["grass", "forest", "hazard", "road"]
			surface = p8_tex[tex_keys[i]]
			tint = Color(0.92, 0.92, 0.92)
			if layout_id == 2:
				var snow_tints := [Color(0.92, 0.95, 1.0), Color(0.86, 0.90, 0.96), Color(0.94, 0.98, 1.0), Color(0.96, 0.98, 1.0)]
				tint = snow_tints[i]
			elif layout_id == 3:
				var industrial_tints := [Color(0.92, 0.94, 0.98), Color(0.86, 0.90, 0.94), Color(0.88, 0.90, 0.94), Color(0.96, 0.98, 1.0)]
				tint = industrial_tints[i]
			elif layout_id == 6 and i == MapGenerator.Terrain.ROCKY:
				tint = Color(0.78, 0.88, 0.72)
			terrain_material = ShaderMaterial.new()
			terrain_material.shader = BIOME_SURFACE
			terrain_material.set_shader_parameter("biome", layout_id)
			terrain_material.set_shader_parameter("use_surface_tex", true)
			terrain_material.set_shader_parameter("surface_tex", surface)
			terrain_material.set_shader_parameter("tex_scale", 0.75 if layout_id == 3 and i == MapGenerator.Terrain.ROCKY else 0.55)
			terrain_material.set_shader_parameter("tint_color", Vector3(tint.r, tint.g, tint.b))
			if layout_id == 2 and i != MapGenerator.Terrain.ROCKY:
				terrain_material.set_shader_parameter("snow_surface", i)
		_add_ground_batch(name_prefix, cells, tint, surface, terrain_material)
		for variant in range(preview_batches[i].size()):
			_add_ground_batch(name_prefix + "Tile%d" % variant, preview_batches[i][variant],
				texture_tints[i], TERRAIN_TEXTURES[i][variant])

	if terrain_texture_preview and layout_id == 0:
		_add_road_fringes(data, texture_tints)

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


func _add_road_fringes(data: MapGenerator.MapData, tints: Array[Color]) -> void:
	var forest := Vector2(MapGenerator.FOREST_CENTER) * data.size / 80.0
	var clearing := Vector2(39, 37) * data.size / 80.0
	var radius := data.size * 0.18
	var masks: Array[Image] = []
	for texture in ROAD_EDGE_MASKS:
		var mask := texture.get_image()
		if mask.is_compressed():
			mask.decompress()
		masks.append(mask)
	for terrain: int in [MapGenerator.Terrain.GRASS, MapGenerator.Terrain.FOREST]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var has_edges := false
		for z in range(1, data.size - 1):
			for x in range(1, data.size - 1):
				var cell := Vector2i(x, z)
				if data.get_cell(x, z) != MapGenerator.CellType.DIRT:
					continue
				var point := Vector2(cell)
				if minf(point.distance_to(forest), point.distance_to(clearing)) > radius:
					continue
				var origin := grid_to_world(cell) + Vector3.UP * 0.006
				for direction: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					var adjacent := cell + direction
					if data.get_cell(adjacent.x, adjacent.y) != MapGenerator.CellType.GRASS or MapGenerator.terrain_at(data, adjacent) != terrain:
						continue
					has_edges = true
					var outward := Vector3(direction.x, 0.0, direction.y)
					var side := outward.cross(Vector3.UP) * 0.5
					var edge := origin + outward * 0.5
					var depth := 0.18 + 0.025 * posmod(hash(adjacent), 5)
					var outer := edge - outward * depth
					var mask := masks[posmod(hash(cell * 7 + direction), masks.size())]
					_emit_masked_fringe(surface, origin, edge, outer, side, mask, masks[0])
		if not has_edges:
			continue
		var material := StandardMaterial3D.new()
		material.albedo_texture = TERRAIN_TEXTURES[terrain][0]
		material.albedo_color = tints[terrain]
		material.roughness = 0.92
		material.vertex_color_use_as_albedo = true
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		var fringe := MeshInstance3D.new()
		fringe.mesh = surface.commit()
		fringe.material_override = material
		fringe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ground_root.add_child(fringe)


func _emit_masked_fringe(surface: SurfaceTool, origin: Vector3, edge: Vector3,
		outer: Vector3, side: Vector3, mask: Image, straight: Image) -> void:
	const COLUMNS := 8
	const ROWS := 5
	for row in range(ROWS):
		for column in range(COLUMNS):
			for corner: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.ONE,
					Vector2i.ZERO, Vector2i.ONE, Vector2i.DOWN]:
				var u := float(column + corner.x) / COLUMNS
				var v := float(row + corner.y) / ROWS
				var x := roundi(u * (mask.get_width() - 1))
				var y := roundi(v * (mask.get_height() - 1))
				var blend := smoothstep(0.0, 0.2, minf(u, 1.0 - u))
				var alpha := lerpf(straight.get_pixel(straight.get_width() >> 1, y).r, mask.get_pixel(x, y).r, blend)
				if v == 0.0 or v == 1.0:
					alpha = 1.0 - v
				var vertex := edge.lerp(outer, v) + side * (2.0 * u - 1.0)
				surface.set_normal(Vector3.UP)
				surface.set_uv(Vector2(vertex.x - origin.x, vertex.z - origin.z) + Vector2(0.5, 0.5))
				surface.set_color(Color(1.0, 1.0, 1.0, alpha))
				surface.add_vertex(vertex)


func _add_ground_batch(batch_name: String, positions: Array[Vector3], color: Color,
		texture: Texture2D = null, surface_material: Material = null) -> void:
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
	if texture != null or surface_material != null:
		var tile := PlaneMesh.new()
		tile.size = Vector2.ONE
		mat.albedo_texture = texture
		tile.material = surface_material if surface_material != null else mat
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
	var boundary_positions: Array[Vector3] = []
	var structure_positions: Array[Vector3] = []
	var cliff_positions: Array[Vector3] = []
	for z in range(data.size):
		for x in range(data.size):
			var cell := Vector2i(x, z)
			var pos := grid_to_world(cell)
			match data.get_cell(x, z):
				MapGenerator.CellType.BOUNDARY:
					boundary_positions.append(pos)
				MapGenerator.CellType.STRUCTURE:
					structure_positions.append(pos)
				MapGenerator.CellType.CLIFF:
					cliff_positions.append(pos)
				MapGenerator.CellType.GATE:
					_spawn_destructible(CITY_FACADE_SCENE if layout_id == 5 else GATE_SCENE, pos, cell)
				MapGenerator.CellType.ROCK:
					_spawn_terrain(ROCK_SCENES[_decoration_rng.randi_range(0, ROCK_SCENES.size() - 1)], pos, false, true)
				MapGenerator.CellType.TREE:
					_spawn_terrain(TREE_SCENE, pos, true, false)
				MapGenerator.CellType.DENSE_BUSH:
					_spawn_terrain(DENSE_BUSH_SCENE, pos, true, false)
				MapGenerator.CellType.BUSH:
					_spawn_terrain(BUSH_SCENE, pos, false, false)
				MapGenerator.CellType.BRICK:
					_spawn_destructible(CITY_FACADE_SCENE if layout_id == 5 else BRICK_SCENE, pos, cell)
				MapGenerator.CellType.MINE:
					_mark_mine(pos)
				MapGenerator.CellType.EXPLOSIVE:
					_spawn_destructible(DRUM_SCENE, pos, cell)
				MapGenerator.CellType.CRATE:
					_spawn_destructible(CRATE_SCENE, pos, cell)

	_build_boundary(boundary_positions)
	BIOME_DRESSING.build_structures(obstacles_root, structure_positions, layout_id)
	BIOME_DRESSING.build_cliffs(obstacles_root, cliff_positions, layout_id)

func _mark_mine(pos: Vector3) -> void:
	var marker := Node3D.new()
	marker.position = pos
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.28
	base_mesh.bottom_radius = 0.34
	base_mesh.height = 0.08
	base_mesh.radial_segments = 10
	var base_mat := StandardMaterial3D.new()
	base_mat.albedo_color = Color("#3a241a")
	base_mat.roughness = 0.85
	base_mesh.material = base_mat
	base.mesh = base_mesh
	base.position.y = 0.04
	marker.add_child(base)
	var cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.25
	cap_mesh.bottom_radius = 0.25
	cap_mesh.height = 0.02
	cap_mesh.radial_segments = 12
	var cap_mat := StandardMaterial3D.new()
	cap_mat.albedo_texture = TEX_DESERT_MINE_FACE
	cap_mat.albedo_color = Color(0.98, 0.96, 0.92)
	cap_mat.roughness = 0.78
	cap_mesh.material = cap_mat
	cap.mesh = cap_mesh
	cap.position.y = 0.085
	marker.add_child(cap)
	ground_root.add_child(marker)
	_mine_markers[world_to_grid(pos)] = marker


func _add_sand_gusts(data: MapGenerator.MapData) -> void:
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.95, 0.81, 0.58, 0.24)
	var plane := PlaneMesh.new()
	plane.size = Vector2(2.6, 0.14)
	plane.material = material
	for y in range(2, data.size - 1, 3):
		for x in range(2, data.size - 1, 4):
			if data.get_cell(x, y) != MapGenerator.CellType.HAZARD:
				continue
			var streak := MeshInstance3D.new()
			streak.mesh = plane
			streak.position = grid_to_world(Vector2i(x, y)) + Vector3.UP * 0.11
			streak.rotation.y = 0.22
			streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ground_root.add_child(streak)
			var animation := streak.create_tween().set_loops()
			animation.tween_property(streak, "position:x", streak.position.x + 1.7, 0.8)
			animation.tween_property(streak, "position:x", streak.position.x, 0.0)


func _add_cover_landmark(node: Node3D, pos: Vector3) -> void:
	var cell := world_to_grid(pos)
	if layout_id not in [2, 3, 7] or (cell.x + cell.y) % 4 != 0:
		return
	var detail := MeshInstance3D.new()
	if layout_id == 2:
		var shard := CylinderMesh.new()
		shard.top_radius = 0.08
		shard.bottom_radius = 0.42
		shard.height = 1.45
		shard.radial_segments = 5
		shard.material = _biome_cover_material
		detail.mesh = shard
		detail.position.y = 0.78
	else:
		var block := BoxMesh.new()
		block.size = Vector3(0.78, 0.68, 0.78)
		block.material = _biome_cover_material
		detail.mesh = block
		detail.position.y = 0.85
	# Stationary detail sits on an already solid cell.
	node.add_child(detail)


func _build_boundary(positions: Array[Vector3]) -> void:
	if positions.is_empty():
		return
	var template := BOUNDARY_SCENE.instantiate() as StaticBody3D
	for child in template.get_children():
		var visual := child as MeshInstance3D
		if visual == null:
			continue
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = visual.mesh
		multimesh.instance_count = positions.size()
		for index in range(positions.size()):
			var placement := visual.transform
			placement.origin += positions[index]
			multimesh.set_instance_transform(index, placement)
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = multimesh
		batch.material_override = visual.material_override
		var material := StandardMaterial3D.new()
		material.albedo_texture = P8_BIOME_TEXTURES[layout_id]["boundary"]
		material.uv1_triplanar = true
		material.albedo_color = Color(0.84, 0.84, 0.86) if visual.name == &"ArmoredCap" else Color(0.92, 0.92, 0.92)
		material.roughness = 0.90
		batch.material_override = material
		ground_root.add_child(batch)
		visual.free()
	for pos in positions:
		var boundary := template.duplicate(Node.DUPLICATE_GROUPS) as StaticBody3D
		boundary.position = pos
		obstacles_root.add_child(boundary)
	template.free()


func _spawn_terrain(scene: PackedScene, pos: Vector3, tall: bool, rock: bool) -> void:
	var node := scene.instantiate() as Node3D
	node.position = pos
	obstacles_root.add_child(node)
	if rock and _biome_cover_material != null:
		for part in node.get_children():
			if part is MeshInstance3D:
				part.material_override = _biome_cover_material
	var angle := _decoration_rng.randf_range(0.0, TAU)
	var foliage_material := StandardMaterial3D.new()
	var green := Color(0.18, 0.41, 0.15) if tall else Color(0.35, 0.53, 0.15)
	if scene == TREE_SCENE:
		green = Color(0.26, 0.46, 0.17)
	var tint_variation := _decoration_rng.randf_range(0.0, 0.1)
	foliage_material.albedo_color = green.lightened(tint_variation)
	if scene == TREE_SCENE:
		foliage_material.albedo_texture = TREE_NEEDLE_TEXTURE
		foliage_material.albedo_color = Color(0.88, 0.94, 0.84).lightened(tint_variation)
		foliage_material.uv1_triplanar = true
		foliage_material.uv1_scale = Vector3(1.6, 1.6, 1.6)
		if layout_id == 6:
			var trunk := node.get_node_or_null("Trunk") as MeshInstance3D
			if trunk != null:
				var bark_mat := StandardMaterial3D.new()
				bark_mat.albedo_texture = SWAMP_BARK_TEXTURE
				bark_mat.uv1_triplanar = true
				bark_mat.uv1_scale = Vector3(1.8, 1.8, 1.8)
				bark_mat.roughness = 0.92
				trunk.material_override = bark_mat
	elif scene == BUSH_SCENE or scene == DENSE_BUSH_SCENE:
		foliage_material.albedo_texture = SWAMP_REEDS_TEXTURE if layout_id == 6 else (LOW_BUSH_TEXTURE if scene == BUSH_SCENE else DENSE_BUSH_TEXTURE)
		foliage_material.albedo_color = Color(0.82, 0.88, 0.74).lightened(tint_variation)
		foliage_material.uv1_triplanar = true
		foliage_material.uv1_scale = Vector3(1.6, 1.6, 1.6)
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
	if rock and _biome_cover_material != null:
		_add_cover_landmark(node, pos)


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
	if scene == CITY_FACADE_SCENE:
		var is_gate := _map_data.get_cell(cell.x, cell.y) == MapGenerator.CellType.GATE
		var style := posmod(cell.x * 11 + cell.y * 7, _city_facade_meshes.size())
		if is_gate:
			style = 0
		var facade_mesh := obs.get_node("MeshInstance3D") as MeshInstance3D
		facade_mesh.mesh = _city_facade_meshes[style]
		var facade_mat := StandardMaterial3D.new()
		facade_mat.vertex_color_use_as_albedo = true
		facade_mat.albedo_color = Color(0.92, 0.92, 0.92)
		var brick_block := ((cell.x / 3 + cell.y / 3) % 2) == 1
		facade_mat.albedo_texture = TEX_CITY_BREACH if is_gate else (TEX_CITY_MASONRY if brick_block else TEX_CITY_PLASTER)
		facade_mat.uv1_triplanar = true
		facade_mat.roughness = 0.94
		facade_mesh.material_override = facade_mat
	obs.destroyed.connect(_on_obstacle_destroyed)
	obstacles_root.add_child(obs)


func _on_obstacle_destroyed(obs: DestructibleObstacle) -> void:
	var cell := obs.grid_cell
	if _map_data.get_cell(cell.x, cell.y) == MapGenerator.CellType.EXPLOSIVE:
		CombatFeedback.flash_ground(ground_root, obs.global_position, 2.6, 0.4)
		var blast_position := obs.global_position
		var warning := ground_root.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		warning.tween_interval(0.4)
		var generation := _arena_generation
		warning.tween_callback(func():
			if generation == _arena_generation:
				_blast(blast_position, 2.6, 26.0)
		)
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
	var active_loadout := player_loadout if not player_loadout.is_empty() else ArsenalCatalog.get_default_loadout()
	player_tank.apply_loadout(active_loadout)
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
		(index == total_enemies - 1 if layout_id > 0 else index == MapGenerator.FORTRESS_PATROL_INDEX))


func _spawn_enemy(pos: Vector3, patrol_points: Array[Vector3], fortress: bool) -> BaseTank:
	var enemy := ENEMY_SCENE.instantiate() as BaseTank
	if fortress and fortress_stats != null:
		enemy.stats = fortress_stats
		enemy.chassis_style = "fortress"
		enemy.role_decal = preload("res://assets/textures/decal_role_fortress.png")
		enemy.team_color = Color(0.75, 0.25, 0.12)
	enemy.position = pos
	entities_root.add_child(enemy)
	var ctrl := enemy.get_node_or_null("NPCController") as NPCController
	if ctrl != null:
		ctrl.set_arena(self)
		ctrl.set_patrol_points(patrol_points)
		ctrl.stationary = _map_data.fixed_patrols.has(world_to_grid(pos))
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
