class_name EnergyCatalog
extends RefCounted

## Central factory and catalog for the 8 Tank Chaos Energy Pickup types.


const ICONS: Array[Texture2D] = [
	preload("res://assets/ui/icon_energy_rapid_fire.png"),
	preload("res://assets/ui/icon_energy_move_speed.png"),
	preload("res://assets/ui/icon_energy_multi_shot.png"),
	preload("res://assets/ui/icon_energy_damage.png"),
	preload("res://assets/ui/icon_energy_bullet_speed.png"),
	preload("res://assets/ui/icon_energy_shield.png"),
	preload("res://assets/ui/icon_energy_repair.png"),
	preload("res://assets/ui/icon_energy_piercing.png"),
]
const FALLBACK_ICON := preload("res://assets/ui/icon_energy_generic.png")


static func icon_for(energy: EnergyType) -> Texture2D:
	return ICONS[energy.kind] if energy != null and energy.kind >= 0 and energy.kind < ICONS.size() else FALLBACK_ICON


static func create(kind: EnergyType.Kind) -> EnergyType:
	var e := EnergyType.new()
	e.kind = kind
	match kind:
		EnergyType.Kind.RAPID_FIRE:
			e.display_name = "Rapid Fire"
			e.color = Color(1.0, 0.52, 0.08, 1.0)
			e.mesh_shape = EnergyType.MeshShape.CYLINDER
		EnergyType.Kind.MOVE_SPEED:
			e.display_name = "Move Speed"
			e.color = Color(0.18, 0.88, 0.35, 1.0)
			e.mesh_shape = EnergyType.MeshShape.PRISM
		EnergyType.Kind.MULTI_SHOT:
			e.display_name = "Multi-Shot"
			e.color = Color(0.72, 0.25, 0.96, 1.0)
			e.mesh_shape = EnergyType.MeshShape.SPHERE
		EnergyType.Kind.DAMAGE:
			e.display_name = "Damage"
			e.color = Color(0.95, 0.2, 0.22, 1.0)
			e.mesh_shape = EnergyType.MeshShape.BOX
		EnergyType.Kind.BULLET_SPEED:
			e.display_name = "Bullet Speed"
			e.color = Color(0.98, 0.88, 0.16, 1.0)
			e.mesh_shape = EnergyType.MeshShape.CONE
		EnergyType.Kind.SHIELD:
			e.display_name = "Shield"
			e.color = Color(0.2, 0.62, 1.0, 1.0)
			e.mesh_shape = EnergyType.MeshShape.RING
			e.duration = 5.0
			e.value = 5.0
		EnergyType.Kind.REPAIR:
			e.display_name = "Repair"
			e.color = Color(0.96, 0.98, 1.0, 1.0)
			e.mesh_shape = EnergyType.MeshShape.CROSS
			e.value = 0.25
		EnergyType.Kind.PIERCING:
			e.display_name = "Piercing Shot"
			e.color = Color(0.15, 0.92, 0.95, 1.0)
			e.mesh_shape = EnergyType.MeshShape.CAPSULE
	return e
