class_name Projectile
extends Node3D

## Fast ray-swept low-poly projectile with optional piercing and duplicate-hit protection.

const ARMOR_IMPACT := preload("res://assets/vfx/vfx_armor_hit_3x3.png")
const SHIELD_IMPACT := preload("res://assets/vfx/vfx_shield_impact_3x3.png")
const STONE_IMPACT := preload("res://assets/vfx/vfx_shell_impact_stone_3x3.png")
const FEEDBACK := preload("res://scripts/combat/CombatFeedback.gd")

const PLAYER_COLOR := Color(0.48, 0.95, 1.0)
const ENEMY_COLOR := Color(1.0, 0.38, 0.12)

static var _team_materials: Dictionary = {}
var _sweep_start := Vector3.INF

var velocity: Vector3 = Vector3.ZERO
var damage: float = 25.0
var team: int = 0
var lifetime: float = 2.0
var pierce_remaining: int = 0
var _weapon_def: WeaponDef
var _energy_pierce_bonus: int = 0
var _shooter_rid: RID
var _active: bool = false
var _hit_ids: Dictionary = {}
var _exclude_rids: Array[RID] = []


func launch(
	spawn_pos: Vector3,
	direction: Vector3,
	speed: float,
	proj_damage: float,
	proj_lifetime: float,
	proj_team: int,
	shooter_rid: RID,
	pierce_count: int = 0,
	launch_origin: Vector3 = Vector3.INF,
	weapon_def: WeaponDef = null,
	energy_pierce_bonus: int = 0
) -> void:
	global_position = spawn_pos
	var dir := Vector3(direction.x, 0.0, direction.z).normalized()
	velocity = dir * speed
	damage = proj_damage
	lifetime = proj_lifetime
	team = proj_team
	_sweep_start = launch_origin
	_weapon_def = weapon_def
	_energy_pierce_bonus = maxi(0, energy_pierce_bonus)
	scale = Vector3.ONE * (_weapon_def.projectile_scale if _weapon_def != null else 1.0)
	_apply_team_material()
	pierce_remaining = maxi(0, pierce_count)
	_shooter_rid = shooter_rid
	_hit_ids.clear()
	_exclude_rids.clear()
	if _shooter_rid.is_valid():
		_exclude_rids.append(_shooter_rid)
	_active = true
	if dir.length_squared() > 0.001:
		look_at(spawn_pos + dir, Vector3.UP)


func _physics_process(delta: float) -> void:
	if not _active:
		return

	lifetime -= delta
	if lifetime <= 0.0:
		_despawn()
		return

	var prev_pos := global_position if _sweep_start == Vector3.INF else _sweep_start
	_sweep_start = Vector3.INF
	var next_pos := prev_pos + velocity * delta

	var space_state := get_world_3d().direct_space_state
	if space_state != null:
		var query := PhysicsRayQueryParameters3D.create(prev_pos, next_pos)
		query.collision_mask = 1 | 2 | 4
		# Re-query the full remaining segment after each pierced body.
		while true:
			query.exclude = _exclude_rids
			var hit := space_state.intersect_ray(query)
			if hit.is_empty():
				break
			var collider: Object = hit.get("collider")
			var hit_pos: Vector3 = hit.get("position", next_pos)
			if _handle_hit(collider, hit_pos):
				return

	global_position = next_pos


func _handle_hit(collider: Object, hit_pos: Vector3) -> bool:
	if collider == null:
		global_position = hit_pos
		_despawn()
		return true

	if collider is DestructibleObstacle and collider.drop_loot:
		FEEDBACK.burst(get_parent(), hit_pos - Vector3.UP * 0.30, ENEMY_COLOR if team == 1 else PLAYER_COLOR, 3)
	elif not collider is BaseTank:
		FEEDBACK.flipbook(get_parent(), hit_pos + Vector3.UP * 0.13, STONE_IMPACT, 0.85, 0.17)
	FEEDBACK.sound(get_parent(), hit_pos, FEEDBACK.Cue.HIT)

	# Indestructible walls/rocks always stop projectiles (even piercing ones)
	if collider is Node and collider.is_in_group("indestructible"):
		if _weapon_def != null and _weapon_def.splash_radius > 0.0:
			_detonate_splash(hit_pos, collider)
		global_position = hit_pos
		_despawn()
		return true

	var cid := collider.get_instance_id()
	if not _hit_ids.has(cid):
		_hit_ids[cid] = true
		if collider is BaseTank:
			var res: BaseTank.HitResult = collider.take_damage(damage, team)
			_show_tank_impact(res, hit_pos)
			if res == BaseTank.HitResult.DAMAGED:
				_apply_weapon_status(collider, hit_pos)
		elif collider.has_method("take_damage"):
			collider.take_damage(damage, team)
		if _weapon_def != null and _weapon_def.splash_radius > 0.0:
			_detonate_splash(hit_pos, collider)

	if pierce_remaining > 0:
		pierce_remaining -= 1
		if collider is CollisionObject3D:
			_exclude_rids.append(collider.get_rid())
		return false

	global_position = hit_pos
	_despawn()
	return true


func _apply_weapon_status(target: BaseTank, hit_pos: Vector3) -> void:
	if _weapon_def == null or not is_instance_valid(target):
		return
	match _weapon_def.behavior:
		WeaponDef.Behavior.CRYO:
			target.apply_chill(_weapon_def.slow_ratio, _weapon_def.slow_duration)
		WeaponDef.Behavior.FLAMETHROWER:
			var burn_dur := _weapon_def.burn_duration + 0.6 * float(_energy_pierce_bonus)
			target.apply_burn(_weapon_def.burn_dps, burn_dur)
		WeaponDef.Behavior.TESLA:
			_trigger_chain_lightning(target, hit_pos)


func _detonate_splash(center: Vector3, direct_collider: Object) -> void:
	var radius := _weapon_def.splash_radius
	if _weapon_def.behavior == WeaponDef.Behavior.ROCKET:
		radius += 0.45 * float(_energy_pierce_bonus)
	var parent := get_parent()
	if parent != null:
		FEEDBACK.flash_ground(parent, Vector3(center.x, 0.0, center.z), radius, 0.24)
		FEEDBACK.burst(parent, center, _weapon_def.projectile_color, 8)
	var splash_dmg := damage * _weapon_def.splash_damage_ratio
	var direct_id := direct_collider.get_instance_id() if direct_collider != null else 0
	var splashed_ids: Dictionary = {}
	if direct_id != 0:
		splashed_ids[direct_id] = true
	var tree := get_tree()
	if tree == null:
		return
	for node in tree.get_nodes_in_group("enemy") + tree.get_nodes_in_group("player"):
		var tank := node as BaseTank
		if tank == null or not is_instance_valid(tank) or not tank.is_alive():
			continue
		if tank.get_world_3d() != get_world_3d():
			continue
		if tank.stats != null and tank.stats.team == team:
			continue
		var tid := tank.get_instance_id()
		if splashed_ids.has(tid):
			continue
		if Vector2(tank.global_position.x - center.x, tank.global_position.z - center.z).length() <= radius:
			splashed_ids[tid] = true
			var res := tank.take_damage(splash_dmg, team)
			_show_tank_impact(res, tank.global_position)
	for obs in tree.get_nodes_in_group("destructible"):
		var body := obs as Node3D
		if body == null or not is_instance_valid(body):
			continue
		var oid := body.get_instance_id()
		if splashed_ids.has(oid):
			continue
		if Vector2(body.global_position.x - center.x, body.global_position.z - center.z).length() <= radius:
			splashed_ids[oid] = true
			if body.has_method("take_damage"):
				body.take_damage(splash_dmg, team)


func _trigger_chain_lightning(first_target: BaseTank, origin: Vector3) -> void:
	var jumps := _weapon_def.chain_count + _energy_pierce_bonus
	if jumps <= 0:
		return
	var tree := get_tree()
	if tree == null:
		return
	var visited := {first_target.get_instance_id(): true}
	var current_pos := first_target.global_position
	var arc_damage := damage * _weapon_def.chain_damage_ratio
	var candidates := tree.get_nodes_in_group("enemy") if team == 0 else tree.get_nodes_in_group("player")
	for _jump in range(jumps):
		var best: BaseTank = null
		var best_dist := _weapon_def.chain_range
		for node in candidates:
			var candidate := node as BaseTank
			if candidate == null or not is_instance_valid(candidate) or not candidate.is_alive():
				continue
			if candidate.get_world_3d() != get_world_3d():
				continue
			if visited.has(candidate.get_instance_id()):
				continue
			var d := candidate.global_position.distance_to(current_pos)
			if d <= best_dist:
				best_dist = d
				best = candidate
		if best == null:
			break
		visited[best.get_instance_id()] = true
		var res := best.take_damage(arc_damage, team)
		_show_tank_impact(res, best.global_position)
		if get_parent() != null:
			FEEDBACK.burst(get_parent(), best.global_position + Vector3.UP * 0.4, _weapon_def.projectile_color, 5)
		current_pos = best.global_position
		arc_damage *= _weapon_def.chain_damage_ratio


func _show_tank_impact(result: BaseTank.HitResult, hit_pos: Vector3) -> void:
	var center := hit_pos + Vector3.UP * 0.24
	match result:
		BaseTank.HitResult.DAMAGED:
			FEEDBACK.flipbook(get_parent(), center, ARMOR_IMPACT, 0.78, 0.14)
		BaseTank.HitResult.SHIELDED:
			FEEDBACK.flipbook(get_parent(), center, SHIELD_IMPACT, 0.90, 0.19)


func _despawn() -> void:
	_active = false
	queue_free()


func _apply_team_material() -> void:
	if _weapon_def != null and team == 0:
		var custom_mat := StandardMaterial3D.new()
		custom_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		custom_mat.albedo_color = _weapon_def.projectile_color
		$HeadMesh.material_override = custom_mat
		$TailMesh.material_override = custom_mat
		return
	if not _team_materials.has(team):
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = ENEMY_COLOR if team == 1 else PLAYER_COLOR
		_team_materials[team] = material
	$HeadMesh.material_override = _team_materials[team]
	$TailMesh.material_override = _team_materials[team]
