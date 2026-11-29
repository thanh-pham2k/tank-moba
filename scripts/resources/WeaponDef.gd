class_name WeaponDef
extends Resource

## Data-driven definition for a tank weapon assembly, projectile behavior, and Energy interaction rules.

enum Behavior {
	STANDARD,
	GATLING,
	ROCKET,
	RAILGUN,
	TESLA,
	CRYO,
	FLAMETHROWER,
	PLASMA,
}

@export var id: String = ""
@export var display_name: String = ""
@export var role: String = ""
@export var description: String = ""
@export var icon_path: String = ""
@export var price: int = 0
@export var starter: bool = false
@export var unlock_requirement: String = ""

@export var behavior: Behavior = Behavior.STANDARD
@export var visual_style: String = "standard_cannon"

@export var fire_cooldown: float = 0.36
@export var projectile_damage: float = 28.0
@export var projectile_speed: float = 18.0
@export var projectile_lifetime: float = 2.0

@export var splash_radius: float = 0.0
@export var splash_damage_ratio: float = 0.75
@export var base_pierce: int = 0
@export var chain_count: int = 0
@export var chain_range: float = 4.5
@export var chain_damage_ratio: float = 0.65
@export var slow_ratio: float = 0.0
@export var slow_duration: float = 0.0
@export var burn_dps: float = 0.0
@export var burn_duration: float = 0.0
@export var spread_deg: float = 0.0
@export var projectile_scale: float = 1.0
@export var projectile_color: Color = Color(0.48, 0.95, 1.0)

@export var supports_rapid_fire: bool = true
@export var supports_multi_shot: bool = true
@export var supports_piercing: bool = true
@export var supports_damage: bool = true
@export var supports_bullet_speed: bool = true
@export var energy_notes: String = "All 5 offensive Energy pickups apply normally."
