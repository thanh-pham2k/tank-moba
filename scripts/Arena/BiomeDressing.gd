extends RefCounted

const BIOME_SURFACE := preload("res://scripts/Arena/BiomeSurface.gdshader")

const RIM_TEXTURES := [
	preload("res://assets/textures/tex_p8_green_frontier_mossy_boundary_stone.png"),
	preload("res://assets/textures/tex_p8_desert_outpost_sandstone_strata.png"),
	preload("res://assets/textures/tex_p8_frozen_industrial_trim_frozen_rock_edge_trim.png"),
	preload("res://assets/textures/tex_p8_frozen_industrial_trim_industrial_beam_joints.png"),
	preload("res://assets/textures/tex_p8_volcanic_wasteland_basalt_side.png"),
	preload("res://assets/textures/tex_p8_abandoned_city_facade_cut_concrete.png"),
	preload("res://assets/textures/tex_p8_toxic_swamp_swamp_stone.png"),
	preload("res://assets/textures/tex_p8_iron_fortress_rampart_shell.png"),
]
const TRIM_TEXTURES := [
	preload("res://assets/textures/tex_p8_green_frontier_mossy_slate_top.png"),
	preload("res://assets/textures/tex_p8_desert_outpost_sandstone_top.png"),
	preload("res://assets/textures/tex_p8_frozen_valley_ice_shelf_top.png"),
	preload("res://assets/textures/tex_p8_industrial_zone_safety_plate.png"),
	preload("res://assets/textures/tex_p8_volcanic_wasteland_basalt_top.png"),
	preload("res://assets/textures/tex_p8_abandoned_city_roof_gravel.png"),
	preload("res://assets/textures/tex_p8_toxic_swamp_swamp_stone.png"),
	preload("res://assets/textures/tex_p8_iron_fortress_lamp_trim.png"),
]

const TEX_TURRET_MOUNT := preload("res://assets/textures/tex_p8_iron_fortress_turret_mount.png")
const TEX_BRIDGE_PLATE := preload("res://assets/textures/tex_p8_volcanic_wasteland_bridge_plate.png")
const TEX_BRIDGE_TRIM := preload("res://assets/textures/tex_p8_volcanic_wasteland_bridge_trim.png")
const TEX_BOARDWALK_TOP := preload("res://assets/textures/tex_p8_toxic_swamp_boardwalk_top.png")
const TEX_BOARDWALK_EDGE := preload("res://assets/textures/tex_p8_toxic_swamp_boardwalk_edge.png")
const TEX_MACHINE_SHELL := preload("res://assets/textures/tex_p8_frozen_industrial_trim_industrial_machine_trim.png")
const TEX_MACHINE_TOP := preload("res://assets/textures/tex_p8_industrial_zone_loading_paving.png")
const TEX_MACHINE_VENT := preload("res://assets/textures/tex_p8_industrial_zone_machine_vent.png")
const TEX_SAFETY_PLATE := preload("res://assets/textures/tex_p8_industrial_zone_safety_plate.png")
const TEX_FORTRESS_SHELL := preload("res://assets/textures/tex_p8_iron_fortress_rampart_shell.png")
const TEX_FORTRESS_TOP := preload("res://assets/textures/tex_p8_iron_fortress_rampart_cap.png")
const TEX_FORTRESS_BULKHEAD := preload("res://assets/textures/tex_p8_iron_fortress_service_bulkhead.png")
const TEX_FORTRESS_LAMP := preload("res://assets/textures/tex_p8_iron_fortress_lamp_trim.png")
const TEX_OUTPOST_ROOF := preload("res://assets/textures/tex_p8_green_frontier_outpost_roof.png")
const TEX_PINE_BARK := preload("res://assets/textures/tex_p8_green_frontier_pine_bark.png")
const TEX_PINE_NEEDLES := preload("res://assets/textures/tex_p8_green_frontier_needle_clusters.png")
const TEX_DESERT_WALL := preload("res://assets/textures/tex_p8_desert_outpost_outpost_wall.png")
const TEX_DESERT_ROOF := preload("res://assets/textures/tex_p8_desert_outpost_outpost_roof.png")
const TEX_DESERT_RUBBLE := preload("res://assets/textures/tex_p8_desert_outpost_canyon_rubble.png")
const TEX_FROZEN_ROOF := preload("res://assets/textures/tex_p8_frozen_valley_frozen_roof.png")
const TEX_FROZEN_CAP := preload("res://assets/textures/tex_p8_frozen_valley_ice_shelf_top.png")
const TEX_PIPE_SHELL := preload("res://assets/textures/tex_p8_industrial_zone_pipe_shell.png")
const TEX_DRAIN_GRATE := preload("res://assets/textures/tex_p8_industrial_zone_drain_grate.png")
const TEX_SCORCHED_BANK := preload("res://assets/textures/tex_p8_volcanic_wasteland_scorched_bank.png")
const TEX_CITY_ZEBRA := preload("res://assets/textures/tex_p8_abandoned_city_street_marking_white.png")
const TEX_CITY_ROUNDABOUT := preload("res://assets/textures/tex_p8_abandoned_city_roundabout_stone.png")
const TEX_SWAMP_ROOTS := preload("res://assets/textures/tex_p8_toxic_swamp_roots_and_bark.png")
const TEX_SWAMP_REEDS := preload("res://assets/textures/tex_p8_toxic_swamp_reeds_surface.png")

const CLIFF_TEXTURES := {
	0: [
		preload("res://assets/textures/tex_p8_green_frontier_slate_layer_side.png"),
		preload("res://assets/textures/tex_p8_green_frontier_mossy_slate_top.png"),
		preload("res://assets/textures/tex_p8_green_frontier_mossy_slate_top.png"),
	],
	1: [
		preload("res://assets/textures/tex_p8_desert_outpost_sandstone_strata.png"),
		preload("res://assets/textures/tex_p8_desert_outpost_sandstone_top.png"),
		preload("res://assets/textures/tex_p8_desert_outpost_sandstone_top.png"),
	],
	2: [
		preload("res://assets/textures/tex_p8_frozen_valley_ice_shelf_side.png"),
		preload("res://assets/textures/tex_p8_frozen_valley_switchback_rock.png"),
		preload("res://assets/textures/tex_p8_frozen_valley_ice_shelf_top.png"),
	],
	4: [
		preload("res://assets/textures/tex_p8_volcanic_wasteland_basalt_side.png"),
		preload("res://assets/textures/tex_p8_volcanic_wasteland_basalt_top.png"),
		preload("res://assets/textures/tex_p8_volcanic_wasteland_basalt_top.png"),
	],
}

# Decoration shares the live grid. Rim geometry sits on already solid boundary
# cells and floor markings stay flush with traversable surfaces.
const RIM_COLORS := [
	Color("#676957"), Color("#a95938"), Color("#4d687e"), Color("#353d47"),
	Color("#4c3941"), Color("#605e55"), Color("#4c5036"), Color("#3b4858"),
]
const TRIM_COLORS := [
	Color("#a3a384"), Color("#cb8051"), Color("#e0f4fc"), Color("#e9a843"),
	Color("#81565a"), Color("#a4a095"), Color("#788051"), Color("#e5ab58"),
]


static func build(root: Node3D, data: MapGenerator.MapData, layout: int, seed_value: int) -> void:
	var rim: Array[Transform3D] = []
	var caps: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + layout * 211
	var natural := layout in [0, 1, 2, 4, 6]
	for index in range(2, data.size - 2, 3):
		for side in range(4):
			var cell := Vector2i(index, 0)
			match side:
				1: cell = Vector2i(data.size - 1, index)
				2: cell = Vector2i(index, data.size - 1)
				3: cell = Vector2i(0, index)
			var pos := _world(data, cell)
			var rotation := float(side % 2) * PI * 0.5
			var width := 2.45
			var height := 1.22
			if natural:
				width = rng.randf_range(1.9, 2.8)
				height = rng.randf_range(0.85, 1.55)
				rotation += rng.randf_range(-0.13, 0.13)
			var basis := Basis(Vector3.UP, rotation)
			rim.append(Transform3D(basis.scaled_local(Vector3(width, height, 1.04)),
				pos + Vector3.UP * (0.6 + height * 0.46)))
			if natural or index % 9 == 2:
				var cap_height := 0.2 if layout == 2 else 0.11
				caps.append(Transform3D(basis.scaled_local(Vector3(width * 0.83, cap_height, 0.88)),
					pos + Vector3.UP * (0.65 + height * 0.91)))
	var rim_mesh: PrimitiveMesh = BoxMesh.new()
	if natural:
		var prism := CylinderMesh.new()
		prism.radial_segments = 5
		prism.top_radius = 0.39
		prism.bottom_radius = 0.53
		prism.height = 1.0
		rim_mesh = prism
	_batch(root, &"BiomeRamparts", rim_mesh, Color(0.90, 0.90, 0.90), rim, true, null, RIM_TEXTURES[layout], true)
	_batch(root, &"RampartTrim", (rim_mesh.duplicate() as PrimitiveMesh), Color(0.95, 0.95, 0.95), caps, true, null, TRIM_TEXTURES[layout], true)
	_add_floor_details(root, data, layout)
	if layout in [4, 6]:
		_add_crossing_details(root, data, layout)
	_mark_encounter_yard(root, data, layout)
	_add_emplacement_bases(root, data)
	_add_biome_landmarks(root, data, layout)


static func build_structures(root: Node3D, positions: Array[Vector3], layout: int) -> void:
	if positions.is_empty():
		return
	var factory := layout == 3
	var walls: Array[Transform3D] = []
	var decks: Array[Transform3D] = []
	var details: Array[Transform3D] = []
	var lamps: Array[Transform3D] = []
	var occupancy := {}
	var height := 1.56 if factory else 1.25
	for pos in positions:
		occupancy[pos] = true
	var body := _solid_footprint(occupancy, height)
	body.name = &"BiomeStructures"
	for pos in positions:
		walls.append(_box(pos + Vector3.UP * height * 0.46, Vector3(1, height * 0.92, 1)))
		decks.append(_box(pos + Vector3.UP * height * 0.95, Vector3(0.99, height * 0.1, 0.97)))
		if factory and int(floor(pos.x)) % 3 == 0:
			details.append(_box(pos + Vector3.UP * (height + 0.06), Vector3(0.56, 0.12, 0.72)))
		if not occupancy.has(pos + Vector3.BACK) and int(floor(pos.x)) % 2 == 0:
			lamps.append(_box(pos + Vector3(0, height * 0.98, 0.42), Vector3(0.46, 0.17, 0.13)))
		if not factory and not occupancy.has(pos + Vector3.LEFT):
			details.append(_box(pos + Vector3.UP * (height + 0.1), Vector3(0.76, 0.2, 0.76)))
	_batch(body, &"StructureShell", BoxMesh.new(), Color(0.92, 0.93, 0.95), walls, true, null,
		TEX_MACHINE_SHELL if factory else TEX_FORTRESS_SHELL, true)
	_batch(body, &"StructureTop", BoxMesh.new(), Color(0.92, 0.93, 0.95), decks, true, null,
		TEX_MACHINE_TOP if factory else TEX_FORTRESS_TOP, true)
	_batch(body, &"RoofHardware", BoxMesh.new(), Color(0.88, 0.88, 0.90), details, false, null,
		TEX_MACHINE_VENT if factory else TEX_FORTRESS_BULKHEAD, true)
	_batch(body, &"SafetyTrim", BoxMesh.new(), Color(0.96, 0.96, 0.96), lamps, false, null,
		TEX_SAFETY_PLATE if factory else TEX_FORTRESS_LAMP, true)
	root.add_child(body)


static func build_cliffs(root: Node3D, positions: Array[Vector3], layout: int) -> void:
	if positions.is_empty():
		return
	var frozen := layout == 2
	var occupancy := {}
	var ledges: Array[Transform3D] = []
	var tops: Array[Transform3D] = []
	var caps: Array[Transform3D] = []
	for pos in positions:
		occupancy[pos] = true
	var body := _solid_footprint(occupancy, 1.22)
	body.name = &"BiomeCliffs"
	for pos in positions:
		var neighbors := 0
		for step: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
			if occupancy.has(pos + step):
				neighbors += 1
		var wave := sin(pos.x * 2.05 + pos.z * 1.48)
		var jitter := cos(pos.x * 1.37 - pos.z * 2.13)
		var height := 0.88 + 0.25 * neighbors + 0.18 * wave
		var footprint := (1.16 if neighbors >= 2 else 1.03) + 0.05 * jitter
		var rotation := Basis(Vector3.UP, wave * 0.55 + jitter * 0.25)
		ledges.append(_box(pos + Vector3.UP * 0.4, Vector3(1.02, 0.8, 1.02)))
		tops.append(Transform3D(rotation.scaled_local(Vector3(footprint, height, footprint)),
			pos + Vector3.UP * (height * 0.5 + 0.23)))
		var cap_height := 0.18 if frozen else 0.11
		var cap_width := (0.76 if neighbors >= 2 else 0.68) + 0.04 * wave
		caps.append(Transform3D(rotation.scaled_local(Vector3(cap_width, cap_height, cap_width)),
			pos + Vector3.UP * (height + 0.23)))
	var stone := CylinderMesh.new()
	stone.radial_segments = 6
	stone.top_radius = 0.44
	stone.bottom_radius = 0.56
	stone.height = 1.0
	var cliff_tex: Array = CLIFF_TEXTURES.get(layout, CLIFF_TEXTURES[1])
	_batch(body, &"CliffFoot", BoxMesh.new(), Color(0.90, 0.90, 0.90), ledges, true, null, cliff_tex[0], true)
	_batch(body, &"CliffCrown", stone, Color(0.94, 0.94, 0.94), tops, true, null, cliff_tex[1], true)
	_batch(body, &"CliffCap", stone.duplicate() as CylinderMesh, Color(0.96, 0.96, 0.96), caps, false, null, cliff_tex[2], true)
	root.add_child(body)


static func _solid_footprint(occupancy: Dictionary, height: float) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.add_to_group("indestructible")
	for pos: Vector3 in occupancy:
		if occupancy.has(pos + Vector3.LEFT):
			continue
		var width := 1
		while occupancy.has(pos + Vector3.RIGHT * width):
			width += 1
		var shape := BoxShape3D.new()
		shape.size = Vector3(width, height, 1)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = pos + Vector3(0.5 * (width - 1), height * 0.5, 0)
		body.add_child(collision)
	return body


static func _mark_encounter_yard(root: Node3D, data: MapGenerator.MapData, layout: int) -> void:
	var yard := data.encounter_yard
	if not yard.has_area():
		return
	var marks: Array[Transform3D] = []
	for side_z in [0, yard.size.y - 1]:
		for side_x in [0, yard.size.x - 1]:
			var corner := Vector2i(side_x, side_z) + yard.position
			var sign_x := 1 if side_x == 0 else -1
			var sign_z := 1 if side_z == 0 else -1
			var pos := _world(data, corner) + Vector3.UP * 0.034
			marks.append(_box(pos + Vector3(sign_x * 0.81, 0, 0), Vector3(1.8, 1, 0.14)))
			marks.append(_box(pos + Vector3(0, 0, sign_z * 0.81), Vector3(0.14, 1, 1.8)))
	_batch(root, &"EncounterYard", PlaneMesh.new(), TRIM_COLORS[layout], marks)


static func _add_emplacement_bases(root: Node3D, data: MapGenerator.MapData) -> void:
	if data.fixed_patrols.is_empty():
		return
	var rims: Array[Transform3D] = []
	var decks: Array[Transform3D] = []
	var plate := CylinderMesh.new()
	plate.top_radius = 1.0
	plate.bottom_radius = 1.0
	plate.height = 0.02
	plate.radial_segments = 8
	for cell: Vector2i in data.enemy_spawns:
		if data.fixed_patrols.has(cell):
			var pos := _world(data, cell)
			rims.append(_box(pos + Vector3.UP * 0.024, Vector3(0.95, 1, 0.95)))
			decks.append(_box(pos + Vector3.UP * 0.034, Vector3(0.81, 1, 0.81)))
	_batch(root, &"EmplacementRim", plate, Color("#c39149"), rims)
	_batch(root, &"EmplacementDeck", plate.duplicate() as CylinderMesh, Color(0.90, 0.92, 0.95), decks, false, null, TEX_TURRET_MOUNT, true)


static func _box(pos: Vector3, size: Vector3) -> Transform3D:
	return Transform3D(Basis.IDENTITY.scaled(size), pos)


static func _add_floor_details(root: Node3D, data: MapGenerator.MapData, layout: int) -> void:
	var marks: Array[Transform3D] = []
	var breach_marks: Array[Transform3D] = []
	var mark_color := Color("#daa859")
	if layout == 2:
		mark_color = Color("#b9e4fa")
	elif layout == 5:
		mark_color = Color("#e4d7bb")
	for y in range(2, data.size - 2):
		for x in range(2, data.size - 2):
			var cell := Vector2i(x, y)
			var kind := data.get_cell(x, y)
			var pos := _world(data, cell) + Vector3.UP * 0.021
			match layout:
				2:
					if kind != MapGenerator.CellType.HAZARD or posmod(x * 17 + y * 29, 29) > 0:
						continue
					var angle := float(posmod(x + y, 5)) * 0.31
					var basis := Basis(Vector3.UP, angle)
					marks.append(Transform3D(basis.scaled_local(Vector3(1.35, 1, 0.09)), pos))
					marks.append(Transform3D(basis.rotated(Vector3.UP, 0.91)
						.scaled_local(Vector3(0.75, 1, 0.07)), pos + Vector3(0.29, 0.001, 0.13)))
				5:
					if kind == MapGenerator.CellType.GATE:
						for side: float in [-1.0, 1.0]:
							breach_marks.append(_box(pos + Vector3(0, 0, side * 0.65), Vector3(0.75, 1, 0.14)))
					if kind == MapGenerator.CellType.DIRT and x % 2 == 0 and (y == 29 or y == 46):
						marks.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.8, 1, 1.35)), pos))
				3, 7:
					if kind == MapGenerator.CellType.CONVEYOR and x % 3 == 0 and y % 2 == 0:
						for direction: float in [-1.0, 1.0]:
							var arrow := Basis(Vector3.UP, direction * 0.72).scaled_local(Vector3(0.83, 1, 0.16))
							marks.append(Transform3D(arrow, pos + Vector3(0.0, 0.0, direction * 0.23)))
					if kind != MapGenerator.CellType.DIRT or (x + y) % 2 != 0:
						continue
					if data.get_cell(x - 1, y) == MapGenerator.CellType.GRASS:
						marks.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.14, 1, 0.78)), pos + Vector3.LEFT * 0.4))
					if data.get_cell(x, y - 1) == MapGenerator.CellType.GRASS:
						marks.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.78, 1, 0.14)), pos + Vector3.FORWARD * 0.4))
	_batch(root, &"SurfaceMarkings", PlaneMesh.new(), mark_color, marks)
	_batch(root, &"BreachMarkings", PlaneMesh.new(), Color("#b47730"), breach_marks)


static func _add_crossing_details(root: Node3D, data: MapGenerator.MapData, layout: int) -> void:
	var volcanic := layout == 4
	var decks: Array[Transform3D] = []
	var edges: Array[Transform3D] = []
	var trim: Array[Transform3D] = []
	var reeds: Array[Transform3D] = []
	for y in range(2, data.size - 2):
		for x in range(2, data.size - 2):
			var cell := Vector2i(x, y)
			var kind := data.get_cell(x, y)
			if kind not in [MapGenerator.CellType.BRIDGE, MapGenerator.CellType.GRASS,
					MapGenerator.CellType.MUD, MapGenerator.CellType.DIRT]:
				continue
			var pos := _world(data, cell) + Vector3.UP * 0.024
			if kind == MapGenerator.CellType.BRIDGE:
				decks.append(Transform3D(Basis.IDENTITY, pos))
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var neighbor := cell + step
				var across := data.get_cell(neighbor.x, neighbor.y)
				var along_x := step.y != 0
				var edge_size := Vector3(1, 1, 0.11) if along_x else Vector3(0.11, 1, 1)
				var edge := pos + Vector3(step.x, 0, step.y) * 0.443
				if kind == MapGenerator.CellType.BRIDGE:
					if across == MapGenerator.CellType.BRIDGE:
						continue
					var rail := edge_size * Vector3(1, 0.085, 1)
					edges.append(_box(edge + Vector3.UP * 0.044, rail))
					if (x + y) % 3 == 0:
						trim.append(_box(edge + Vector3.UP * 0.097, Vector3(0.12, 0.02, 0.12)))
				elif across == MapGenerator.CellType.HAZARD and (x * 7 + y * 13) % 4 == 0:
					if volcanic:
						trim.append(_box(edge, edge_size * Vector3(0.85, 0.02, 0.85)))
					else:
						for blade in range(3):
							var delta := float(blade - 1)
							var slant := Basis(Vector3.FORWARD, delta * 0.28)
							var scale := Vector3(0.033, 0.31 - absf(delta) * 0.063, 0.039)
							reeds.append(Transform3D(slant.scaled_local(scale),
								edge + Vector3(delta * 0.08, 0.14, delta * 0.035)))
	var deck_material := ShaderMaterial.new()
	deck_material.shader = BIOME_SURFACE
	deck_material.set_shader_parameter("biome", layout)
	deck_material.set_shader_parameter("crossing_deck", true)
	deck_material.set_shader_parameter("use_surface_tex", true)
	deck_material.set_shader_parameter("surface_tex", TEX_BRIDGE_PLATE if volcanic else TEX_BOARDWALK_TOP)
	deck_material.set_shader_parameter("tex_scale", 0.45)
	deck_material.set_shader_parameter("tint_color", Vector3(0.96, 0.96, 0.96))
	_batch(root, &"CrossingDeck", PlaneMesh.new(), Color.WHITE, decks, false, deck_material)
	_batch(root, &"CrossingEdges", BoxMesh.new(), Color(0.92, 0.92, 0.92), edges, false, null,
		TEX_BRIDGE_TRIM if volcanic else TEX_BOARDWALK_EDGE, true)
	_batch(root, &"CrossingTrim", BoxMesh.new(), Color(0.90, 0.90, 0.90) if volcanic else Color("#ad9365"), trim, false, null,
		TEX_SCORCHED_BANK if volcanic else null, volcanic)
	_batch(root, &"ShoreReeds", BoxMesh.new(), Color(0.92, 0.96, 0.84), reeds, false, null, TEX_SWAMP_REEDS, true)


static func _add_biome_landmarks(root: Node3D, data: MapGenerator.MapData, layout: int) -> void:
	# All landmark geometry sits on already-solid boundary/cliff cells or flush floor decals.
	var last := data.size - 1
	if layout in [0, 1, 2]:
		var roofs: Array[Transform3D] = []
		var posts: Array[Transform3D] = []
		var corners := [Vector2i(2, last), Vector2i(last - 2, 0)]
		if layout == 2:
			corners = [Vector2i(last - 2, 0)]
		for corner: Vector2i in corners:
			var pos := _world(data, corner)
			roofs.append(_box(pos + Vector3.UP * 1.95, Vector3(2.4, 0.32, 2.4)))
			for dx: float in [-0.85, 0.85]:
				for dz: float in [-0.85, 0.85]:
					posts.append(_box(pos + Vector3(dx, 1.35, dz), Vector3(0.24, 1.0, 0.24)))
		var roof_tex: Texture2D = TEX_OUTPOST_ROOF if layout == 0 else (TEX_DESERT_ROOF if layout == 1 else TEX_FROZEN_ROOF)
		var post_tex: Texture2D = TEX_PINE_BARK if layout == 0 else (TEX_DESERT_WALL if layout == 1 else TEX_FROZEN_CAP)
		_batch(root, &"OutpostRoofs", BoxMesh.new(), Color(0.95, 0.95, 0.95), roofs, true, null, roof_tex, true)
		_batch(root, &"OutpostPosts", BoxMesh.new(), Color(0.92, 0.92, 0.92), posts, true, null, post_tex, true)
	if layout == 1:
		var cacti: Array[Transform3D] = []
		var rubble: Array[Transform3D] = []
		for i in range(5, data.size - 5, 11):
			cacti.append(_box(_world(data, Vector2i(0, i)) + Vector3.UP * 1.55, Vector3(0.32, 0.95, 0.32)))
			cacti.append(_box(_world(data, Vector2i(last, i)) + Vector3.UP * 1.55, Vector3(0.32, 0.95, 0.32)))
		for y in range(4, data.size - 4, 7):
			for x in range(4, data.size - 4, 7):
				if data.get_cell(x, y) == MapGenerator.CellType.GRASS:
					rubble.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.6, 1.0, 1.6)), _world(data, Vector2i(x, y)) + Vector3.UP * 0.015))
		var cactus_mesh := CylinderMesh.new()
		cactus_mesh.top_radius = 0.42
		cactus_mesh.bottom_radius = 0.48
		cactus_mesh.height = 1.0
		cactus_mesh.radial_segments = 6
		_batch(root, &"BoundaryCacti", cactus_mesh, Color("#5c9844"), cacti, true)
		_batch(root, &"CanyonRubble", PlaneMesh.new(), Color(0.92, 0.90, 0.88), rubble, false, null, TEX_DESERT_RUBBLE, true)
	elif layout == 2:
		var pine_foliage: Array[Transform3D] = []
		var pine_caps: Array[Transform3D] = []
		var cone := CylinderMesh.new()
		cone.top_radius = 0.08
		cone.bottom_radius = 0.62
		cone.height = 1.0
		cone.radial_segments = 6
		for i in range(6, data.size - 6, 9):
			for cell: Vector2i in [Vector2i(0, i), Vector2i(last, i)]:
				var pos := _world(data, cell)
				pine_foliage.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.2, 1.25, 1.2)), pos + Vector3.UP * 1.85))
				pine_caps.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.85, 0.45, 0.85)), pos + Vector3.UP * 2.28))
		_batch(root, &"FrozenPines", cone, Color("#8db7c8"), pine_foliage, true, null, TEX_PINE_NEEDLES, true)
		_batch(root, &"FrozenPineCaps", cone.duplicate() as CylinderMesh, Color(0.95, 0.97, 1.0), pine_caps, false, null, TEX_FROZEN_CAP, true)
	elif layout == 3:
		var pipes: Array[Transform3D] = []
		var grates: Array[Transform3D] = []
		var pipe_mesh := CylinderMesh.new()
		pipe_mesh.top_radius = 0.24
		pipe_mesh.bottom_radius = 0.24
		pipe_mesh.height = 1.0
		pipe_mesh.radial_segments = 8
		for i in range(6, data.size - 6, 8):
			var rot_z := Basis(Vector3.FORWARD, PI * 0.5)
			pipes.append(Transform3D(rot_z.scaled_local(Vector3(1.0, 4.5, 1.0)), _world(data, Vector2i(i, 0)) + Vector3.UP * 1.38))
			pipes.append(Transform3D(rot_z.scaled_local(Vector3(1.0, 4.5, 1.0)), _world(data, Vector2i(i, last)) + Vector3.UP * 1.38))
		for y in range(10, data.size - 10, 14):
			for x in range(10, data.size - 10, 14):
				if data.get_cell(x, y) == MapGenerator.CellType.GRASS:
					grates.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.4, 1.0, 1.4)), _world(data, Vector2i(x, y)) + Vector3.UP * 0.018))
		_batch(root, &"BoundaryPipes", pipe_mesh, Color(0.94, 0.90, 0.86), pipes, true, null, TEX_PIPE_SHELL, true)
		_batch(root, &"FloorGrates", PlaneMesh.new(), Color(0.92, 0.92, 0.94), grates, false, null, TEX_DRAIN_GRATE, true)
	elif layout == 4:
		var crystals: Array[Transform3D] = []
		var shard := CylinderMesh.new()
		shard.top_radius = 0.04
		shard.bottom_radius = 0.30
		shard.height = 1.0
		shard.radial_segments = 5
		for i in range(8, data.size - 8, 12):
			for cell: Vector2i in [Vector2i(0, i), Vector2i(last, i)]:
				var pos := _world(data, cell)
				crystals.append(Transform3D(Basis(Vector3.UP, float(i) * 0.4).scaled_local(Vector3(0.9, 1.05, 0.9)), pos + Vector3.UP * 1.65))
		var crystal_mat := StandardMaterial3D.new()
		crystal_mat.albedo_color = Color("#ff7b1c")
		crystal_mat.emission_enabled = true
		crystal_mat.emission = Color("#ff5a10")
		crystal_mat.emission_energy_multiplier = 0.85
		crystal_mat.roughness = 0.35
		_batch(root, &"VolcanicCrystals", shard, Color.WHITE, crystals, false, crystal_mat)
	elif layout == 5:
		var ring: Array[Transform3D] = []
		for y in range(28, 48):
			for x in range(28, 48):
				var cell := Vector2i(x, y)
				if cell.x < data.size and cell.y < data.size:
					var dist := (Vector2(x, y) * 80.0 / data.size).distance_to(Vector2(38, 37))
					if dist > 3.6 and dist < 5.2 and data.get_cell(x, y) == MapGenerator.CellType.DIRT:
						ring.append(Transform3D(Basis.IDENTITY, _world(data, cell) + Vector3.UP * 0.016))
		_batch(root, &"RoundaboutRing", PlaneMesh.new(), Color(0.92, 0.92, 0.90), ring, false, null, TEX_CITY_ROUNDABOUT, true)
	elif layout == 6:
		var stumps: Array[Transform3D] = []
		var stump_mesh := CylinderMesh.new()
		stump_mesh.top_radius = 0.36
		stump_mesh.bottom_radius = 0.56
		stump_mesh.height = 1.0
		stump_mesh.radial_segments = 7
		for i in range(7, data.size - 7, 10):
			for cell: Vector2i in [Vector2i(0, i), Vector2i(last, i)]:
				stumps.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, 0.85, 1.0)), _world(data, cell) + Vector3.UP * 1.52))
		_batch(root, &"SwampStumps", stump_mesh, Color(0.90, 0.88, 0.84), stumps, true, null, TEX_SWAMP_ROOTS, true)


static func _world(data: MapGenerator.MapData, cell: Vector2i) -> Vector3:
	var offset := float(data.size - 1) * 0.5
	return Vector3(cell.x - offset, 0.0, cell.y - offset)


static func _batch(root: Node3D, label: StringName, mesh: PrimitiveMesh, tint: Color,
		transforms: Array[Transform3D], shadows := false, surface: Material = null,
		texture: Texture2D = null, triplanar := false) -> void:
	if transforms.is_empty():
		return
	if mesh is PlaneMesh:
		mesh.size = Vector2.ONE
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.albedo_texture = texture
	material.uv1_triplanar = triplanar
	material.roughness = 0.90
	mesh.material = surface if surface != null else material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for index in range(transforms.size()):
		batch.set_instance_transform(index, transforms[index])
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = batch
	if not shadows:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
