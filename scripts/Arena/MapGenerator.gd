class_name MapGenerator
extends RefCounted

## Generates tactical 1x1-grid battlefields for configurable map sizes (40x40, 80x80, 100x100).

const FORTRESS_PATROL_INDEX := 4

enum CellType {
	GRASS,
	DIRT,
	BOUNDARY,
	BRICK,
	CRATE,
	ROCK,
	BUSH,
	DENSE_BUSH,
	TREE,
	HAZARD,
	MUD,
	CONVEYOR,
	MINE,
	EXPLOSIVE,
	BRIDGE,
	STRUCTURE,
	GATE,
	CLIFF,
}

enum Terrain { GRASS, FOREST, ROCKY, ROAD }

const FOREST_CENTER := Vector2i(16, 29)
const ROCKY_CENTER := Vector2i(65, 47)

class MapData:
	var fixed_patrols: Dictionary = {}
	var boss_spawn := Vector2i(-1, -1)
	var encounter_yard := Rect2i()
	var size: int
	var grid: Array[int] = [] # CellType per (z * size + x)
	var terrain_clusters: Array = [] # Arrays of adjacent foliage or rock cells.
	var player_spawn: Vector2i
	var enemy_spawns: Array[Vector2i] = []
	var enemy_patrols: Array = [] # Array[Array[Vector2i]]
	var pickup_spawns: Array = [] # Array[{ "cell": Vector2i, "kind": EnergyType.Kind }]

	func get_cell(x: int, z: int) -> int:
		if x < 0 or x >= size or z < 0 or z >= size:
			return CellType.BOUNDARY
		return grid[z * size + x]

	func set_cell(x: int, z: int, val: int) -> void:
		if x >= 0 and x < size and z >= 0 and z < size:
			grid[z * size + x] = val


static func generate(map_size: int, enemy_count: int = 5, seed_val: int = 20261127, intro: bool = false) -> MapData:
	var data := MapData.new()
	data.size = maxi(24, map_size)
	data.grid.resize(data.size * data.size)
	data.grid.fill(CellType.GRASS)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var s := data.size
	for i in range(s):
		data.set_cell(i, 0, CellType.BOUNDARY)
		data.set_cell(i, s - 1, CellType.BOUNDARY)
		data.set_cell(0, i, CellType.BOUNDARY)
		data.set_cell(s - 1, i, CellType.BOUNDARY)

	# Coordinates refer to the 80x80 layout and scale to the other arena presets.
	# Southwest staging area, southern supply yard, and a central clearing.
	_strip(data, Rect2i(7, 62, 15, 9), CellType.DIRT)
	_road(data, [Vector2(12, 66), Vector2(12, 58), Vector2(15, 52),
		Vector2(17, 46), Vector2(16, 42), Vector2(13, 36)], 1.8)
	_road(data, [Vector2(15, 52), Vector2(22, 49), Vector2(27, 51),
		Vector2(30, 55), Vector2(37, 61)], 1.4)
	_strip(data, Rect2i(13, 65, 44, 4), CellType.DIRT)
	_strip(data, Rect2i(32, 57, 25, 13), CellType.DIRT)
	_road(data, [Vector2(42, 64), Vector2(39, 54), Vector2(35, 46),
		Vector2(31, 39), Vector2(33, 32), Vector2(42, 29), Vector2(46, 24), Vector2(49, 15)], 2.8)
	_road(data, [Vector2(42, 64), Vector2(45, 54), Vector2(45, 47),
		Vector2(46, 40), Vector2(44, 33), Vector2(42, 29)], 2.4)
	_road(data, [Vector2(31, 39), Vector2(35, 41), Vector2(41, 40), Vector2(46, 40),
		Vector2(50, 43)], 1.9)
	_road(data, [Vector2(13, 36), Vector2(18, 36), Vector2(25, 33), Vector2(32, 35)], 1.7)
	_road(data, [Vector2(13, 36), Vector2(12, 31), Vector2(13, 24),
		Vector2(17, 18), Vector2(23, 15)], 1.4)
	_road(data, [Vector2(50, 43), Vector2(55, 45), Vector2(60, 45),
		Vector2(65, 42), Vector2(68, 37), Vector2(66, 33)], 1.6)
	_road(data, [Vector2(52, 63), Vector2(59, 61), Vector2(64, 58),
		Vector2(68, 54), Vector2(70, 50), Vector2(70, 43), Vector2(68, 37)], 1.4)
	_strip(data, Rect2i(48, 32, 20, 4), CellType.DIRT)
	_strip(data, Rect2i(63, 13, 5, 23), CellType.DIRT)
	_strip(data, Rect2i(57, 10, 15, 15), CellType.DIRT)
	_strip(data, Rect2i(21, 13, 42, 4), CellType.DIRT)

	# The central outcrop splits two routes. A smaller ridge frames the outer yard.
	for point: Vector2i in [Vector2i(36, 35), Vector2i(37, 35), Vector2i(38, 35),
			Vector2i(36, 36), Vector2i(37, 36), Vector2i(38, 36), Vector2i(37, 37),
			Vector2i(67, 8), Vector2i(68, 8), Vector2i(69, 8), Vector2i(69, 9),
			Vector2i(73, 18), Vector2i(73, 19), Vector2i(74, 19)]:
		var cell := _scaled(data, point)
		data.set_cell(cell.x, cell.y, CellType.CLIFF)

	# Broken lines of cover in the clearing and a destructible supply shortcut.
	for wall: Rect2i in [Rect2i(32, 30, 6, 1), Rect2i(48, 38, 1, 6),
			Rect2i(32, 52, 19, 1), Rect2i(36, 53, 1, 4), Rect2i(18, 59, 5, 1), Rect2i(7, 63, 1, 4),
			Rect2i(57, 10, 1, 14), Rect2i(61, 24, 11, 1), Rect2i(71, 11, 1, 13),
			Rect2i(62, 17, 6, 1), Rect2i(61, 11, 6, 1)]:
		_strip(data, wall, CellType.BRICK)

	for location: Vector2i in [Vector2i(34, 59), Vector2i(37, 61), Vector2i(49, 59),
			Vector2i(53, 64), Vector2i(48, 69), Vector2i(30, 45), Vector2i(59, 20)]:
		var cell := _scaled(data, location)
		data.set_cell(cell.x, cell.y, CellType.CRATE)

	data.player_spawn = _scaled(data, Vector2i(12, 66))
	var patrols := [
		[Vector2i(15, 26), Vector2i(14, 36), Vector2i(25, 36)],
		[Vector2i(42, 29), Vector2i(43, 36), Vector2i(37, 41)],
		[Vector2i(55, 64), Vector2i(53, 68), Vector2i(47, 65)],
		[Vector2i(65, 49), Vector2i(63, 36), Vector2i(59, 40)],
		[Vector2i(65, 20), Vector2i(60, 21), Vector2i(63, 28)],
		[Vector2i(30, 14), Vector2i(23, 15), Vector2i(30, 20)],
		[Vector2i(45, 14), Vector2i(50, 15), Vector2i(46, 23)],
	]
	data.boss_spawn = _scaled(data, patrols[FORTRESS_PATROL_INDEX][0])
	var yard_start := _scaled(data, Vector2i(58, 12))
	var yard_end := _scaled(data, Vector2i(70, 24))
	data.encounter_yard = Rect2i(yard_start, yard_end - yard_start)
	if intro:
		patrols[0] = [Vector2i(15, 48), Vector2i(17, 48), Vector2i(16, 46)]
		_strip(data, Rect2i(15, 56, 3, 1), CellType.BRICK)
	for i in range(clampi(enemy_count, 0, patrols.size())):
		var patrol: Array[Vector2i] = []
		for point: Vector2i in patrols[i]:
			var cell := _scaled(data, point)
			if data.get_cell(cell.x, cell.y) != CellType.DIRT:
				data.set_cell(cell.x, cell.y, CellType.GRASS)
			patrol.append(cell)
		data.enemy_spawns.append(patrol[0])
		data.enemy_patrols.append(patrol)

	var locations := {
		Vector2i(12, 61): EnergyType.Kind.RAPID_FIRE,
		Vector2i(19, 66): EnergyType.Kind.MOVE_SPEED,
		Vector2i(28, 66): EnergyType.Kind.REPAIR,
		Vector2i(38, 64): EnergyType.Kind.RAPID_FIRE,
		Vector2i(48, 62): EnergyType.Kind.DAMAGE,
		Vector2i(49, 55): EnergyType.Kind.SHIELD,
		Vector2i(41, 38): EnergyType.Kind.MULTI_SHOT,
		Vector2i(19, 30): EnergyType.Kind.BULLET_SPEED,
		Vector2i(21, 20): EnergyType.Kind.MOVE_SPEED,
		Vector2i(67, 55): EnergyType.Kind.REPAIR,
		Vector2i(69, 20): EnergyType.Kind.MULTI_SHOT,
		Vector2i(67, 14): EnergyType.Kind.PIERCING,
	}
	for location: Vector2i in locations:
		var cell := _scaled(data, location)
		if data.get_cell(cell.x, cell.y) != CellType.DIRT:
			data.set_cell(cell.x, cell.y, CellType.GRASS)
		data.pickup_spawns.append({"cell": cell, "kind": locations[location]})
	# Green Frontier's west woodland route reconnects to the ridge.
	_road(data, [Vector2(12, 31), Vector2(7, 28), Vector2(8, 21),
		Vector2(14, 15), Vector2(23, 15)], 1.5)
	_place_terrain(data, rng)
	return data


static func _scaled(data: MapData, point: Vector2i) -> Vector2i:
	return Vector2i((Vector2(point) * float(data.size) / 80.0).round()).clamp(
		Vector2i.ONE, Vector2i.ONE * (data.size - 2))


static func _strip(data: MapData, area: Rect2i, kind: CellType) -> void:
	var first := _scaled(data, area.position)
	var last := _scaled(data, area.end - Vector2i.ONE)
	for z in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			data.set_cell(x, z, kind)

static func is_solid(kind: int) -> bool:
	return kind in [CellType.BOUNDARY, CellType.BRICK, CellType.CRATE, CellType.ROCK,
		CellType.TREE, CellType.EXPLOSIVE, CellType.STRUCTURE, CellType.GATE, CellType.CLIFF]


static func terrain_at(data: MapData, cell: Vector2i) -> Terrain:
	if data.get_cell(cell.x, cell.y) == CellType.DIRT:
		return Terrain.ROAD
	if cell.distance_to(_scaled(data, FOREST_CENTER)) < data.size * 0.20:
		return Terrain.FOREST
	if cell.distance_to(_scaled(data, ROCKY_CENTER)) < data.size * 0.19:
		return Terrain.ROCKY
	return Terrain.GRASS


static func _road(data: MapData, waypoints: Array[Vector2], width: float, kind := CellType.DIRT) -> void:
	var curve := Curve2D.new()
	for i in range(waypoints.size()):
		var previous := waypoints[maxi(0, i - 1)]
		var following := waypoints[mini(waypoints.size() - 1, i + 1)]
		var tangent := (following - previous) * 0.16
		curve.add_point(waypoints[i], -tangent, tangent)
	curve.bake_interval = 0.5
	var radius := maxi(1, roundi(width * data.size / 80.0))
	for point in curve.get_baked_points():
		var center := _scaled(data, Vector2i(point.round()))
		for dz in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				var cell := center + Vector2i(dx, dz)
				if dx * dx + dz * dz <= radius * radius + 1 and data.get_cell(cell.x, cell.y) == CellType.GRASS:
					data.set_cell(cell.x, cell.y, kind)


static func _place_terrain(data: MapData, rng: RandomNumberGenerator) -> void:
	var reserved := {data.player_spawn: true}
	for patrol in data.enemy_patrols:
		for cell in patrol:
			reserved[cell] = true
	for pickup in data.pickup_spawns:
		reserved[pickup["cell"]] = true

	# Forest islands favor trees and understory. Rocky ridges alternate with clear saddles.
	for anchor: Vector2i in [Vector2i(9, 24), Vector2i(17, 28), Vector2i(21, 32),
			Vector2i(9, 34), Vector2i(20, 24), Vector2i(25, 22), Vector2i(8, 43),
			Vector2i(20, 42), Vector2i(25, 57), Vector2i(53, 52), Vector2i(44, 16),
			Vector2i(9, 12), Vector2i(16, 9), Vector2i(26, 10), Vector2i(51, 11),
			Vector2i(34, 37), Vector2i(39, 31), Vector2i(59, 69), Vector2i(72, 62)]:
		_grow_cluster(data, _scaled(data, anchor), reserved, rng, false)
	for anchor: Vector2i in [Vector2i(61, 47), Vector2i(65, 45), Vector2i(69, 46),
			Vector2i(67, 51), Vector2i(62, 54), Vector2i(72, 39), Vector2i(58, 55),
			Vector2i(55, 49), Vector2i(54, 27), Vector2i(27, 43)]:
		_grow_cluster(data, _scaled(data, anchor), reserved, rng, true)


static func _grow_cluster(data: MapData, anchor: Vector2i, reserved: Dictionary,
		rng: RandomNumberGenerator, rocky: bool) -> void:
	var candidates: Array[Vector2i] = [anchor]
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var cell := anchor + Vector2i(dx, dz)
			if cell != anchor:
				candidates.append(cell)
	var patch: Array[Vector2i] = []
	var target_size := rng.randi_range(4, 8)
	while not candidates.is_empty() and patch.size() < target_size:
		var index := rng.randi_range(0, candidates.size() - 1)
		var cell := candidates[index]
		candidates.remove_at(index)
		if cell.distance_squared_to(anchor) > 13 or patch.has(cell):
			continue
		if not _terrain_candidate(data, cell, reserved):
			continue
		patch.append(cell)
		if patch.size() == 1:
			candidates.clear()
		candidates.append_array([cell + Vector2i.LEFT, cell + Vector2i.RIGHT,
			cell + Vector2i.UP, cell + Vector2i.DOWN])
	if patch.size() < 3:
		return
	var axis := Vector2i.RIGHT if rng.randf() < 0.5 else Vector2i.DOWN
	for i in range(patch.size()):
		var cell := patch[i]
		var offset := cell - patch[0]
		var cross_offset := offset.y if axis == Vector2i.RIGHT else offset.x
		var kind := CellType.BUSH
		# One-axis rock ribs create hard cover with traversable ends.
		if rocky and i < 5 and absi(cross_offset) <= 1:
			kind = CellType.ROCK
		elif not rocky and (i == 0 or i == 4):
			kind = CellType.TREE
		elif i % 3 != 1:
			kind = CellType.DENSE_BUSH
		data.set_cell(cell.x, cell.y, kind)
	data.terrain_clusters.append(patch)


static func _terrain_candidate(data: MapData, cell: Vector2i, reserved: Dictionary) -> bool:
	if data.get_cell(cell.x, cell.y) != CellType.GRASS:
		return false
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var neighbor := cell + Vector2i(dx, dz)
			var kind := data.get_cell(neighbor.x, neighbor.y)
			if reserved.has(neighbor) or kind not in [CellType.GRASS, CellType.DIRT]:
				return false
	return true
