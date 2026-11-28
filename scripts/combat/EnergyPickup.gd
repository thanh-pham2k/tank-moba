class_name EnergyPickup
extends Area3D

## Collectible low-poly 3D Energy Pickup with floating/rotating feedback and duplicate protection.

const COLLECT_VFX := preload("res://assets/vfx/vfx_energy_collect_3x3.png")
const FEEDBACK := preload("res://scripts/combat/CombatFeedback.gd")

signal collected(pickup: EnergyPickup, energy: EnergyType)

@export var energy_type: EnergyType

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var _collected: bool = false
var _time: float = 0.0
var _base_y: float = 0.34


func _ready() -> void:
	add_to_group("pickup")
	collision_layer = 16
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	_time = randf_range(0.0, TAU)
	if energy_type == null:
		energy_type = EnergyCatalog.create(EnergyType.Kind.RAPID_FIRE)
	_apply_visual()


func setup(new_energy: EnergyType) -> void:
	energy_type = new_energy
	if is_inside_tree():
		_apply_visual()


func _apply_visual() -> void:
	if mesh_instance == null or energy_type == null:
		return
	var second_arm := mesh_instance.get_node_or_null("CrossArm")
	if second_arm != null:
		mesh_instance.remove_child(second_arm)
		second_arm.queue_free()

	match energy_type.mesh_shape:
		EnergyType.MeshShape.BOX:
			var b := BoxMesh.new()
			b.size = Vector3(0.46, 0.46, 0.46)
			mesh_instance.mesh = b
		EnergyType.MeshShape.SPHERE:
			var s := SphereMesh.new()
			s.radius = 0.28
			s.height = 0.56
			s.radial_segments = 10
			s.rings = 5
			mesh_instance.mesh = s
		EnergyType.MeshShape.PRISM:
			var p := PrismMesh.new()
			p.size = Vector3(0.5, 0.52, 0.5)
			mesh_instance.mesh = p
		EnergyType.MeshShape.CYLINDER:
			var c := CylinderMesh.new()
			c.top_radius = 0.22
			c.bottom_radius = 0.22
			c.height = 0.5
			c.radial_segments = 8
			mesh_instance.mesh = c

		EnergyType.MeshShape.RING:
			var ring := TorusMesh.new()
			ring.inner_radius = 0.17
			ring.outer_radius = 0.31
			ring.rings = 12
			ring.ring_segments = 8
			mesh_instance.mesh = ring
		EnergyType.MeshShape.CONE:
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.3
			cone.height = 0.56
			cone.radial_segments = 6
			mesh_instance.mesh = cone
		EnergyType.MeshShape.CAPSULE:
			var capsule := CapsuleMesh.new()
			capsule.radius = 0.14
			capsule.height = 0.65
			capsule.radial_segments = 8
			capsule.rings = 4
			mesh_instance.mesh = capsule
		EnergyType.MeshShape.CROSS:
			var bar := BoxMesh.new()
			bar.size = Vector3(0.60, 0.15, 0.20)
			mesh_instance.mesh = bar
			var arm := MeshInstance3D.new()
			arm.name = "CrossArm"
			arm.rotation.y = PI * 0.5
			arm.mesh = bar
			mesh_instance.add_child(arm)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = energy_type.color
	mat.emission_enabled = true
	mat.emission = energy_type.color
	mat.emission_energy_multiplier = 0.26
	mat.roughness = 0.35
	mesh_instance.material_override = mat
	var cross_arm := mesh_instance.get_node_or_null("CrossArm") as MeshInstance3D
	if cross_arm != null:
		cross_arm.material_override = mat
	mesh_instance.rotation.x = PI * 0.38 if energy_type.kind in [EnergyType.Kind.PIERCING, EnergyType.Kind.BULLET_SPEED] else 0.0
	mesh_instance.scale = Vector3.ONE * 0.72
	var symbol := Sprite3D.new()
	symbol.name = "EnergySymbol"
	symbol.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	symbol.texture = EnergyCatalog.icon_for(energy_type)
	symbol.pixel_size = 0.009
	symbol.position.y = 0.77
	var previous := get_node_or_null("EnergySymbol")
	if previous != null:
		remove_child(previous)
		previous.queue_free()
	add_child(symbol)


func _process(delta: float) -> void:
	if _collected:
		return
	_time += delta
	if mesh_instance != null:
		mesh_instance.rotation.y += delta * 2.2
		mesh_instance.position.y = _base_y + sin(_time * 3.5) * 0.1


func _on_body_entered(body: Node3D) -> void:
	if _collected:
		return
	if body is BaseTank and body.is_in_group("player") and body.is_alive():
		collect_by(body as BaseTank)


func collect_by(tank: BaseTank) -> bool:
	if _collected or tank == null or not tank.is_alive():
		return false
	_collected = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	FEEDBACK.flipbook(tank.get_parent(), global_position + Vector3.UP * 0.46, COLLECT_VFX, 1.05, 0.22, false, energy_type.color)
	FEEDBACK.sound(tank.get_parent(), global_position, FEEDBACK.Cue.PICKUP)
	tank.collect_energy(energy_type)
	collected.emit(self, energy_type)
	queue_free()
	return true
