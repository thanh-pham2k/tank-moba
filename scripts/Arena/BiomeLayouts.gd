extends RefCounted

# Coarse design stamps at 5 world units per cell. Physics and navigation
# still use the arena's 1-unit grid. S = spawn, E = patrol, B = boss yard.
const LAYOUTS := [
	[],
	[
		"................", "..rrrrrrrr.BBBB.", "..r.....##.BBBB.", "..r.E.C.##......",
		"..r.............", "..rrr...E.......", "....r.C.....r#..", "....r....M..r#..",
		"....r.......r...", "..C..r.....Er...", "..#...r.....r...", "..#....r...rC#..",
		".....#..E.rr....", "..S.rrrrrr......", "................", "................",
	],
	[
		"................", ".........BBBB...", "...##....BBBB...", "................",
		"..rr.....E..rr..", "..r...CC.....r..", "..r..........r..", "..E....C.....E..",
		"..r..........r..", "..r.C.....C..r..", "..r..........r..", "...rr..E...rr...",
		"....rr....rr....", ".......S........", "................", "................",
	],
	[
		"................", "...........BBBB.", "..##.......BBBB.", "..##...E........",
		"......rrr.......", "....#.....##.r..", "....#.....##.r..", "..E.>>>>.X...r..",
		".........E...r..", "..r.AAAA.....r..", "..r.AAAA.X...E..", "..r.....rr...r..",
		"..r..........r..", "..S.............", "................", "................",
	],
	[
		"................", "..........BBBB..", "..C....E..BBBB..", "................",
		"................", "..E.............", "................", "................",
		"......C.....E...", "................", "................", "..........C#....",
		"........E.......", "..S.............", "................", "................",
	],
	[
		"................", "...##....BBBB...", "...#.....BBBB...", "................",
		"..E.rrr.E.rrr...", "..###..r..##....", "..#.#..r...##...", ".......r........",
		"..rrr..r..E.r...", "..###+.r..###...", "..##...r....#...", ".......r........",
		"..E.rrrrrrrr....", "..S....r........", "................", "................",
	],
	[
		"................", "......BBBB......", "...rr.BBBB.#....", "...r..E....#....",
		"...r.......rr...", "...r........r...", "...rr.......r...", "....r..mmm..E...",
		".##.r..mmm......", "....r.......##..", "...E............", "...r..mmmm.E....",
		"...rr......rr...", ".....S..........", "................", "................",
	],
	[
		"................", ".....BBBBBB.....", ".....BBBBBB.....", "...A........A...",
		"...A..E.....A...", "...A........A...", "...AAAAGGAAAA...", "..E..........E..",
		"..r..T....T..r..", "..r..........r..", "..r..##.##...r..", ".....##.##......",
		".......E........", ".......S........", "................", "................",
	],
]

# Ground, alternate ground, hazard and road colors.
const PALETTES := [
	[],
	[Color("#b68145"), Color("#a26039"), Color("#d4a46a"), Color("#d4aa6b")],
	[Color("#b8cce1"), Color("#a1c6db"), Color("#66b7e8"), Color("#e5edf6")],
	[Color("#555b62"), Color("#75808a"), Color("#b38b36"), Color("#8b929b")],
	[Color("#383039"), Color("#5b4849"), Color("#f85a1d"), Color("#7b6c67")],
	[Color("#767473"), Color("#a59b89"), Color("#686364"), Color("#484e57")],
	[Color("#62653b"), Color("#454b31"), Color("#81a531"), Color("#a59770")],
	[Color("#555c6a"), Color("#747d88"), Color("#b78039"), Color("#aaa494")],
]

# Cover tint keeps stone, snow banks and steel silhouettes distinct across maps.
const COVER_TINTS := [
	Color.WHITE, Color("#b47952"), Color("#a1ccd9"), Color("#687987"),
	Color("#584c56"), Color("#9b9590"), Color("#6c7350"), Color("#748296"),
]

static func generate(layout_id: int, map_size: int, enemy_count: int, seed_value: int) -> MapGenerator.MapData:
	var data := MapGenerator.MapData.new()
	data.size = maxi(24, map_size)
	data.grid.resize(data.size * data.size)
	data.grid.fill(MapGenerator.CellType.GRASS)
	var rows: Array = LAYOUTS[layout_id]
	var stride := float(data.size) / rows.size()
	var supply_cells: Array[Vector2i] = []
	for row in range(rows.size()):
		var line: String = rows[row]
		for column in range(line.length()):
			var symbol := line[column]
			var origin := Vector2i(int(column * stride), int(row * stride))
			var end := Vector2i(int((column + 1) * stride), int((row + 1) * stride))
			var center := Vector2i(Vector2(origin + end) * 0.5)
			match symbol:
				"S":
					data.player_spawn = center
				"E", "T":
					data.enemy_spawns.append(center)
					if symbol == "T":
						data.fixed_patrols[center] = true
				"B":
					var stamp := Rect2i(origin, end - origin)
					data.encounter_yard = stamp if not data.encounter_yard.has_area() else data.encounter_yard.merge(stamp)
				"C":
					_stamp_cliff(data, origin, end)
				"#", "+", "M", "X", "A", "G":
					var kind := MapGenerator.CellType.ROCK
					if symbol == "+" and layout_id == 5:
						kind = MapGenerator.CellType.GATE
					elif symbol == "+" or (symbol == "#" and layout_id == 5):
						kind = MapGenerator.CellType.BRICK
					elif symbol == "M":
						kind = MapGenerator.CellType.MINE
					elif symbol == "X":
						kind = MapGenerator.CellType.EXPLOSIVE
					elif symbol == "A":
						kind = MapGenerator.CellType.STRUCTURE
					elif symbol == "G":
						kind = MapGenerator.CellType.GATE
					if symbol in ["M", "X"]:
						data.set_cell(center.x, center.y, kind)
					else:
						var depth := 1
						if symbol == "A" or (symbol == "#" and layout_id in [3, 5, 7]):
							depth = clampi(roundi(3.0 * stride / 5.0), 1, end.y - origin.y)
						var start_y := clampi(center.y - floori(depth * 0.5), origin.y, end.y - depth)
						for x in range(origin.x, end.x):
							for y in range(start_y, start_y + depth):
								data.set_cell(x, y, kind)
					if symbol == "#" and layout_id == 6:
						data.set_cell(center.x, center.y + 1, MapGenerator.CellType.DENSE_BUSH)
						data.set_cell(center.x + 1, center.y + 1, MapGenerator.CellType.BUSH)
				"r":
					supply_cells.append(center)
			var surface := MapGenerator.CellType.GRASS
			match symbol:
				"r", "B":
					surface = MapGenerator.CellType.DIRT
				"~":
					surface = MapGenerator.CellType.HAZARD
				"m":
					surface = MapGenerator.CellType.MUD
				">":
					surface = MapGenerator.CellType.CONVEYOR
			if surface != MapGenerator.CellType.GRASS:
				for y in range(origin.y, end.y):
					for x in range(origin.x, end.x):
						data.set_cell(x, y, surface)
	for i in range(data.size):
		data.set_cell(i, 0, MapGenerator.CellType.BOUNDARY)
		data.set_cell(i, data.size - 1, MapGenerator.CellType.BOUNDARY)
		data.set_cell(0, i, MapGenerator.CellType.BOUNDARY)
		data.set_cell(data.size - 1, i, MapGenerator.CellType.BOUNDARY)
	_shape_routes(layout_id, data)
	while data.enemy_spawns.size() >= enemy_count and not data.enemy_spawns.is_empty():
		var index := data.enemy_spawns.size() - 1
		while index > 0 and data.fixed_patrols.has(data.enemy_spawns[index]):
			index -= 1
		data.enemy_spawns.remove_at(index)
	for spawn in data.enemy_spawns:
		var route: Array[Vector2i] = [spawn]
		if not data.fixed_patrols.has(spawn):
			for offset: Vector2i in [Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP]:
				var point := spawn + offset
				if not MapGenerator.is_solid(data.get_cell(point.x, point.y)):
					route.append(point)
				if route.size() == 3:
					break
		data.enemy_patrols.append(route)
	var encounter := data.encounter_yard.get_center()
	data.boss_spawn = encounter
	if enemy_count > 0:
		data.enemy_spawns.append(encounter)
		var boss_route: Array[Vector2i] = [encounter, encounter + Vector2i(-3, 0)]
		data.enemy_patrols.append(boss_route)
	# The high-value pickup rewards crossing the lava channel on the deck.
	if layout_id == 4:
		supply_cells.append(Vector2i(Vector2(55, 41) * data.size / 80.0))
	for cell in supply_cells:
		if cell.distance_to(data.player_spawn) > 10.0 and cell.distance_to(encounter) > 8.0:
			data.pickup_spawns.append({"cell": cell, "kind": EnergyType.Kind.MULTI_SHOT})
			break
	data.pickup_spawns.append_array([
		{"cell": data.player_spawn + Vector2i(0, -3), "kind": EnergyType.Kind.RAPID_FIRE},
		{"cell": data.player_spawn + Vector2i(3, 0), "kind": EnergyType.Kind.MOVE_SPEED},
		{"cell": encounter + Vector2i(0, 4), "kind": EnergyType.Kind.REPAIR},
	])
	# A retreat onto firm ground gives tanks a recovery option before the main yard.
	if layout_id in [2, 6]:
		var shore := Vector2(19, 37) if layout_id == 2 else Vector2(48, 37)
		var repair := Vector2i(shore * data.size / 80.0)
		data.pickup_spawns.append({"cell": repair, "kind": EnergyType.Kind.REPAIR})
	decorate(layout_id, data, seed_value)
	return data


static func _shape_routes(layout_id: int, data: MapGenerator.MapData) -> void:
	match layout_id:
		1:
			_stamp_surface(data, MapGenerator.CellType.HAZARD, PackedVector2Array([
				Vector2(44, 30), Vector2(47, 34), Vector2(47, 39), Vector2(49, 43),
				Vector2(44, 46), Vector2(38, 45), Vector2(34, 41), Vector2(36, 37),
				Vector2(40, 35), Vector2(41, 31),
			]))
			for position: Vector2 in [Vector2(50, 36), Vector2(51, 40)]:
				var mine := Vector2i(position * data.size / 80.0)
				data.set_cell(mine.x, mine.y, MapGenerator.CellType.MINE)
			MapGenerator._road(data, [Vector2(12, 67), Vector2(21, 64), Vector2(33, 51),
				Vector2(46, 43), Vector2(57, 33), Vector2(66, 25), Vector2(67, 13)], 2.5)
		2:
			_stamp_surface(data, MapGenerator.CellType.HAZARD, PackedVector2Array([
				Vector2(27, 29), Vector2(34, 26), Vector2(44, 27), Vector2(51, 29),
				Vector2(55, 35), Vector2(56, 40), Vector2(52, 46), Vector2(44, 49),
				Vector2(33, 50), Vector2(26, 47), Vector2(22, 42), Vector2(22, 35),
			]))
			MapGenerator._road(data, [Vector2(37, 68), Vector2(23, 61), Vector2(17, 48),
				Vector2(16, 25), Vector2(28, 17), Vector2(48, 13), Vector2(58, 12)], 2.5)
		4:
			# A single meander sets the opposite banks and intersects the steel deck.
			MapGenerator._road(data, [Vector2(19, 14), Vector2(24, 24), Vector2(36, 27),
				Vector2(45, 33), Vector2(49, 43), Vector2(53, 49), Vector2(64, 54),
				Vector2(69, 64)], 3.4, MapGenerator.CellType.HAZARD)
			_stamp_bridge(data, Vector2(40, 41), Vector2(57, 41), 2.4)
			MapGenerator._road(data, [Vector2(12, 67), Vector2(25, 56), Vector2(30, 46),
				Vector2(40, 41)], 2.6)
			MapGenerator._road(data, [Vector2(57, 41), Vector2(65, 35), Vector2(66, 21),
				Vector2(61, 12)], 2.6)
		5:
			MapGenerator._road(data, [Vector2(12, 66), Vector2(7, 54), Vector2(7, 31),
				Vector2(9, 23), Vector2(23, 18), Vector2(38, 18)], 2.4)
			MapGenerator._road(data, [Vector2(67, 65), Vector2(72, 54), Vector2(72, 28),
				Vector2(68, 18), Vector2(62, 13)], 2.4)
			# Central roundabout connects the two building frontages.
			for x in range(data.size):
				for y in range(data.size):
					var cell := Vector2(x, y) * 80.0 / data.size
					var distance := cell.distance_to(Vector2(38, 37))
					var kind := data.get_cell(x, y)
					if distance <= 3.6 and kind == MapGenerator.CellType.DIRT:
						data.set_cell(x, y, MapGenerator.CellType.GRASS)
					elif distance > 3.6 and distance < 8.5 and kind == MapGenerator.CellType.GRASS:
						data.set_cell(x, y, MapGenerator.CellType.DIRT)
			var island := Vector2i(Vector2(38, 37) * data.size / 80.0)
			data.set_cell(island.x, island.y, MapGenerator.CellType.TREE)
			data.set_cell(island.x + 1, island.y, MapGenerator.CellType.BUSH)
		6:
			_stamp_surface(data, MapGenerator.CellType.HAZARD, PackedVector2Array([
				Vector2(23, 23), Vector2(30, 21), Vector2(37, 24), Vector2(46, 24),
				Vector2(48, 29), Vector2(43, 36), Vector2(35, 35), Vector2(31, 39),
				Vector2(23, 35), Vector2(20, 29),
			]))
			_stamp_surface(data, MapGenerator.CellType.HAZARD, PackedVector2Array([
				Vector2(33, 45), Vector2(40, 43), Vector2(44, 45), Vector2(50, 42),
				Vector2(55, 49), Vector2(54, 55), Vector2(49, 58), Vector2(40, 56), Vector2(32, 51),
			]))
			_stamp_bridge(data, Vector2(27, 27), Vector2(43, 35), 2.0)
			_stamp_bridge(data, Vector2(43, 35), Vector2(48, 39), 2.0)
			MapGenerator._road(data, [Vector2(48, 39), Vector2(55, 43), Vector2(62, 49),
				Vector2(67, 61)], 2.0)
		7:
			MapGenerator._road(data, [Vector2(40, 67), Vector2(40, 51), Vector2(40, 33)], 2.5)
			MapGenerator._road(data, [Vector2(40, 31), Vector2(40, 24), Vector2(40, 13)], 2.5)


static func _stamp_bridge(data: MapGenerator.MapData, start: Vector2, end: Vector2, radius: float) -> void:
	for y in range(1, data.size - 1):
		for x in range(1, data.size - 1):
			var cell := Vector2(x, y) * 80.0 / data.size
			var nearest := Geometry2D.get_closest_point_to_segment(cell, start, end)
			if cell.distance_squared_to(nearest) <= radius * radius and not MapGenerator.is_solid(data.get_cell(x, y)):
				data.set_cell(x, y, MapGenerator.CellType.BRIDGE)


static func _stamp_cliff(data: MapGenerator.MapData, origin: Vector2i, end: Vector2i) -> void:
	var center := Vector2(origin + end - Vector2i.ONE) * 0.5
	var radius := Vector2(end - origin) * Vector2(0.51, 0.43)
	for y in range(origin.y, end.y):
		for x in range(origin.x, end.x):
			if ((Vector2(x, y) - center) / radius).length_squared() <= 1.0:
				data.set_cell(x, y, MapGenerator.CellType.CLIFF)


static func _stamp_surface(data: MapGenerator.MapData, kind: MapGenerator.CellType, outline: PackedVector2Array) -> void:
	for y in range(1, data.size - 1):
		for x in range(1, data.size - 1):
			var point := Vector2(x, y) * 80.0 / data.size
			if data.get_cell(x, y) == MapGenerator.CellType.GRASS and Geometry2D.is_point_in_polygon(point, outline):
				data.set_cell(x, y, kind)


static func decorate(layout_id: int, data: MapGenerator.MapData, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + layout_id * 1009
	# Cluster cover along perimeter lanes and on safe ground around landmarks.
	var reserved := data.enemy_spawns.duplicate()
	for route: Array in data.enemy_patrols:
		reserved.append_array(route)
	reserved.append(data.player_spawn)
	reserved.append(data.boss_spawn)
	for pickup: Dictionary in data.pickup_spawns:
		reserved.append(pickup.cell)
	var size := data.size
	for index in range(70):
		var center := Vector2i(rng.randi_range(3, size - 4), rng.randi_range(3, size - 4))
		if center.x > 11 and center.x < size - 12 and center.y > 11 and center.y < size - 12 and index >= 20:
			continue
		var clear := true
		for point in reserved:
			if center.distance_squared_to(point) < 36:
				clear = false
				break
		if not clear:
			continue
		var nearby_cover := 0
		for offset: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var probe := center + offset
			if data.get_cell(probe.x, probe.y) != MapGenerator.CellType.GRASS:
				nearby_cover += 1
		if nearby_cover > 0:
			continue
		var type := MapGenerator.CellType.ROCK
		if layout_id in [3, 5, 7] and index % 3 == 0:
			type = MapGenerator.CellType.CRATE
		elif layout_id == 6 and index % 3 != 0:
			type = MapGenerator.CellType.BUSH
		data.set_cell(center.x, center.y, type)
		if index % 2 == 0 and type == MapGenerator.CellType.ROCK:
			data.set_cell(center.x + 1, center.y, type)
