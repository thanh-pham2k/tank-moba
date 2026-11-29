class_name AbilityDef
extends Resource

## Data-driven definition for an active tank ability bound to Q or E.

@export var id: String = ""
@export var display_name: String = ""
@export var role: String = ""
@export var description: String = ""
@export var icon_path: String = ""
@export var price: int = 0
@export var starter: bool = false
@export var unlock_requirement: String = ""

@export var duration: float = 3.0
@export var cooldown: float = 10.0
@export var power_value: float = 1.0
@export var vfx_path: String = ""
@export var accent_color: Color = Color(0.35, 0.9, 1.0)
