class_name HealthComponent
extends Node

## Manages hit points, damage intake, and death notification for tanks and destructibles.

signal health_changed(current_hp: float, max_hp: float)
signal damaged(amount: float)
signal died

@export var max_hp: float = 100.0

var current_hp: float = 100.0
var _is_dead: bool = false


func _ready() -> void:
	current_hp = max_hp


func setup(new_max_hp: float) -> void:
	max_hp = maxf(1.0, new_max_hp)
	current_hp = max_hp
	_is_dead = false
	health_changed.emit(current_hp, max_hp)


func take_damage(amount: float) -> void:
	if _is_dead or amount <= 0.0:
		return
	current_hp = maxf(0.0, current_hp - amount)
	damaged.emit(amount)
	health_changed.emit(current_hp, max_hp)
	if current_hp <= 0.0:
		_is_dead = true
		died.emit()


func heal(amount: float) -> void:
	if _is_dead or amount <= 0.0:
		return
	current_hp = minf(max_hp, current_hp + amount)
	health_changed.emit(current_hp, max_hp)


func is_alive() -> bool:
	return not _is_dead and current_hp > 0.0


func get_ratio() -> float:
	if max_hp <= 0.0:
		return 0.0
	return clampf(current_hp / max_hp, 0.0, 1.0)
