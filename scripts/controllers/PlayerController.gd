class_name PlayerController
extends Node

## Steers the turret toward the cursor and fires along the barrel.

@export var tank: BaseTank
@export var auto_focus_enabled: bool = true
@export var auto_focus_radius: float = 16.0
@export var auto_fire_enabled: bool = true

var locked_target: BaseTank = null
var _lock_marker: Sprite3D

var intro_focus_limit := INF
var _cursor_position: Vector2

var _manual_control: bool = false
var _manual_move: Vector2 = Vector2.ZERO
var _manual_aim_world: Vector3 = Vector3.ZERO
var _manual_firing: bool = false


func _ready() -> void:
	if tank == null:
		tank = get_parent() as BaseTank
	_cursor_position = get_viewport().get_mouse_position()

	_lock_marker = Sprite3D.new()
	_lock_marker.texture = preload("res://assets/ui/icon_tactical_auto_lock.png")
	_lock_marker.pixel_size = 0.020
	_lock_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_lock_marker.hide()
	add_child(_lock_marker)


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		_cursor_position = get_viewport().get_mouse_position()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_cursor_position = event.position


func set_manual_input(move_dir: Vector2, aim_world: Vector3, firing: bool) -> void:
	_manual_control = true
	_manual_move = move_dir
	_manual_aim_world = aim_world
	_manual_firing = firing


func clear_manual_input() -> void:
	_manual_control = false
	_manual_firing = false


func _unhandled_input(event: InputEvent) -> void:
	if tank == null or not tank.is_alive() or get_tree().paused:
		return
	if event.is_action_pressed("ability_1"):
		trigger_ability(0)
	elif event.is_action_pressed("ability_2"):
		trigger_ability(1)


func trigger_ability(slot: int) -> Dictionary:
	if tank == null or tank.ability_component == null:
		return {"ok": false, "reason": "unavailable", "message": ""}
	return tank.ability_component.try_activate(slot)


func _physics_process(delta: float) -> void:
	if tank == null or not tank.is_alive():
		return

	var move_dir := Vector2.ZERO
	if _manual_control:
		move_dir = _manual_move
	else:
		move_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	tank.movement_component.move(move_dir, delta)

	locked_target = null
	_lock_marker.hide()
	if _manual_control:
		tank.weapon_component.aim_turret_at(_manual_aim_world, delta)
		if _manual_firing:
			tank.weapon_component.fire()
		return

	var camera := get_viewport().get_camera_3d() as GameCamera
	if camera == null:
		return
	var aim_point := camera.screen_to_plane(_cursor_position, tank.turret.global_position.y)
	tank.weapon_component.aim_turret_at(aim_point, delta, true)
	if Input.is_action_pressed("shoot"):
		tank.weapon_component.fire()
	elif auto_focus_enabled:
		var target := _target_along_barrel()
		locked_target = target as BaseTank
		_update_lock_marker()
		if target != null and auto_fire_enabled:
			tank.weapon_component.fire()


func _update_lock_marker() -> void:
	if not is_instance_valid(locked_target):
		return
	var npc := locked_target.get_node_or_null("NPCController") as NPCController
	if npc != null and npc.is_showing_aim_warning():
		return
	_lock_marker.global_position = locked_target.global_position + Vector3.UP * 0.68
	_lock_marker.show()


func _target_along_barrel() -> Node3D:
	var origin := tank.turret.global_position
	var distance := minf(auto_focus_radius, intro_focus_limit)
	var arena := tank.get_parent().get_parent() as Arena
	if arena != null and arena.layout_id == 1 and arena.terrain_for(tank) == MapGenerator.CellType.HAZARD:
		distance *= 0.55
	var destination := origin + tank.weapon_component.get_aim_direction() * distance
	var ray := PhysicsRayQueryParameters3D.create(origin, destination, 7, [tank.get_rid()])
	var hit := tank.get_world_3d().direct_space_state.intersect_ray(ray)
	var target: Object = hit.get("collider")
	if target is BaseTank and target.is_in_group("enemy") and target.is_alive():
		if arena == null or not arena.is_concealed(target) or origin.distance_squared_to(target.global_position) <= 16.0:
			return target
	if intro_focus_limit == INF and target is DestructibleObstacle and target.health_component.is_alive():
		if hit.position.distance_squared_to(origin) <= 9.0:
			return target
	return null
