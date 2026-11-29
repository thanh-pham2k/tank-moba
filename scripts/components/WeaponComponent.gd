class_name WeaponComponent
extends Node

## Handles independent turret aiming, progression-aware fire cooldown, multi-shot spread, and muzzle flash.

signal fired(projectile: Node3D)

const FEEDBACK := preload("res://scripts/combat/CombatFeedback.gd")
const MUZZLE_FLASH_DURATION := 0.12
const PROJECTILE_SCENE := preload("res://scenes/combat/Projectile.tscn")

var _owner_body: CharacterBody3D
var _turret: Node3D
var _muzzle: Marker3D
var _muzzle_flash: Sprite3D
var _stats: TankStats
var _progression: TankProgressionComponent
var _weapon_def: WeaponDef
var _cooldown_timer: float = 0.0
var _flash_timer: float = 0.0
var _barrel: Node3D
var _barrel_rest: Vector3


func setup(
	owner_body: CharacterBody3D,
	turret: Node3D,
	muzzle: Marker3D,
	stats: TankStats,
	progression: TankProgressionComponent = null,
	muzzle_flash: Sprite3D = null,
	weapon_def: WeaponDef = null
) -> void:
	_owner_body = owner_body
	_turret = turret
	_barrel = _turret.get_node_or_null("Barrel") if _turret != null else null
	if _barrel != null:
		_barrel_rest = _barrel.position
	_muzzle = muzzle
	_stats = stats
	_progression = progression
	_weapon_def = weapon_def
	_muzzle_flash = muzzle_flash
	_cooldown_timer = 0.0
	_flash_timer = 0.0
	if _muzzle_flash != null:
		_muzzle_flash.visible = false


func _process(delta: float) -> void:
	if _barrel != null:
		_barrel.position = _barrel.position.move_toward(_barrel_rest, delta * 1.7)
	if _cooldown_timer > 0.0:
		_cooldown_timer = maxf(0.0, _cooldown_timer - delta)
	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _muzzle_flash != null:
			_muzzle_flash.visible = _flash_timer > 0.0
			var progress := 1.0 - _flash_timer / MUZZLE_FLASH_DURATION
			_muzzle_flash.frame = mini(8, int(progress * 9.0))


func aim_turret_at(world_point: Vector3, delta: float, instant: bool = false) -> void:
	if _turret == null:
		return
	var origin := _turret.global_position
	var to_target := Vector3(world_point.x - origin.x, 0.0, world_point.z - origin.z)
	if to_target.length_squared() < 0.0001:
		return
	var target_yaw := atan2(-to_target.x, -to_target.z)
	if instant or _stats == null:
		_turret.rotation.y = target_yaw
	else:
		_turret.rotation.y = lerp_angle(
			_turret.rotation.y,
			target_yaw,
			clampf(_stats.turret_turn_speed * delta, 0.0, 1.0)
		)


func get_aim_direction() -> Vector3:
	if _turret == null:
		return Vector3.FORWARD
	var fwd := -_turret.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		return Vector3.FORWARD
	return fwd.normalized()


func can_fire() -> bool:
	return _cooldown_timer <= 0.0 and _muzzle != null and _stats != null


func fire() -> Node3D:
	if not can_fire():
		return null

	var cooldown := _progression.get_effective_fire_cooldown() if _progression != null else _stats.fire_cooldown
	var speed := _progression.get_effective_projectile_speed() if _progression != null else _stats.projectile_speed
	var damage := _progression.get_effective_damage() if _progression != null else _stats.projectile_damage
	var count := _progression.get_projectile_count() if _progression != null else 1
	var spread_deg := _progression.spread_angle_deg if _progression != null else 12.0
	var pierce := _progression.get_pierce_count() if _progression != null else 0

	_cooldown_timer = cooldown
	var container := _owner_body.get_parent()
	if container == null:
		container = _owner_body.get_tree().current_scene

	var base_dir := get_aim_direction()
	var spawn_pos := _muzzle.global_position
	spawn_pos.y = 0.42
	var launch_origin := _turret.global_position
	launch_origin.y = spawn_pos.y
	var shooter_rid := _owner_body.get_rid() if _owner_body != null else RID()

	var first_proj: Node3D = null
	var half := float(count - 1) * 0.5
	var energy_pierce := _progression.piercing_level if _progression != null else 0
	for i in range(count):
		var angle_offset := deg_to_rad((float(i) - half) * spread_deg)
		if _weapon_def != null and _weapon_def.spread_deg > 0.0:
			angle_offset += deg_to_rad(randf_range(-_weapon_def.spread_deg, _weapon_def.spread_deg))
		var dir := base_dir.rotated(Vector3.UP, angle_offset)
		var pellet_damage := damage
		if i != int(floor(half)) and count > 1 and _progression != null:
			pellet_damage *= _progression.side_projectile_damage_ratio
		var proj := PROJECTILE_SCENE.instantiate()
		container.add_child(proj)
		proj.launch(
			spawn_pos,
			dir,
			speed,
			pellet_damage,
			_stats.projectile_lifetime,
			_stats.team,
			shooter_rid,
			pierce,
			launch_origin,
			_weapon_def,
			energy_pierce
		)
		if first_proj == null:
			first_proj = proj

	if _muzzle_flash != null:
		_muzzle_flash.frame = 0
		_muzzle_flash.visible = true
		_flash_timer = MUZZLE_FLASH_DURATION

	if _barrel != null:
		_barrel.position = _barrel_rest + Vector3.BACK * 0.12
	FEEDBACK.sound(container, spawn_pos, FEEDBACK.Cue.FIRE)
	if first_proj != null:
		fired.emit(first_proj)
	return first_proj
