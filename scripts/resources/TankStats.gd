class_name TankStats
extends Resource

## Data-driven configuration for tank combat and movement parameters.

@export var max_hp: float = 100.0
@export var move_speed: float = 5.5
@export var chassis_turn_speed: float = 10.0
@export var turret_turn_speed: float = 14.0
@export var fire_cooldown: float = 0.42
@export var projectile_speed: float = 16.0
@export var projectile_damage: float = 25.0
@export var projectile_lifetime: float = 2.2
@export var team: int = 0 # 0 = Player, 1 = Enemy
