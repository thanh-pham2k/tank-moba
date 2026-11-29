class_name PassiveDef
extends Resource

## Data-driven definition for a passive tank equipment module.

enum StatKey {
	MAX_HP_BONUS,
	MOVE_SPEED_MULT,
	FIRE_RATE_MULT,
}

@export var id: String = ""
@export var display_name: String = ""
@export var role: String = ""
@export var description: String = ""
@export var icon_path: String = ""
@export var price: int = 0
@export var starter: bool = false
@export var unlock_requirement: String = ""

@export var stat_key: StatKey = StatKey.MAX_HP_BONUS
@export var stat_value: float = 0.0
