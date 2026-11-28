class_name DestructibleObstacle
extends StaticBody3D

## Reusable destructible arena obstacle with hit flash and grid coordinate tracking.

const CRATE_BREAK := preload("res://assets/vfx/vfx_crate_break_3x3.png")
const BRICK_BREAK := preload("res://assets/vfx/vfx_brick_break_3x3.png")
const FEEDBACK := preload("res://scripts/combat/CombatFeedback.gd")

signal destroyed(obstacle: DestructibleObstacle)

@export var max_hp: float = 50.0
@export var drop_loot: bool = false

@onready var health_component: HealthComponent = $HealthComponent
@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var grid_cell: Vector2i = Vector2i.ZERO
var _base_color: Color = Color(0.82, 0.38, 0.2, 1.0)
var _base_texture: Texture2D
var _flash_timer: float = 0.0
var _mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("destructible")
	if mesh_instance != null and mesh_instance.material_override is StandardMaterial3D:
		_mat = (mesh_instance.material_override as StandardMaterial3D).duplicate()
		mesh_instance.material_override = _mat
		_base_color = _mat.albedo_color
		_base_texture = _mat.albedo_texture
	if health_component != null:
		health_component.setup(max_hp)
		health_component.damaged.connect(_on_damaged)
		health_component.died.connect(_on_died)


func _process(delta: float) -> void:
	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0 and _mat != null:
			_mat.albedo_color = _base_color
			_mat.albedo_texture = _base_texture


func take_damage(amount: float, _source_team: int = -1) -> void:
	if health_component != null:
		health_component.take_damage(amount)


func _on_damaged(_amount: float) -> void:
	if _mat != null:
		_mat.albedo_texture = null
		_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
		_flash_timer = 0.07


func _on_died() -> void:
	if drop_loot:
		FEEDBACK.flipbook(get_parent(), global_position + Vector3.UP * 0.46, CRATE_BREAK, 1.2, 0.26)
	else:
		FEEDBACK.flipbook(get_parent(), global_position + Vector3.UP * 0.48, BRICK_BREAK, 1.5, 0.28)
	FEEDBACK.sound(get_parent(), global_position, FEEDBACK.Cue.BREAK)
	destroyed.emit(self)
	queue_free()
