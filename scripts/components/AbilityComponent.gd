class_name AbilityComponent
extends Node

## Manages two active ability slots (Q/E), durations, cooldowns, VFX, and Pause/Restart cleanup.

signal abilities_changed
signal ability_feedback(slot: int, message: String, is_error: bool)

const FEEDBACK := preload("res://scripts/combat/CombatFeedback.gd")

var _tank: BaseTank
var _slots: Array[Dictionary] = []


func _ready() -> void:
	_init_empty_slots()


func _init_empty_slots() -> void:
	if _slots.size() == 2:
		return
	_slots.clear()
	for i in range(2):
		_slots.append({
			"id": "",
			"def": null,
			"cooldown_remaining": 0.0,
			"active_remaining": 0.0,
		})


func setup(tank_ref: BaseTank, ability_q_id: String, ability_e_id: String) -> void:
	_tank = tank_ref
	_init_empty_slots()
	var ids: Array[String] = [ability_q_id, ability_e_id]
	for i in range(2):
		var ability_id: String = ids[i]
		var def := ArsenalCatalog.get_ability(ability_id) if not ability_id.is_empty() else null
		_slots[i]["id"] = ability_id if def != null else ""
		_slots[i]["def"] = def
		_slots[i]["cooldown_remaining"] = 0.0
		_slots[i]["active_remaining"] = 0.0
	if _tank != null:
		_tank.set_ability_speed_multiplier(1.0)
	abilities_changed.emit()


func reset() -> void:
	_init_empty_slots()
	for i in range(2):
		_slots[i]["cooldown_remaining"] = 0.0
		_slots[i]["active_remaining"] = 0.0
	if _tank != null:
		_tank.set_ability_speed_multiplier(1.0)
	abilities_changed.emit()


func _physics_process(delta: float) -> void:
	var dirty := false
	for i in range(_slots.size()):
		var slot_data := _slots[i]
		var def := slot_data["def"] as AbilityDef
		if def == null:
			continue
		if slot_data["active_remaining"] > 0.0:
			slot_data["active_remaining"] = maxf(0.0, float(slot_data["active_remaining"]) - delta)
			dirty = true
			if slot_data["active_remaining"] <= 0.0 and def.id == "ability_turbo_boost" and _tank != null:
				_tank.set_ability_speed_multiplier(1.0)
		if slot_data["cooldown_remaining"] > 0.0:
			slot_data["cooldown_remaining"] = maxf(0.0, float(slot_data["cooldown_remaining"]) - delta)
			dirty = true
	if dirty:
		abilities_changed.emit()


func get_slot_state(slot: int) -> Dictionary:
	_init_empty_slots()
	if slot < 0 or slot >= _slots.size():
		return {}
	return _slots[slot].duplicate()


func try_activate(slot: int) -> Dictionary:
	_init_empty_slots()
	if _tank == null or not _tank.is_alive() or get_tree().paused:
		return {"ok": false, "reason": "unavailable", "message": ""}
	if slot < 0 or slot >= _slots.size():
		return {"ok": false, "reason": "invalid_slot", "message": ""}

	var slot_data := _slots[slot]
	var def := slot_data["def"] as AbilityDef
	if def == null:
		return {"ok": false, "reason": "empty", "message": ""}
	if float(slot_data["cooldown_remaining"]) > 0.0:
		var msg := "%s on cooldown (%.1fs)" % [tr(def.display_name), float(slot_data["cooldown_remaining"])]
		ability_feedback.emit(slot, msg, true)
		return {"ok": false, "reason": "cooldown", "message": msg}

	match def.id:
		"ability_field_repair":
			var hp := _tank.health_component
			if hp == null or hp.current_hp >= hp.max_hp - 0.01:
				var full_msg := "Field Repair: HP already full"
				ability_feedback.emit(slot, full_msg, true)
				return {"ok": false, "reason": "full_hp", "message": full_msg}
			var before := hp.current_hp
			hp.heal(hp.max_hp * def.power_value)
			var healed := roundi(hp.current_hp - before)
			_spawn_vfx(def)
			ability_feedback.emit(slot, tr("Field Repair +%d HP") % healed, false)
		"ability_shield_pulse":
			if _tank.progression_component != null:
				_tank.progression_component.activate_shield(def.duration)
			_spawn_vfx(def)
			ability_feedback.emit(slot, tr("Shield Pulse (%.1fs)") % def.duration, false)
		"ability_turbo_boost":
			_tank.set_ability_speed_multiplier(def.power_value)
			_spawn_vfx(def)
			ability_feedback.emit(slot, "Turbo Boost!", false)

	slot_data["active_remaining"] = def.duration
	slot_data["cooldown_remaining"] = def.cooldown
	abilities_changed.emit()
	return {"ok": true, "reason": "activated", "message": def.display_name}


func _spawn_vfx(def: AbilityDef) -> void:
	if _tank == null or def.vfx_path.is_empty():
		return
	var tex := load(def.vfx_path) as Texture2D
	if tex == null:
		return
	var parent := _tank.get_parent()
	if parent == null:
		return
	FEEDBACK.flipbook(parent, _tank.global_position + Vector3.UP * 0.45, tex, 1.45, 0.42, true)
