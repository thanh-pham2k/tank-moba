class_name PlayerController
extends Node

## Reads WASD movement, automatic targeting, and manual mouse fire.

@export var tank: BaseTank
@export var auto_focus_enabled: bool = true
@export var auto_focus_radius: float = 16.0
@export var auto_fire_enabled: bool = true

var locked_target: BaseTank = null

var intro_focus_limit := INF

var _manual_control: bool = false
var _manual_move: Vector2 = Vector2.ZERO
var _manual_aim_world: Vector3 = Vector3.ZERO
var _has_manual_aim: bool = false
var _manual_firing: bool = false


func _ready() -> void:
	if tank == null:
		tank = get_parent() as BaseTank


func set_manual_input(move_dir: Vector2, aim_world: Vector3, firing: bool) -> void:
	_manual_control = true
	_manual_move = move_dir
	_manual_aim_world = aim_world
	_has_manual_aim = true
	_manual_firing = firing


func clear_manual_input() -> void:
	_manual_control = false
	_has_manual_aim = false
	_manual_firing = false


func _physics_process(delta: float) -> void:
	if tank == null or not tank.is_alive():
		return

	var move_dir := Vector2.ZERO
	if _manual_control:
		move_dir = _manual_move
	else:
		move_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	tank.movement_component.move(move_dir, delta)

	var manual_fire := Input.is_action_pressed("shoot")
	locked_target = null
	if _manual_control and _has_manual_aim:
		tank.weapon_component.aim_turret_at(_manual_aim_world, delta)
	else:
		if auto_focus_enabled and not manual_fire:
			locked_target = _find_nearest_enemy(minf(auto_focus_radius, intro_focus_limit))
		if locked_target != null:
			tank.weapon_component.aim_turret_at(locked_target.global_position, delta, true)
		else:
			var aim_pos := _get_mouse_world_position()
			if aim_pos != Vector3.INF:
				tank.weapon_component.aim_turret_at(aim_pos, delta, true)

	var wants_fire := _manual_firing if _manual_control else (manual_fire or (auto_fire_enabled and locked_target != null))
	if wants_fire:
		tank.weapon_component.fire()


func _find_nearest_enemy(max_radius: float) -> BaseTank:
	if tank == null:
		return null
	var best: BaseTank = null
	var best_dist_sq := max_radius * max_radius
	for node in get_tree().get_nodes_in_group("enemy"):
		if node is BaseTank and is_instance_valid(node) and node.is_alive():
			var d_sq := tank.global_position.distance_squared_to(node.global_position)
			if d_sq <= best_dist_sq and _can_target(node):
				best_dist_sq = d_sq
				best = node
	return best


func _can_target(enemy: BaseTank) -> bool:
	var arena := tank.get_parent().get_parent() as Arena
	if arena != null and arena.is_concealed(enemy) and tank.global_position.distance_squared_to(enemy.global_position) > 16.0:
		return false
	var origin := tank.turret.global_position
	var destination := enemy.global_position + Vector3.UP * 0.42
	var ray := PhysicsRayQueryParameters3D.create(origin, destination, 7, [tank.get_rid()])
	var hit := tank.get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.is_empty() or hit.get("collider") == enemy


func _get_mouse_world_position() -> Vector3:
	var viewport := get_viewport()
	if viewport == null:
		return Vector3.INF
	var cam := viewport.get_camera_3d()
	if cam == null:
		return Vector3.INF

	var mouse_pos := viewport.get_mouse_position()
	if cam is GameCamera:
		return cam.screen_to_plane(mouse_pos, tank.turret.global_position.y)
	var ray_origin := cam.project_ray_origin(mouse_pos)
	var ray_dir := cam.project_ray_normal(mouse_pos)
	if absf(ray_dir.y) < 0.0001:
		return Vector3.INF

	var t := (0.42 - ray_origin.y) / ray_dir.y
	if t < 0.0:
		return Vector3.INF
	return ray_origin + ray_dir * t
