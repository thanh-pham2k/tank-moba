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
var ability_speed_multiplier: float = 1.0
var chill_speed_multiplier: float = 1.0
var _base_stats: TankStats
var _weapon_def: WeaponDef


func setup(base_stats: TankStats, weapon_def: WeaponDef = null) -> void:
	_base_stats = base_stats
	_weapon_def = weapon_def
	reset()


func reset() -> void:
	rapid_fire_level = 0
	move_speed_level = 0
	multi_shot_level = 0
	damage_level = 0
	bullet_speed_level = 0
	piercing_level = 0
	shield_timer = 0.0
	ability_speed_multiplier = 1.0
	chill_speed_multiplier = 1.0
	shield_changed.emit(false, 0.0)
	progression_changed.emit()


func _process(delta: float) -> void:
	if shield_timer > 0.0:
		shield_timer = maxf(0.0, shield_timer - delta)
		shield_changed.emit(shield_timer > 0.0, shield_timer)


func has_shield() -> bool:
	return shield_timer > 0.0


func activate_shield(duration: float) -> void:
	var dur := maxf(0.1, duration)
	shield_timer = maxf(shield_timer, dur)
	shield_changed.emit(true, shield_timer)


func apply_energy(energy: EnergyType, health_component: HealthComponent) -> void:
	if energy == null:
		return

	var summary := ""
	match energy.kind:
		EnergyType.Kind.RAPID_FIRE:
			rapid_fire_level = mini(rapid_fire_cap, rapid_fire_level + 1)
			summary = tr("Rapid Fire Lv.%d (%d%%)") % [rapid_fire_level, int(roundf(get_fire_rate_multiplier() * 100.0))]
		EnergyType.Kind.MOVE_SPEED:
			move_speed_level = mini(move_speed_cap, move_speed_level + 1)
			summary = tr("Move Speed Lv.%d (%d%%)") % [move_speed_level, int(roundf(get_move_speed_multiplier() * 100.0))]
		EnergyType.Kind.MULTI_SHOT:
			multi_shot_level = mini(multi_shot_cap, multi_shot_level + 1)
			summary = tr("Multi-Shot (%d-Way)") % get_projectile_count()
		EnergyType.Kind.DAMAGE:
			damage_level = mini(damage_cap, damage_level + 1)
			summary = tr("Damage Lv.%d (+%d%%)") % [damage_level, roundi(100.0 * (get_damage_multiplier() - 1.0))]
		EnergyType.Kind.BULLET_SPEED:
			bullet_speed_level = mini(bullet_speed_cap, bullet_speed_level + 1)
			summary = tr("Bullet Speed Lv.%d (+%d%%)") % [bullet_speed_level, roundi(100.0 * (get_bullet_speed_multiplier() - 1.0))]
		EnergyType.Kind.SHIELD:
			var dur := energy.duration if energy.duration > 0.0 else 5.0
			shield_timer = maxf(shield_timer, dur)
			shield_changed.emit(true, shield_timer)
			summary = tr("Shield Active (%.0fs)") % shield_timer
		EnergyType.Kind.REPAIR:
			var restored := 0.0
			if health_component != null:
				var before := health_component.current_hp
				var heal_amount := health_component.max_hp * clampf(energy.value, 0.0, 1.0)
				health_component.heal(heal_amount)
				restored = health_component.current_hp - before
			summary = tr("Repair (+%d HP)") % roundi(restored)
		EnergyType.Kind.PIERCING:
			piercing_level = mini(piercing_cap, piercing_level + 1)
			summary = tr("Piercing Lv.%d (+%d target)") % [piercing_level, piercing_level]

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
	return maxf(0.5, base * get_move_speed_multiplier() * ability_speed_multiplier * chill_speed_multiplier)


func get_effective_fire_cooldown() -> float:
	var base := _base_stats.fire_cooldown if _base_stats != null else 0.42
	var mult := get_fire_rate_multiplier() if (_weapon_def == null or _weapon_def.supports_rapid_fire) else 1.0
	var floor_cd := 0.055 if (_weapon_def != null and _weapon_def.behavior == WeaponDef.Behavior.GATLING) else 0.08
	return maxf(floor_cd, base / mult)


func get_effective_damage() -> float:
	var base := _base_stats.projectile_damage if _base_stats != null else 25.0
	var mult := get_damage_multiplier() if (_weapon_def == null or _weapon_def.supports_damage) else 1.0
	return maxf(1.0, base * mult)


func get_effective_projectile_speed() -> float:
	var base := _base_stats.projectile_speed if _base_stats != null else 16.0
	var mult := get_bullet_speed_multiplier() if (_weapon_def == null or _weapon_def.supports_bullet_speed) else 1.0
	return maxf(1.0, base * mult)


func get_projectile_count() -> int:
	if _weapon_def != null and not _weapon_def.supports_multi_shot:
		return 1
	match multi_shot_level:
		1:
			return 3
		2:
			return 5
		_:
			return 1


func get_pierce_count() -> int:
	var base := _weapon_def.base_pierce if _weapon_def != null else 0
	if _weapon_def != null and not _weapon_def.supports_piercing:
		return base
	return base + piercing_level
