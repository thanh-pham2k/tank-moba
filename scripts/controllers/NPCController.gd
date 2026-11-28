class_name NPCController
extends Node

## Tactical NPC AI with states, AStarGrid2D pathfinding, LOS checks, and stuck recovery.

enum AIState {
	IDLE,
	PATROL,
	DETECT,
	CHASE,
	AIM,
	ATTACK,
	REPOSITION,
	RETREAT,
	SEARCH,
	DESTROYED,
}

@export var tank: BaseTank
var stationary := false

@export var detection_radius: float = 17.0
@export var attack_range: float = 12.0
@export var preferred_min_range: float = 5.5
@export var concealment_detection_range := 4.0
@export var aim_delay: float = 0.35
@export var patrol_speed_ratio: float = 0.60

var state: AIState = AIState.PATROL
var _arena: Arena
var _patrol_points: Array[Vector3] = []
var _patrol_index: int = 0
var _path: Array[Vector3] = []
var _path_index: int = 0
var _path_recalc_timer: float = 0.0
var _last_known_player_pos: Vector3 = Vector3.ZERO
var _aim_time := 0.0
var _path_goal := Vector3.INF
var _search_timer: float = 0.0
var _strafe_sign: float = 1.0
var _strafe_timer: float = 0.0
var _stuck_timer: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO
var _reposition_timer: float = 0.0
var _intro_warning: Sprite3D


func _ready() -> void:
	if tank == null:
		tank = get_parent() as BaseTank
	_strafe_sign = 1.0 if (randi() % 2 == 0) else -1.0
	_strafe_timer = randf_range(1.5, 2.8)
	if tank != null:
		_last_pos = tank.global_position
		tank.died.connect(func(_t):
			state = AIState.DESTROYED
			if _intro_warning != null:
				_intro_warning.hide()
		)


func enable_intro_warning() -> void:
	detection_radius = 8.0
	attack_range = 5.5
	aim_delay = 0.85
	_intro_warning = Sprite3D.new()
	_intro_warning.texture = preload("res://assets/ui/icon_tactical_aim_warning.png")
	_intro_warning.pixel_size = 0.010
	_intro_warning.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_intro_warning.position = Vector3(0.0, 1.5, 0.0)
	_intro_warning.hide()
	tank.add_child(_intro_warning)

func is_showing_aim_warning() -> bool:
	return _intro_warning != null and _intro_warning.visible



func set_arena(arena_ref: Arena) -> void:
	_arena = arena_ref
	if _arena != null and not _arena.navigation_updated.is_connected(_on_navigation_updated):
		_arena.navigation_updated.connect(_on_navigation_updated)


func set_patrol_points(points: Array[Vector3]) -> void:
	_patrol_points = points
	_patrol_index = 0


func _on_navigation_updated() -> void:
	_path_recalc_timer = 0.0


func _physics_process(delta: float) -> void:
	if tank == null or not tank.is_alive():
		state = AIState.DESTROYED
		return

	var target := _find_player()
	if target == null:
		if _intro_warning != null:
			_intro_warning.hide()
		state = AIState.IDLE
		tank.movement_component.move(Vector2.ZERO, delta)
		return

	var to_target := target.global_position - tank.global_position
	to_target.y = 0.0
	var dist := to_target.length()

	_strafe_timer -= delta
	if _strafe_timer <= 0.0:
		_strafe_sign *= -1.0
		_strafe_timer = randf_range(1.5, 2.8)

	_path_recalc_timer -= delta
	var sight_radius := detection_radius
	if is_instance_valid(_arena) and _arena.layout_id == 1 and _arena.terrain_for(tank) == MapGenerator.CellType.HAZARD:
		sight_radius *= 0.55
	var has_los := dist <= sight_radius and _has_line_of_sight(target)

	if stationary:
		_aim_time = _aim_time + delta if has_los and dist <= attack_range else 0.0
		if _aim_time > 0.0:
			_do_attack(target, dist, (target.global_position - tank.global_position).normalized(), delta)
		return

	_aim_time = _aim_time + delta if has_los and dist <= attack_range else 0.0
	# State transitions
	if _intro_warning == null and tank.health_component.get_ratio() < 0.28 and has_los and dist < preferred_min_range + 2.0:
		state = AIState.RETREAT
	elif _reposition_timer > 0.0:
		_reposition_timer -= delta
		state = AIState.REPOSITION
	elif has_los:
		_last_known_player_pos = target.global_position
		_search_timer = 4.5
		if dist <= attack_range:
			state = AIState.ATTACK if _aim_time >= aim_delay else AIState.AIM
		else:
			state = AIState.CHASE
	elif _search_timer > 0.0:
		_search_timer -= delta
		state = AIState.SEARCH
	else:
		state = AIState.PATROL

	if _intro_warning != null:
		_intro_warning.visible = state == AIState.AIM

	# Execute state behavior
	match state:
		AIState.PATROL:
			_do_patrol(delta)
		AIState.CHASE:
			_do_chase(target.global_position, delta)
		AIState.SEARCH:
			_do_chase(_last_known_player_pos, delta)
		AIState.AIM, AIState.ATTACK:
			_do_attack(target, dist, to_target.normalized(), delta)
		AIState.RETREAT:
			_do_retreat(target, to_target.normalized(), delta)
		AIState.REPOSITION:
			_do_reposition(delta)
		_:
			tank.movement_component.move(Vector2.ZERO, delta)

	_check_stuck(delta)


func _do_patrol(delta: float) -> void:
	if _patrol_points.is_empty():
		tank.movement_component.move(Vector2.ZERO, delta)
		return
	var wp := _patrol_points[_patrol_index]
	var to_wp := Vector3(wp.x - tank.global_position.x, 0.0, wp.z - tank.global_position.z)
	if to_wp.length() < 0.6:
		_patrol_index = (_patrol_index + 1) % _patrol_points.size()
		_path_recalc_timer = 0.0
		wp = _patrol_points[_patrol_index]
		to_wp = wp - tank.global_position
	_move_along_path(wp, delta, patrol_speed_ratio)
	tank.weapon_component.aim_turret_at(tank.global_position + to_wp.normalized() * 3.0, delta)


func _do_chase(goal: Vector3, delta: float) -> void:
	tank.weapon_component.aim_turret_at(goal, delta)
	_move_along_path(goal, delta)
	# Open a nearby destructible route after the turret has aligned.
	var to_goal := (goal - tank.global_position).normalized()
	if tank.weapon_component.get_aim_direction().dot(to_goal) >= 0.985 and _can_shoot_destructible_in_front():
		tank.weapon_component.fire()


func _do_attack(target: BaseTank, dist: float, dir_to_target: Vector3, delta: float) -> void:
	tank.weapon_component.aim_turret_at(target.global_position, delta)
	var move_vec := Vector3.ZERO
	if _intro_warning == null:
		move_vec = Vector3(-dir_to_target.z, 0.0, dir_to_target.x) * _strafe_sign
		if dist < preferred_min_range:
			move_vec -= dir_to_target * 0.6

	var steered := _avoid_local_obstacles(move_vec.normalized())
	tank.movement_component.move(Vector2.ZERO if stationary else Vector2(steered.x, steered.z), delta)

	if _aim_time >= aim_delay and _is_aimed_at_target(target) and _should_fire_at(target):
		tank.weapon_component.fire()


func _do_retreat(target: BaseTank, dir_to_target: Vector3, delta: float) -> void:
	tank.weapon_component.aim_turret_at(target.global_position, delta)
	var away := (-dir_to_target + Vector3(-dir_to_target.z, 0.0, dir_to_target.x) * 0.5 * _strafe_sign).normalized()
	var steered := _avoid_local_obstacles(away)
	tank.movement_component.move(Vector2.ZERO if stationary else Vector2(steered.x, steered.z), delta)
	if _aim_time >= aim_delay and _is_aimed_at_target(target) and _should_fire_at(target):
		tank.weapon_component.fire()


func _do_reposition(delta: float) -> void:
	var forward := -tank.chassis_visual.global_basis.z
	var dir := forward.rotated(Vector3.UP, _strafe_sign * TAU / 3.0)
	var steered := _avoid_local_obstacles(dir)
	tank.movement_component.move(Vector2.ZERO if stationary else Vector2(steered.x, steered.z), delta)


func _move_along_path(goal: Vector3, delta: float, speed_ratio: float = 1.0) -> void:
	if _arena != null and (_path_goal.distance_squared_to(goal) > 4.0 or _path_recalc_timer <= 0.0):
		_path_goal = goal
		_path = _arena.find_path(tank.global_position, goal)
		_path_index = 1 if _path.size() > 1 else 0
		_path_recalc_timer = 0.45
	if _arena != null and _path.is_empty():
		tank.movement_component.move(Vector2.ZERO, delta)
		return

	var next_pt := goal
	if not _path.is_empty() and _path_index < _path.size():
		next_pt = _path[_path_index]
		if Vector3(next_pt.x - tank.global_position.x, 0.0, next_pt.z - tank.global_position.z).length() < 0.3:
			_path_index += 1
			if _path_index < _path.size():
				next_pt = _path[_path_index]

	var dir := Vector3(next_pt.x - tank.global_position.x, 0.0, next_pt.z - tank.global_position.z)
	if dir.length_squared() > 0.001:
		var steered := _avoid_local_obstacles(dir.normalized())
		tank.movement_component.move(Vector2(steered.x, steered.z) * speed_ratio, delta)
	else:
		tank.movement_component.move(Vector2.ZERO, delta)


func _avoid_local_obstacles(desired: Vector3) -> Vector3:
	if desired.length_squared() < 0.001:
		return Vector3.ZERO
	var space := tank.get_world_3d().direct_space_state
	if space == null:
		return desired

	var origin := tank.global_position + Vector3(0.0, 0.42, 0.0)
	var look_ahead := 1.35
	if not _ray_blocked(space, origin, desired, look_ahead):
		return desired

	var left := desired.rotated(Vector3.UP, deg_to_rad(50.0))
	var right := desired.rotated(Vector3.UP, deg_to_rad(-50.0))
	var left_blocked := _ray_blocked(space, origin, left, look_ahead)
	var right_blocked := _ray_blocked(space, origin, right, look_ahead)

	if not left_blocked and right_blocked:
		return left
	if not right_blocked and left_blocked:
		return right
	if not left_blocked and not right_blocked:
		return left if _strafe_sign > 0.0 else right

	return desired.rotated(Vector3.UP, deg_to_rad(110.0 * _strafe_sign))


func _ray_blocked(space: PhysicsDirectSpaceState3D, origin: Vector3, dir: Vector3, length: float) -> bool:
	var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * length)
	q.collision_mask = 1 | 2 | 4
	q.exclude = [tank.get_rid()]
	return not space.intersect_ray(q).is_empty()


func _has_line_of_sight(target: BaseTank) -> bool:
	if is_instance_valid(_arena) and _arena.is_concealed(target) and (
			tank.global_position.distance_squared_to(target.global_position) > concealment_detection_range ** 2):
		return false
	var space := tank.get_world_3d().direct_space_state
	if space == null:
		return false
	var origin := tank.global_position + Vector3(0.0, 0.42, 0.0)
	var dest := target.global_position + Vector3(0.0, 0.42, 0.0)
	var q := PhysicsRayQueryParameters3D.create(origin, dest)
	q.collision_mask = 1 | 2 | 4
	q.exclude = [tank.get_rid()]
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return true
	var collider: Object = hit.get("collider")
	return collider == target


func _is_aimed_at_target(target: BaseTank) -> bool:
	var aim_dir := tank.weapon_component.get_aim_direction()
	var to_target := target.global_position - tank.global_position
	to_target.y = 0.0
	if to_target.length_squared() < 0.01:
		return false
	return aim_dir.dot(to_target.normalized()) >= 0.985


func _should_fire_at(target: BaseTank) -> bool:
	if not tank.weapon_component.can_fire():
		return false
	var space := tank.get_world_3d().direct_space_state
	if space == null:
		return false
	var aim_dir := tank.weapon_component.get_aim_direction()
	var origin := tank.global_position + Vector3(0.0, 0.42, 0.0)
	var q := PhysicsRayQueryParameters3D.create(origin, origin + aim_dir * (attack_range + 2.0))
	q.collision_mask = 1 | 2 | 4
	q.exclude = [tank.get_rid()]
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return false
	var collider: Object = hit.get("collider")
	if collider == target:
		return true
	if collider is Node and collider.is_in_group("destructible"):
		return true
	return false


func _can_shoot_destructible_in_front() -> bool:
	if not tank.weapon_component.can_fire():
		return false
	var space := tank.get_world_3d().direct_space_state
	if space == null:
		return false
	var aim_dir := tank.weapon_component.get_aim_direction()
	var origin := tank.global_position + Vector3(0.0, 0.42, 0.0)
	var q := PhysicsRayQueryParameters3D.create(origin, origin + aim_dir * 3.0)
	q.collision_mask = 1
	q.exclude = [tank.get_rid()]
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return false
	var collider: Object = hit.get("collider")
	return collider is Node and collider.is_in_group("destructible")


func _check_stuck(delta: float) -> void:
	if state in [AIState.IDLE, AIState.DESTROYED] or (
			_intro_warning != null and state in [AIState.AIM, AIState.ATTACK]):
		_stuck_timer = 0.0
		_last_pos = tank.global_position
		return
	if tank.global_position.distance_to(_last_pos) < 0.08:
		_stuck_timer += delta
		if _stuck_timer > 1.1:
			_stuck_timer = 0.0
			_strafe_sign *= -1.0
			_reposition_timer = 0.6
			_path.clear()
	else:
		_stuck_timer = 0.0
		_last_pos = tank.global_position


func _find_player() -> BaseTank:
	if is_instance_valid(_arena) and is_instance_valid(_arena.player_tank) and _arena.player_tank.is_alive():
		return _arena.player_tank
	return null
