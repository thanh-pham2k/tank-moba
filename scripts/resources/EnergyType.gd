class_name EnergyType
extends Resource

## Data-driven definition for an in-match Energy Pickup.

enum Kind {
	RAPID_FIRE,
	MOVE_SPEED,
	MULTI_SHOT,
	DAMAGE,
	BULLET_SPEED,
	SHIELD,
	REPAIR,
	PIERCING,
}

enum MeshShape {
	BOX,
	SPHERE,
	PRISM,
	CYLINDER,
	RING,
	CONE,
	CAPSULE,
	CROSS,
}

@export var kind: Kind = Kind.RAPID_FIRE
@export var display_name: String = "Rapid Fire"
@export var color: Color = Color(1.0, 0.55, 0.1, 1.0)
@export var mesh_shape: MeshShape = MeshShape.BOX
@export var duration: float = 0.0 # 0 = permanent for match, > 0 = temporary seconds
@export var value: float = 1.0 # Used for Repair % or Shield duration
