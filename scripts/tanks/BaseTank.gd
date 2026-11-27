class_name BaseTank
extends CharacterBody3D

## Composition-based low-poly 3D tank shared by Player and Enemy NPCs.

const FEEDBACK := preload("res://scripts/combat/CombatFeedback.gd")

signal died(tank: BaseTank)

@export var stats: TankStats
@export var team_color: Color = Color(0.15, 0.45, 0.95, 1.0)

@onready var chassis_visual: Node3D = $Visual/Chassis
@onready var chassis_mesh: MeshInstance3D = $Visual/Chassis/ChassisMesh
@onready var turret: Node3D = $Visual/Turret
@onready var turret_mesh: MeshInstance3D = $Visual/Turret/TurretBody
@onready var muzzle: Marker3D = $Visual/Turret/Muzzle
@onready var muzzle_flash: MeshInstance3D = $Visual/Turret/MuzzleFlash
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


func _ready() -> void:
	if stats == null:
		stats = TankStats.new()

	_apply_team_color(team_color)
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


func _process(delta: float) -> void:
	concealment_reveal_time = maxf(0.0, concealment_reveal_time - delta)
	if _hit_flash_timer > 0.0:
		_hit_flash_timer -= delta
		if _hit_flash_timer <= 0.0 and _body_mat != null:
			_body_mat.albedo_color = team_color


func _apply_team_color(color: Color) -> void:
	_body_mat = StandardMaterial3D.new()
	_body_mat.albedo_color = color
	_body_mat.roughness = 0.65
	if chassis_mesh != null:
		chassis_mesh.material_override = _body_mat
	if turret_mesh != null:
		turret_mesh.material_override = _body_mat


func _sync_movement_speed() -> void:
	if movement_component != null and progression_component != null:
		movement_component.move_speed = progression_component.get_effective_move_speed()


func collect_energy(energy: EnergyType) -> void:
	if progression_component != null:
		progression_component.apply_energy(energy, health_component)


func take_damage(amount: float, source_team: int = -1) -> void:
	if _is_dead:
		return
	if source_team == stats.team:
		return
	if progression_component != null and progression_component.has_shield():
		return
	health_component.take_damage(amount)


func is_alive() -> bool:
	return not _is_dead and health_component.is_alive()


func get_chassis_yaw() -> float:
	return chassis_visual.rotation.y if chassis_visual != null else 0.0


func get_turret_yaw() -> float:
	return turret.rotation.y if turret != null else 0.0


func _on_damaged(_amount: float) -> void:
	if _body_mat != null:
		_body_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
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
	FEEDBACK.burst(get_parent(), global_position, team_color, 9)
	FEEDBACK.sound(get_parent(), global_position, FEEDBACK.Cue.BREAK)
	died.emit(self)
	queue_free()
