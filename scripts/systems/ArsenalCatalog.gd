class_name ArsenalCatalog
extends RefCounted

## Central catalog of Tank Chaos chassis, weapons, active abilities, passives, and reward config.

const CATEGORY_CHASSIS := "chassis"
const CATEGORY_WEAPON := "weapon"
const CATEGORY_ABILITY := "ability"
const CATEGORY_PASSIVE := "passive"

const SLOT_CHASSIS := "chassis"
const SLOT_WEAPON := "weapon"
const SLOT_ABILITY_Q := "ability_q"
const SLOT_ABILITY_E := "ability_e"
const SLOT_PASSIVE := "passive"

const DEFAULT_CHASSIS_ID := "chassis_vanguard"
const DEFAULT_WEAPON_ID := "weapon_standard_cannon"
const DEFAULT_ABILITY_Q_ID := "ability_shield_pulse"
const DEFAULT_ABILITY_E_ID := ""
const DEFAULT_PASSIVE_ID := ""

static var _initialized := false
static var _chassis: Array[ChassisDef] = []
static var _weapons: Array[WeaponDef] = []
static var _abilities: Array[AbilityDef] = []
static var _passives: Array[PassiveDef] = []
static var _by_id: Dictionary = {}
static var _reward_config: RewardConfig


static func _ensure_init() -> void:
	if _initialized:
		return
	_initialized = true

	_reward_config = RewardConfig.new()
	_reward_config.victory_credits = 120
	_reward_config.defeat_credits = 35
	_reward_config.credits_per_kill = 12
	_reward_config.min_kills_for_defeat_bonus = 1

	# Chassis (3)
	_register_chassis("chassis_vanguard", "Vanguard", "Balanced Bruiser",
		"Balanced armor, speed, and handling. Standard-issue frontline chassis.",
		"res://assets/ui/ui_p10_chassis_vanguard.png", 0, true,
		120.0, 6.0, 11.0, 16.0, "vanguard")
	_register_chassis("chassis_scout", "Scout", "High Mobility",
		"Lighter hull with faster top speed and quicker turret traverse for flanking.",
		"res://assets/ui/ui_p10_chassis_scout.png", 140, false,
		90.0, 7.3, 13.5, 19.0, "scout")
	_register_chassis("chassis_bulwark", "Bulwark", "Heavy Juggernaut",
		"Reinforced cheek plates and high durability at the cost of slower travel.",
		"res://assets/ui/ui_p10_chassis_bulwark.png", 180, false,
		175.0, 5.0, 9.0, 14.0, "bulwark")

	# Weapons (8): first 3 in P10.2 slice, remaining 5 in HUB-08 / P10.3
	_register_weapon("weapon_standard_cannon", "Standard Cannon", "Balanced All-Rounder",
		"Reliable medium-caliber cannon with steady cadence and crisp shell velocity.",
		"res://assets/ui/ui_p10_weapon_standard_cannon.png", 0, true,
		WeaponDef.Behavior.STANDARD, "standard_cannon",
		0.36, 28.0, 18.0, 2.0,
		0.0, 0.0, 0, 0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, Color(0.48, 0.95, 1.0),
		true, true, true, true, true,
		"All Energy pickups apply normally.")

	_register_weapon("weapon_gatling_gun", "Gatling Gun", "Rapid Suppression",
		"Rotary barrels fire high-cadence light rounds with slight spread.",
		"res://assets/ui/ui_p10_weapon_gatling_gun.png", 150, false,
		WeaponDef.Behavior.GATLING, "gatling_gun",
		0.14, 11.0, 20.5, 1.4,
		0.0, 0.0, 0, 0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 4.0, 0.72, Color(1.0, 0.86, 0.35),
		true, true, true, true, true,
		"Rapid Fire scales cadence (floor 0.06s); Multi-Shot fires tighter rotary bursts.")

	_register_weapon("weapon_rocket_launcher", "Rocket Launcher", "Area Demolition",
		"Fires heavy rockets that detonate in an area blast, damaging clustered enemies.",
		"res://assets/ui/ui_p10_weapon_rocket_launcher.png", 200, false,
		WeaponDef.Behavior.ROCKET, "rocket_launcher",
		0.72, 42.0, 13.5, 2.1,
		2.15, 0.75, 0, 0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.45, Color(1.0, 0.56, 0.20),
		true, true, false, true, true,
		"Piercing expands blast radius (+0.45m/lv) instead of passing through targets.")

	_register_weapon("weapon_railgun", "Railgun", "Long-Range Piercer",
		"Electromagnetic slug penetrates multiple tanks at extreme speed.",
		"res://assets/ui/ui_p10_weapon_railgun.png", 260, false,
		WeaponDef.Behavior.RAILGUN, "railgun",
		0.78, 48.0, 30.0, 1.5,
		0.0, 0.0, 2, 0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.15, Color(0.55, 0.92, 1.0),
		true, false, true, true, true,
		"Base Pierce 2; Piercing adds extra targets. Multi-Shot does not split the rail slug.")

	_register_weapon("weapon_tesla_cannon", "Tesla Cannon", "Chain Arc",
		"Discharges a lightning bolt that arcs to nearby enemy tanks on impact.",
		"res://assets/ui/ui_p10_weapon_tesla_cannon.png", 240, false,
		WeaponDef.Behavior.TESLA, "tesla_cannon",
		0.48, 24.0, 21.0, 1.4,
		0.0, 0.0, 0, 2, 4.8, 0.65, 0.0, 0.0, 0.0, 0.0, 0.0, 1.1, Color(0.64, 0.76, 1.0),
		true, true, false, true, true,
		"Piercing adds +1 chain jump per level instead of projectile pass-through.")

	_register_weapon("weapon_cryo_cannon", "Cryo Cannon", "Frost Control",
		"Launches sub-zero bolts that chill enemy tanks, slowing movement and fire.",
		"res://assets/ui/ui_p10_weapon_cryo_cannon.png", 210, false,
		WeaponDef.Behavior.CRYO, "cryo_cannon",
		0.40, 22.0, 17.5, 1.8,
		0.0, 0.0, 0, 0, 0.0, 0.0, 0.45, 2.6, 0.0, 0.0, 0.0, 1.1, Color(0.50, 0.95, 1.0),
		true, true, true, true, true,
		"All Energy pickups apply; Piercing can chill multiple lined-up targets.")

	_register_weapon("weapon_flamethrower", "Flamethrower", "Close-Range Burn",
		"Projects short-range thermal jets that ignite targets with burn damage over time.",
		"res://assets/ui/ui_p10_weapon_flamethrower.png", 220, false,
		WeaponDef.Behavior.FLAMETHROWER, "flamethrower",
		0.16, 8.0, 11.5, 0.46,
		0.0, 0.0, 0, 0, 0.0, 0.0, 0.0, 0.0, 12.0, 2.4, 8.5, 1.3, Color(1.0, 0.48, 0.14),
		true, true, false, true, false,
		"Short range; Bullet Speed is fixed. Piercing extends burn duration (+0.6s/lv).")

	_register_weapon("weapon_plasma_cannon", "Plasma Cannon", "Heavy Energy Orb",
		"Fires high-energy plasma orbs that deal heavy impact and compact plasma splash.",
		"res://assets/ui/ui_p10_weapon_plasma_cannon.png", 280, false,
		WeaponDef.Behavior.PLASMA, "plasma_cannon",
		0.58, 38.0, 15.5, 1.9,
		1.45, 0.55, 0, 0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.35, Color(0.32, 0.85, 1.0),
		true, true, true, true, true,
		"All Energy pickups apply; Piercing passes through while pulsing compact splash.")

	# Active Abilities (3)
	_register_ability("ability_shield_pulse", "Shield Pulse", "Defense",
		"Projects a temporary energy barrier that blocks incoming damage for 3.0s.",
		"res://assets/ui/ui_p10_ability_hud_icons_shield_pulse.png", 0, true,
		3.0, 11.0, 1.0, "res://assets/vfx/vfx_shield_pulse_3x3.png", Color(0.30, 0.90, 1.0))

	_register_ability("ability_turbo_boost", "Turbo Boost", "Mobility",
		"Surges engine output (+55% speed) for 2.4s to dodge or flank.",
		"res://assets/ui/ui_p10_ability_hud_icons_turbo_boost.png", 110, false,
		2.4, 9.0, 1.55, "res://assets/vfx/vfx_turbo_boost_3x3.png", Color(1.0, 0.72, 0.20))

	_register_ability("ability_field_repair", "Field Repair", "Sustain",
		"Restores 35% of max HP immediately. Blocked at full HP without consuming cooldown.",
		"res://assets/ui/ui_p10_ability_hud_icons_field_repair.png", 120, false,
		0.4, 14.0, 0.35, "res://assets/vfx/vfx_field_repair_3x3.png", Color(0.35, 0.95, 0.65))

	# Passives (3)
	_register_passive("passive_armor_plate", "Armor Plate", "Survivability",
		"Adds +30 Max HP at match start.",
		"res://assets/ui/ui_p10_shop_equipment_icons_armor_plate.png", 100, false,
		PassiveDef.StatKey.MAX_HP_BONUS, 30.0)

	_register_passive("passive_grippy_tracks", "Grippy Tracks", "Traction",
		"Increases base movement speed by +12% and improves terrain traction.",
		"res://assets/ui/ui_p10_shop_equipment_icons_grippy_tracks.png", 110, false,
		PassiveDef.StatKey.MOVE_SPEED_MULT, 1.12)

	_register_passive("passive_loader_kit", "Loader Kit", "Ordnance",
		"Improves base fire rate by +15% (shorter weapon cooldown).",
		"res://assets/ui/ui_p10_shop_equipment_icons_loader_kit.png", 130, false,
		PassiveDef.StatKey.FIRE_RATE_MULT, 1.15)


static func _register_chassis(id: String, display_name: String, role: String, desc: String,
		icon_path: String, price: int, starter: bool, max_hp: float, move_speed: float,
		chassis_turn: float, turret_turn: float, visual_style: String) -> void:
	var c := ChassisDef.new()
	c.id = id
	c.display_name = display_name
	c.role = role
	c.description = desc
	c.icon_path = icon_path
	c.price = price
	c.starter = starter
	c.max_hp = max_hp
	c.move_speed = move_speed
	c.chassis_turn_speed = chassis_turn
	c.turret_turn_speed = turret_turn
	c.visual_style = visual_style
	_chassis.append(c)
	_by_id[id] = {"category": CATEGORY_CHASSIS, "def": c}


static func _register_weapon(id: String, display_name: String, role: String, desc: String,
		icon_path: String, price: int, starter: bool, behavior: WeaponDef.Behavior, visual_style: String,
		cooldown: float, damage: float, speed: float, lifetime: float,
		splash_radius: float, splash_ratio: float, base_pierce: int,
		chain_count: int, chain_range: float, chain_ratio: float,
		slow_ratio: float, slow_dur: float, burn_dps: float, burn_dur: float,
		spread_deg: float, proj_scale: float, proj_color: Color,
		sup_rf: bool, sup_ms: bool, sup_pr: bool, sup_dm: bool, sup_bs: bool,
		energy_notes: String) -> void:
	var w := WeaponDef.new()
	w.id = id
	w.display_name = display_name
	w.role = role
	w.description = desc
	w.icon_path = icon_path
	w.price = price
	w.starter = starter
	w.behavior = behavior
	w.visual_style = visual_style
	w.fire_cooldown = cooldown
	w.projectile_damage = damage
	w.projectile_speed = speed
	w.projectile_lifetime = lifetime
	w.splash_radius = splash_radius
	w.splash_damage_ratio = splash_ratio
	w.base_pierce = base_pierce
	w.chain_count = chain_count
	w.chain_range = chain_range
	w.chain_damage_ratio = chain_ratio
	w.slow_ratio = slow_ratio
	w.slow_duration = slow_dur
	w.burn_dps = burn_dps
	w.burn_duration = burn_dur
	w.spread_deg = spread_deg
	w.projectile_scale = proj_scale
	w.projectile_color = proj_color
	w.supports_rapid_fire = sup_rf
	w.supports_multi_shot = sup_ms
	w.supports_piercing = sup_pr
	w.supports_damage = sup_dm
	w.supports_bullet_speed = sup_bs
	w.energy_notes = energy_notes
	_weapons.append(w)
	_by_id[id] = {"category": CATEGORY_WEAPON, "def": w}


static func _register_ability(id: String, display_name: String, role: String, desc: String,
		icon_path: String, price: int, starter: bool, duration: float, cooldown: float,
		power_value: float, vfx_path: String, accent_color: Color) -> void:
	var a := AbilityDef.new()
	a.id = id
	a.display_name = display_name
	a.role = role
	a.description = desc
	a.icon_path = icon_path
	a.price = price
	a.starter = starter
	a.duration = duration
	a.cooldown = cooldown
	a.power_value = power_value
	a.vfx_path = vfx_path
	a.accent_color = accent_color
	_abilities.append(a)
	_by_id[id] = {"category": CATEGORY_ABILITY, "def": a}


static func _register_passive(id: String, display_name: String, role: String, desc: String,
		icon_path: String, price: int, starter: bool, stat_key: PassiveDef.StatKey, stat_value: float) -> void:
	var p := PassiveDef.new()
	p.id = id
	p.display_name = display_name
	p.role = role
	p.description = desc
	p.icon_path = icon_path
	p.price = price
	p.starter = starter
	p.stat_key = stat_key
	p.stat_value = stat_value
	_passives.append(p)
	_by_id[id] = {"category": CATEGORY_PASSIVE, "def": p}


static func get_chassis_list() -> Array[ChassisDef]:
	_ensure_init()
	return _chassis


static func get_weapon_list() -> Array[WeaponDef]:
	_ensure_init()
	return _weapons


static func get_ability_list() -> Array[AbilityDef]:
	_ensure_init()
	return _abilities


static func get_passive_list() -> Array[PassiveDef]:
	_ensure_init()
	return _passives


static func get_reward_config() -> RewardConfig:
	_ensure_init()
	return _reward_config


static func has_item(item_id: String) -> bool:
	_ensure_init()
	return _by_id.has(item_id)


static func get_category(item_id: String) -> String:
	_ensure_init()
	if not _by_id.has(item_id):
		return ""
	return _by_id[item_id]["category"]


static func get_item(item_id: String) -> Resource:
	_ensure_init()
	if not _by_id.has(item_id):
		return null
	return _by_id[item_id]["def"]


static func get_chassis(item_id: String) -> ChassisDef:
	var item := get_item(item_id)
	return item as ChassisDef


static func get_weapon(item_id: String) -> WeaponDef:
	var item := get_item(item_id)
	return item as WeaponDef


static func get_ability(item_id: String) -> AbilityDef:
	var item := get_item(item_id)
	return item as AbilityDef


static func get_passive(item_id: String) -> PassiveDef:
	var item := get_item(item_id)
	return item as PassiveDef


static func get_starter_ids() -> Array[String]:
	_ensure_init()
	var out: Array[String] = []
	for item_id: String in _by_id:
		var def: Resource = _by_id[item_id]["def"]
		if def.get("starter") == true:
			out.append(item_id)
	return out


static func get_default_loadout() -> Dictionary:
	return {
		SLOT_CHASSIS: DEFAULT_CHASSIS_ID,
		SLOT_WEAPON: DEFAULT_WEAPON_ID,
		SLOT_ABILITY_Q: DEFAULT_ABILITY_Q_ID,
		SLOT_ABILITY_E: DEFAULT_ABILITY_E_ID,
		SLOT_PASSIVE: DEFAULT_PASSIVE_ID,
	}


static func category_for_slot(slot: String) -> String:
	match slot:
		SLOT_CHASSIS:
			return CATEGORY_CHASSIS
		SLOT_WEAPON:
			return CATEGORY_WEAPON
		SLOT_ABILITY_Q, SLOT_ABILITY_E:
			return CATEGORY_ABILITY
		SLOT_PASSIVE:
			return CATEGORY_PASSIVE
		_:
			return ""


static func is_slot_optional(slot: String) -> bool:
	return slot == SLOT_ABILITY_Q or slot == SLOT_ABILITY_E or slot == SLOT_PASSIVE


static func build_tank_stats(loadout: Dictionary) -> TankStats:
	_ensure_init()
	var chassis := get_chassis(String(loadout.get(SLOT_CHASSIS, DEFAULT_CHASSIS_ID)))
	if chassis == null:
		chassis = get_chassis(DEFAULT_CHASSIS_ID)
	var weapon := get_weapon(String(loadout.get(SLOT_WEAPON, DEFAULT_WEAPON_ID)))
	if weapon == null:
		weapon = get_weapon(DEFAULT_WEAPON_ID)
	var passive := get_passive(String(loadout.get(SLOT_PASSIVE, "")))

	var stats := TankStats.new()
	stats.team = 0
	stats.max_hp = chassis.max_hp
	stats.move_speed = chassis.move_speed
	stats.chassis_turn_speed = chassis.chassis_turn_speed
	stats.turret_turn_speed = chassis.turret_turn_speed
	stats.fire_cooldown = weapon.fire_cooldown
	stats.projectile_damage = weapon.projectile_damage
	stats.projectile_speed = weapon.projectile_speed
	stats.projectile_lifetime = weapon.projectile_lifetime

	if passive != null:
		match passive.stat_key:
			PassiveDef.StatKey.MAX_HP_BONUS:
				stats.max_hp += passive.stat_value
			PassiveDef.StatKey.MOVE_SPEED_MULT:
				stats.move_speed *= passive.stat_value
			PassiveDef.StatKey.FIRE_RATE_MULT:
				stats.fire_cooldown = maxf(0.06, stats.fire_cooldown / maxf(0.1, passive.stat_value))

	return stats
