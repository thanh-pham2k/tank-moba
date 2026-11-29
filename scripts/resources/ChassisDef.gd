class_name ChassisDef
extends Resource

## Data-driven definition for a playable tank chassis in Garage, Shop, and Arena.

@export var id: String = ""
@export var display_name: String = ""
@export var role: String = ""
@export var description: String = ""
@export var icon_path: String = ""
@export var price: int = 0
@export var starter: bool = false
@export var unlock_requirement: String = ""

@export var max_hp: float = 120.0
@export var move_speed: float = 6.0
@export var chassis_turn_speed: float = 11.0
@export var turret_turn_speed: float = 16.0
@export var visual_style: String = "vanguard"
