class_name BaseTank
extends CharacterBody3D

## Composition-based low-poly 3D tank shared by Player and Enemy NPCs.

const FEEDBACK := preload("res://scripts/combat/CombatFeedback.gd")

signal died(tank: BaseTank)

enum HitResult { IGNORED, SHIELDED, DAMAGED }

const DESTRUCTION_VFX := preload("res://assets/vfx/vfx_tank_destroyed_3x3.png")

@export var stats: TankStats
@export var chassis_style := "vanguard"
@export var role_decal: Texture2D
@export var team_color: Color = Color(0.15, 0.45, 0.95, 1.0)

@onready var chassis_visual: Node3D = $Visual/Chassis
@onready var chassis_mesh: MeshInstance3D = $Visual/Chassis/ChassisMesh
@onready var turret: Node3D = $Visual/Turret
@onready var turret_mesh: MeshInstance3D = $Visual/Turret/TurretBody
@onready var muzzle: Marker3D = $Visual/Turret/Muzzle
@onready var muzzle_flash: Sprite3D = $Visual/Turret/MuzzleFlash
@onready var shield_visual: MeshInstance3D = $Visual/ShieldVisual
@onready var health_bar_root: Node3D = $HealthBar
@onready var health_fill: MeshInstance3D = $HealthBar/FillBar
@onready var movement_component: MovementComponent = $MovementComponent
@onready var health_component: HealthComponent = $HealthComponent
@onready var weapon_component: WeaponComponent = $WeaponComponent
@onready var progression_component: TankProgressionComponent = $TankProgressionComponent

var concealment_reveal_time := 0.0
var _is_dead: bool = false
var _body_mat: StandardMaterial3D
var _hit_flash_timer: float = 0.0

var ability_component: AbilityComponent
var active_loadout: Dictionary = {}
var weapon_def: WeaponDef
var passive_def: PassiveDef
var _chill_timer: float = 0.0
var _chill_ratio: float = 0.0
var _burn_timer: float = 0.0
var _burn_dps: float = 0.0
var _burn_tick: float = 0.0


func _ready() -> void:
	if stats == null:
		stats = TankStats.new()

	_apply_team_color(team_color)
	TankVisualBuilder.apply_chassis(self, chassis_style)
	TankVisualBuilder.apply_weapon(self, "standard_cannon")
	$Visual/Turret/RoleDetail.texture = role_decal
	progression_component.setup(stats)
	progression_component.progression_changed.connect(_sync_movement_speed)
	progression_component.shield_changed.connect(_on_shield_changed)

	movement_component.setup(self, chassis_visual, progression_component.get_effective_move_speed(), stats.chassis_turn_speed)
	weapon_component.setup(self, turret, muzzle, stats, progression_component, muzzle_flash)
	weapon_component.fired.connect(func(_projectile): concealment_reveal_time = 1.3)
	health_component.setup(stats.max_hp)
	health_component.health_changed.connect(_on_health_changed)
	health_component.damaged.connect(_on_damaged)
	health_component.died.connect(_on_died)

	if health_bar_root != null:
		health_bar_root.visible = stats.team != 0
	if shield_visual != null:
		shield_visual.visible = false
	_ensure_ability_component()


func _process(delta: float) -> void:
	concealment_reveal_time = maxf(0.0, concealment_reveal_time - delta)
	if _chill_timer > 0.0:
		_chill_timer = maxf(0.0, _chill_timer - delta)
		if _chill_timer <= 0.0 and progression_component != null:
			progression_component.chill_speed_multiplier = 1.0
			_sync_movement_speed()
	if _burn_timer > 0.0 and is_alive():
		_burn_timer = maxf(0.0, _burn_timer - delta)
		_burn_tick += delta
		if _burn_tick >= 0.30:
			_burn_tick -= 0.30
			take_damage(_burn_dps * 0.30, 0 if stats.team == 1 else 1)
	if _hit_flash_timer > 0.0:
		_hit_flash_timer -= delta
		if _hit_flash_timer <= 0.0 and _body_mat != null:
			_body_mat.albedo_color = team_color


func _apply_team_color(color: Color) -> void:
	_body_mat = TankVisualBuilder.armor_material(color)
	chassis_mesh.material_override = _body_mat
	turret_mesh.material_override = _body_mat

func _sync_movement_speed() -> void:
	if movement_component != null and progression_component != null:
		movement_component.move_speed = progression_component.get_effective_move_speed()


func _ensure_ability_component() -> AbilityComponent:
	if ability_component == null:
		ability_component = get_node_or_null("AbilityComponent") as AbilityComponent
	if ability_component == null:
		ability_component = AbilityComponent.new()
		ability_component.name = "AbilityComponent"
		add_child(ability_component)
	return ability_component


func apply_loadout(loadout: Dictionary) -> void:
	active_loadout = loadout.duplicate(true)
	var chassis := ArsenalCatalog.get_chassis(String(loadout.get(ArsenalCatalog.SLOT_CHASSIS, ArsenalCatalog.DEFAULT_CHASSIS_ID)))
	if chassis == null:
		chassis = ArsenalCatalog.get_chassis(ArsenalCatalog.DEFAULT_CHASSIS_ID)
	weapon_def = ArsenalCatalog.get_weapon(String(loadout.get(ArsenalCatalog.SLOT_WEAPON, ArsenalCatalog.DEFAULT_WEAPON_ID)))
	if weapon_def == null:
		weapon_def = ArsenalCatalog.get_weapon(ArsenalCatalog.DEFAULT_WEAPON_ID)
	passive_def = ArsenalCatalog.get_passive(String(loadout.get(ArsenalCatalog.SLOT_PASSIVE, "")))
	stats = ArsenalCatalog.build_tank_stats(active_loadout)

	progression_component.setup(stats, weapon_def)
	movement_component.setup(self, chassis_visual, progression_component.get_effective_move_speed(), stats.chassis_turn_speed)
	movement_component.traction_bonus = 1.35 if (passive_def != null and passive_def.id == "passive_grippy_tracks") else 1.0
	TankVisualBuilder.apply_chassis(self, chassis.visual_style)
	TankVisualBuilder.apply_weapon(self, weapon_def.visual_style)
	weapon_component.setup(self, turret, muzzle, stats, progression_component, muzzle_flash, weapon_def)
	health_component.setup(stats.max_hp)
	_ensure_ability_component().setup(
		self,
		String(active_loadout.get(ArsenalCatalog.SLOT_ABILITY_Q, "")),
		String(active_loadout.get(ArsenalCatalog.SLOT_ABILITY_E, ""))
	)


func set_ability_speed_multiplier(mult: float) -> void:
	if progression_component != null:
		progression_component.ability_speed_multiplier = maxf(0.1, mult)
		_sync_movement_speed()


func apply_chill(ratio: float, duration: float) -> void:
	if not is_alive() or duration <= 0.0:
		return
	_chill_ratio = clampf(ratio, 0.0, 0.75)
	_chill_timer = maxf(_chill_timer, duration)
	if progression_component != null:
		progression_component.chill_speed_multiplier = 1.0 - _chill_ratio
		_sync_movement_speed()


func apply_burn(dps: float, duration: float) -> void:
	if not is_alive() or dps <= 0.0 or duration <= 0.0:
		return
	_burn_dps = maxf(_burn_dps, dps)
	_burn_timer = maxf(_burn_timer, duration)


func collect_energy(energy: EnergyType) -> void:
	if progression_component != null:
		progression_component.apply_energy(energy, health_component)


func take_damage(amount: float, source_team: int = -1) -> HitResult:
	if get_meta("preview_only", false):
		return HitResult.IGNORED
	if not is_alive() or amount <= 0.0 or source_team == stats.team:
		return HitResult.IGNORED
	if progression_component != null and progression_component.has_shield():
		return HitResult.SHIELDED
	var before := health_component.current_hp
	health_component.take_damage(amount)
	return HitResult.DAMAGED if health_component.current_hp < before else HitResult.IGNORED


func is_alive() -> bool:
	return not _is_dead and health_component.is_alive()


func get_chassis_yaw() -> float:
	return chassis_visual.rotation.y if chassis_visual != null else 0.0


func get_turret_yaw() -> float:
	return turret.rotation.y if turret != null else 0.0


func _on_damaged(_amount: float) -> void:
	if _body_mat != null:
		_body_mat.albedo_color = Color.WHITE
		_hit_flash_timer = 0.08


func _on_shield_changed(active: bool, _remaining: float) -> void:
	if shield_visual != null:
		shield_visual.visible = active


func _on_health_changed(current_hp: float, max_hp: float) -> void:
	if health_bar_root == null or health_fill == null:
		return
	var ratio := clampf(current_hp / maxf(1.0, max_hp), 0.0, 1.0)
	health_bar_root.visible = stats.team != 0 and ratio > 0.0
	health_fill.scale.x = maxf(0.01, ratio)
	health_fill.position.x = -0.39 * (1.0 - ratio)


func _on_died() -> void:
	if _is_dead:
		return
	_is_dead = true
	FEEDBACK.flipbook(get_parent(), global_position + Vector3.UP * 0.48, DESTRUCTION_VFX, 1.40, 0.36, true)
	FEEDBACK.sound(get_parent(), global_position, FEEDBACK.Cue.BREAK)
	died.emit(self)
	queue_free()
