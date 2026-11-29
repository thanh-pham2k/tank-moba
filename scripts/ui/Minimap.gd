class_name Minimap
extends Control

## Top-left tactical minimap rendering terrain, destructibles, pickups, enemies, and player.

const BIOMES := preload("res://scripts/Arena/BiomeLayouts.gd")
const FINAL_ENEMY := preload("res://assets/ui/icon_map_final_enemy.png")
const ENEMY_CONTACT := preload("res://assets/ui/icon_map_enemy_contact.png")
const ENERGY_CONTACT := preload("res://assets/ui/icon_map_energy_contact.png")
const PLAYER_HEADING := preload("res://assets/ui/icon_map_player_heading.png")

@export var enemy_reveal_radius := 19.0
@export var energy_reveal_radius := 15.0
@export var reveal_last_enemy := true

var _arena: Arena
var _bg_texture: ImageTexture
var _map_size: int = 80


func set_arena(arena_ref: Arena) -> void:
	if is_instance_valid(_arena) and _arena.navigation_updated.is_connected(_rebuild_static_map):
		_arena.navigation_updated.disconnect(_rebuild_static_map)
	_arena = arena_ref
	if _arena != null:
		_map_size = _arena.map_size
		_rebuild_static_map()
		if not _arena.navigation_updated.is_connected(_rebuild_static_map):
			_arena.navigation_updated.connect(_rebuild_static_map)
	queue_redraw()


func _process(_delta: float) -> void:
	if _arena != null and is_instance_valid(_arena):
		queue_redraw()


func _rebuild_static_map() -> void:
	if _arena == null or _arena.get_map_data() == null:
		return
	var data := _arena.get_map_data()
	_map_size = data.size
	var img := Image.create(_map_size, _map_size, false, Image.FORMAT_RGBA8)

	var palette: Array = BIOMES.PALETTES[_arena.layout_id]
	for z in range(_map_size):
		for x in range(_map_size):
			var c := data.get_cell(x, z)
			var col := Color(0.16, 0.36, 0.18, 0.92) # Grass
			if not palette.is_empty():
				col = palette[0].darkened(0.18)
			match c:
				MapGenerator.CellType.DIRT:
					col = Color(0.46, 0.36, 0.22, 0.92) if palette.is_empty() else palette[3]
				MapGenerator.CellType.BRIDGE:
					col = Color("#caba98")
				MapGenerator.CellType.MUD:
					col = palette[1]
				MapGenerator.CellType.HAZARD, MapGenerator.CellType.CONVEYOR:
					col = palette[2]
				MapGenerator.CellType.MINE, MapGenerator.CellType.EXPLOSIVE:
					col = Color("#ffd35c")
				MapGenerator.CellType.BOUNDARY:
					col = Color(0.10, 0.12, 0.16, 1.0)
				MapGenerator.CellType.ROCK:
					col = Color(0.38, 0.42, 0.46, 1.0)
				MapGenerator.CellType.STRUCTURE:
					col = Color("#323b48")
				MapGenerator.CellType.CLIFF:
					col = BIOMES.COVER_TINTS[_arena.layout_id].darkened(0.23)
				MapGenerator.CellType.DENSE_BUSH:
					col = Color(0.28, 0.49, 0.30)
				MapGenerator.CellType.TREE:
					col = Color(0.08, 0.23, 0.14)
				MapGenerator.CellType.BRICK:
					col = Color(0.76, 0.36, 0.18)
				MapGenerator.CellType.GATE:
					col = Color("#d99b45")
				MapGenerator.CellType.CRATE:
					col = Color(0.66, 0.46, 0.24)
			img.set_pixel(x, z, col)


	_bg_texture = ImageTexture.create_from_image(img)


func _world_to_minimap(pos: Vector3) -> Vector2:
	if _arena == null:
		return Vector2.ZERO
	var half := float(_map_size) * 0.5
	var nx := clampf((pos.x + half) / float(_map_size), 0.0, 1.0)
	var nz := clampf((pos.z + half) / float(_map_size), 0.0, 1.0)
	return Vector2(nx * size.x, nz * size.y)


func _draw() -> void:
	# Outer frame
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.08, 0.10, 0.85), true)

	if _bg_texture != null:
		draw_texture_rect(_bg_texture, Rect2(Vector2.ZERO, size), false)

	if _arena == null or not is_instance_valid(_arena):
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.7, 0.8, 0.9, 0.8), false, 2.0)
		return

	# Draw Energy Pickups
	if _arena.pickups_root != null:
		for p in _arena.pickups_root.get_children():
			if p is EnergyPickup and _within_range(p.global_position, energy_reveal_radius):
				var mp := _world_to_minimap(p.global_position)
				var pcol: Color = p.energy_type.color if p.energy_type != null else Color.YELLOW
				draw_texture_rect(ENERGY_CONTACT, Rect2(mp - Vector2.ONE * 3, Vector2.ONE * 6), false, pcol)

	# Draw Enemy Tanks (Red)
	for e in _arena.enemy_tanks:
		if is_instance_valid(e) and e.is_alive():
			var reveal := reveal_last_enemy and _arena.get_alive_enemy_count() == 1
			if not reveal and (_arena.is_concealed(e) or not _within_range(e.global_position, enemy_reveal_radius)):
				continue
			var me := _world_to_minimap(e.global_position)
			var extent := 12.0 if reveal else 8.0
			draw_texture_rect(FINAL_ENEMY if reveal else ENEMY_CONTACT, Rect2(me - Vector2.ONE * extent * 0.5, Vector2.ONE * extent), false)

	# Draw Player Tank (Blue/Cyan) + Aim Line
	if _arena.player_tank != null and is_instance_valid(_arena.player_tank) and _arena.player_tank.is_alive():
		var mp := _world_to_minimap(_arena.player_tank.global_position)
		var aim := _arena.player_tank.weapon_component.get_aim_direction()
		draw_line(mp, mp + Vector2(aim.x, aim.z) * 10.0, Color(0.55, 0.9, 1.0, 1.0), 2.0)
		var hull_direction := -_arena.player_tank.chassis_visual.global_basis.z
		draw_set_transform(mp, Vector2(hull_direction.x, hull_direction.z).angle() + PI * 0.5)
		draw_texture_rect(PLAYER_HEADING, Rect2(-5, -5, 10, 10), false)
		draw_set_transform(Vector2.ZERO)

	# Draw Camera viewport box
	if _arena.camera != null:
		var view := _arena.camera.ground_view()
		var tl := _world_to_minimap(Vector3(view.position.x, 0.0, view.position.y))
		var br := _world_to_minimap(Vector3(view.end.x, 0.0, view.end.y))
		draw_rect(Rect2(tl, br - tl), Color(1.0, 1.0, 1.0, 0.65), false, 1.0)

	# Crisp steel-navy double border
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101c2e"), false, 3.0)
	draw_rect(Rect2(Vector2(1.5, 1.5), size - Vector2(3.0, 3.0)), Color("#47658f"), false, 1.5)


func _within_range(pos: Vector3, radius: float) -> bool:
	var player := _arena.player_tank
	return is_instance_valid(player) and player.global_position.distance_squared_to(pos) <= radius * radius
