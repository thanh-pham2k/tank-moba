class_name ArenaBalance
extends Resource

@export_range(0.0, 1.0) var enemy_drop_chance := 0.85
@export_range(0.0, 1.0) var crate_drop_chance := 0.65
@export var enemy_loot: Array[EnergyType.Kind] = [
	EnergyType.Kind.RAPID_FIRE, EnergyType.Kind.MOVE_SPEED, EnergyType.Kind.DAMAGE,
	EnergyType.Kind.BULLET_SPEED, EnergyType.Kind.SHIELD, EnergyType.Kind.REPAIR,
	EnergyType.Kind.REPAIR, EnergyType.Kind.PIERCING,
]
@export var crate_loot: Array[EnergyType.Kind] = [
	EnergyType.Kind.RAPID_FIRE, EnergyType.Kind.MOVE_SPEED, EnergyType.Kind.DAMAGE,
	EnergyType.Kind.BULLET_SPEED, EnergyType.Kind.REPAIR, EnergyType.Kind.SHIELD,
]
