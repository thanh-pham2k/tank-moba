class_name TankProgressionComponent
extends Node

## Tracks in-match Energy upgrades, temporary power-ups (Shield), and effective tank stats.

signal progression_changed
signal energy_collected(energy: EnergyType, summary: String)
signal shield_changed(active: bool, remaining: float)

@export_range(0, 8) var rapid_fire_cap := 4
@export_range(0, 8) var move_speed_cap := 4
@export_range(0, 2) var multi_shot_cap := 2
@export_range(0, 8) var damage_cap := 4
@export_range(0, 8) var bullet_speed_cap := 4
@export_range(0, 8) var piercing_cap := 2
@export var fire_rate_per_level := 0.25
@export var move_speed_per_level := 0.15
@export var damage_per_level := 0.15
@export var bullet_speed_per_level := 0.15

@export var spread_angle_deg: float = 12.0
@export_range(0.0, 1.0) var side_projectile_damage_ratio := 0.5

var rapid_fire_level: int = 0
var move_speed_level: int = 0
var multi_shot_level: int = 0
var damage_level: int = 0
var bullet_speed_level: int = 0
var piercing_level: int = 0

var shield_timer: float = 0.0
var _base_stats: TankStats


func setup(base_stats: TankStats) -> void:
	_base_stats = base_stats
	reset()


func reset() -> void:
	rapid_fire_level = 0
	move_speed_level = 0
	multi_shot_level = 0
	damage_level = 0
	bullet_speed_level = 0
	piercing_level = 0
	shield_timer = 0.0
	shield_changed.emit(false, 0.0)
	progression_changed.emit()


func _process(delta: float) -> void:
	if shield_timer > 0.0:
		shield_timer = maxf(0.0, shield_timer - delta)
		shield_changed.emit(shield_timer > 0.0, shield_timer)


func has_shield() -> bool:
	return shield_timer > 0.0


func apply_energy(energy: EnergyType, health_component: HealthComponent) -> void:
	if energy == null:
		return

	var summary := ""
	match energy.kind:
		EnergyType.Kind.RAPID_FIRE:
			rapid_fire_level = mini(rapid_fire_cap, rapid_fire_level + 1)
			summary = "Rapid Fire Lv.%d (%d%%)" % [rapid_fire_level, int(roundf(get_fire_rate_multiplier() * 100.0))]
		EnergyType.Kind.MOVE_SPEED:
			move_speed_level = mini(move_speed_cap, move_speed_level + 1)
			summary = "Move Speed Lv.%d (%d%%)" % [move_speed_level, int(roundf(get_move_speed_multiplier() * 100.0))]
		EnergyType.Kind.MULTI_SHOT:
			multi_shot_level = mini(multi_shot_cap, multi_shot_level + 1)
			summary = "Multi-Shot (%d-Way)" % get_projectile_count()
		EnergyType.Kind.DAMAGE:
			damage_level = mini(damage_cap, damage_level + 1)
			summary = "Damage Lv.%d (+%d%%)" % [damage_level, roundi(100.0 * (get_damage_multiplier() - 1.0))]
		EnergyType.Kind.BULLET_SPEED:
			bullet_speed_level = mini(bullet_speed_cap, bullet_speed_level + 1)
			summary = "Bullet Speed Lv.%d (+%d%%)" % [bullet_speed_level, roundi(100.0 * (get_bullet_speed_multiplier() - 1.0))]
		EnergyType.Kind.SHIELD:
			var dur := energy.duration if energy.duration > 0.0 else 5.0
			shield_timer = maxf(shield_timer, dur)
			shield_changed.emit(true, shield_timer)
			summary = "Shield Active (%.0fs)" % shield_timer
		EnergyType.Kind.REPAIR:
			var restored := 0.0
			if health_component != null:
				var before := health_component.current_hp
				var heal_amount := health_component.max_hp * clampf(energy.value, 0.0, 1.0)
				health_component.heal(heal_amount)
				restored = health_component.current_hp - before
			summary = "Repair (+%d HP)" % roundi(restored)
		EnergyType.Kind.PIERCING:
			piercing_level = mini(piercing_cap, piercing_level + 1)
			summary = "Piercing Lv.%d (+%d target)" % [piercing_level, piercing_level]

	energy_collected.emit(energy, summary)
	progression_changed.emit()


func get_fire_rate_multiplier() -> float:
	return 1.0 + fire_rate_per_level * rapid_fire_level


func get_move_speed_multiplier() -> float:
	return 1.0 + move_speed_per_level * move_speed_level


func get_damage_multiplier() -> float:
	return 1.0 + damage_per_level * damage_level


func get_bullet_speed_multiplier() -> float:
	return 1.0 + bullet_speed_per_level * bullet_speed_level


func get_effective_move_speed() -> float:
	var base := _base_stats.move_speed if _base_stats != null else 5.5
	return maxf(0.5, base * get_move_speed_multiplier())


func get_effective_fire_cooldown() -> float:
	var base := _base_stats.fire_cooldown if _base_stats != null else 0.42
	return maxf(0.08, base / get_fire_rate_multiplier())


func get_effective_damage() -> float:
	var base := _base_stats.projectile_damage if _base_stats != null else 25.0
	return maxf(1.0, base * get_damage_multiplier())


func get_effective_projectile_speed() -> float:
	var base := _base_stats.projectile_speed if _base_stats != null else 16.0
	return maxf(1.0, base * get_bullet_speed_multiplier())


func get_projectile_count() -> int:
	match multi_shot_level:
		1:
			return 3
		2:
			return 5
		_:
			return 1


func get_pierce_count() -> int:
	return piercing_level
