class_name BaseTank
extends CharacterBody3D

## Composition-based low-poly 3D tank shared by Player and Enemy NPCs.

const FEEDBACK := preload("res://scripts/combat/CombatFeedback.gd")

signal died(tank: BaseTank)

enum HitResult { IGNORED, SHIELDED, DAMAGED }

const DESTRUCTION_VFX := preload("res://assets/vfx/vfx_tank_destroyed_3x3.png")

@export var stats: TankStats
@export var armor_texture: Texture2D
@export var top_textures: Array[Texture2D] = []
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
static var _split_meshes: Dictionary[Mesh, ArrayMesh] = {}
var _body_mat: StandardMaterial3D
var _armor_top_materials: Dictionary[StandardMaterial3D, Texture2D] = {}
var _hit_flash_timer: float = 0.0


func _ready() -> void:
	if stats == null:
		stats = TankStats.new()

	_apply_team_color(team_color)
	_apply_top_surfaces()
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


func _process(delta: float) -> void:
	concealment_reveal_time = maxf(0.0, concealment_reveal_time - delta)
	if _hit_flash_timer > 0.0:
		_hit_flash_timer -= delta
		if _hit_flash_timer <= 0.0 and _body_mat != null:
			_body_mat.albedo_color = Color.WHITE if armor_texture != null else team_color
			_body_mat.albedo_texture = armor_texture
			for material in _armor_top_materials:
				material.albedo_texture = _armor_top_materials[material]


func _apply_team_color(color: Color) -> void:
	_body_mat = StandardMaterial3D.new()
	_body_mat.albedo_color = Color.WHITE if armor_texture != null else color
	_body_mat.albedo_texture = armor_texture
	_body_mat.uv1_triplanar = true
	_body_mat.uv1_scale = Vector3(1.5, 1.5, 1.5)
	_body_mat.metallic = 0.14
	_body_mat.roughness = 0.56
	if chassis_mesh != null:
		chassis_mesh.material_override = _body_mat
	if turret_mesh != null:
		turret_mesh.material_override = _body_mat


func _apply_top_surfaces() -> void:
	if top_textures.size() != 3:
		return
	_assign_top_surface(chassis_mesh, top_textures[0], true)
	_assign_top_surface(turret_mesh, top_textures[1], true)
	for track: MeshInstance3D in $Visual/Chassis/Tracks.get_children():
		_assign_top_surface(track, top_textures[2], false)


func _assign_top_surface(part: MeshInstance3D, texture: Texture2D, flashes: bool) -> void:
	if texture == null:
		return
	var original := part.mesh
	if not _split_meshes.has(original):
		_split_meshes[original] = _split_top_face(original, part.basis)
	var sides := part.material_override
	var face := StandardMaterial3D.new()
	face.albedo_texture = texture
	face.metallic = 0.12 if flashes else 0.08
	face.roughness = 0.56 if flashes else 0.80
	part.mesh = _split_meshes[original]
	part.material_override = null
	part.set_surface_override_material(0, sides)
	part.set_surface_override_material(1, face)
	if flashes:
		_armor_top_materials[face] = texture


static func _split_top_face(mesh: Mesh, basis: Basis) -> ArrayMesh:
	# Retain the primitive geometry and side UVs. Project only its upward cap
	# in the parent frame so texture north follows the hull or turret front.
	var sides := mesh.surface_get_arrays(0)
	var top := sides.duplicate()
	var vertices: PackedVector3Array = sides[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = sides[Mesh.ARRAY_INDEX]
	var wall_indices := PackedInt32Array()
	var cap_indices := PackedInt32Array()
	var height := mesh.get_aabb().end.y
	for i in range(0, indices.size(), 3):
		var triangle := indices.slice(i, i + 3)
		if is_equal_approx(vertices[triangle[0]].y, height) and is_equal_approx(vertices[triangle[1]].y, height) and is_equal_approx(vertices[triangle[2]].y, height):
			cap_indices.append_array(triangle)
		else:
			wall_indices.append_array(triangle)
	var first := basis * vertices[cap_indices[0]]
	var bounds := Rect2(Vector2(first.x, first.z), Vector2.ZERO)
	for i in cap_indices:
		var projected := basis * vertices[i]
		var point := Vector2(projected.x, projected.z)
		bounds = bounds.expand(point)
	var top_uv := PackedVector2Array()
	top_uv.resize(vertices.size())
	for i in cap_indices:
		var projected := basis * vertices[i]
		top_uv[i] = (Vector2(projected.x, projected.z) - bounds.position) / bounds.size
	sides[Mesh.ARRAY_INDEX] = wall_indices
	top[Mesh.ARRAY_INDEX] = cap_indices
	top[Mesh.ARRAY_TEX_UV] = top_uv
	var split := ArrayMesh.new()
	split.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sides)
	split.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, top)
	return split


func _sync_movement_speed() -> void:
	if movement_component != null and progression_component != null:
		movement_component.move_speed = progression_component.get_effective_move_speed()


func collect_energy(energy: EnergyType) -> void:
	if progression_component != null:
		progression_component.apply_energy(energy, health_component)


func take_damage(amount: float, source_team: int = -1) -> HitResult:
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
		_body_mat.albedo_texture = null
		_body_mat.albedo_color = Color.WHITE
		for material in _armor_top_materials:
			material.albedo_texture = null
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
