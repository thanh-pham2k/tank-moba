class_name ProfileManager
extends RefCounted

## Manages local player profile, Credits, ownership, active loadout, and atomic JSON persistence.

signal profile_changed

const SCHEMA_VERSION := 1
const DEFAULT_SAVE_PATH := "user://tank_chaos_profile.json"
const DEFAULT_LANGUAGE := "vi"

static var _shared: ProfileManager

var save_path: String = DEFAULT_SAVE_PATH
var schema_version: int = SCHEMA_VERSION
var credits: int = 0
var language := DEFAULT_LANGUAGE
var owned_ids: Array[String] = []
var loadout: Dictionary = {}
var rewarded_match_tokens: Array[String] = []
var stats: Dictionary = {}
var claimed_missions: Array[String] = []
var settings: Dictionary = {}
var simulate_save_failure: bool = false


static func get_shared() -> ProfileManager:
	if _shared == null:
		_shared = ProfileManager.new(DEFAULT_SAVE_PATH)
		_shared.load_profile()
	return _shared


func _init(path: String = DEFAULT_SAVE_PATH) -> void:
	save_path = path
	_reset_in_memory()


func _reset_in_memory() -> void:
	schema_version = SCHEMA_VERSION
	credits = 0
	language = DEFAULT_LANGUAGE
	owned_ids = ArsenalCatalog.get_starter_ids()
	loadout = ArsenalCatalog.get_default_loadout()
	rewarded_match_tokens.clear()
	stats = {"wins": 0, "kills": 0, "pickups": 0}
	claimed_missions.clear()
	settings = _default_settings()


static func _default_settings() -> Dictionary:
	return {
		"quality": 0,
		"brightness": 1.0,
		"contrast": 1.0,
		"vfx_enabled": true,
		"master_volume": 1.0,
		"sfx_enabled": true,
		"auto_fire": true,
		"auto_focus": true,
		"language": "vi",
	}


func load_profile() -> bool:
	_reset_in_memory()
	if not FileAccess.file_exists(save_path):
		save_profile()
		profile_changed.emit()
		return true

	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		profile_changed.emit()
		return false

	var raw_text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		# Corrupted file: recover cleanly with playable starter profile.
		_reset_in_memory()
		save_profile()
		profile_changed.emit()
		return false

	var data: Dictionary = parsed
	credits = maxi(0, int(data.get("credits", 0)))
	var saved_language := String(data.get("language", DEFAULT_LANGUAGE))
	if saved_language in ["", "en", "vi"]:
		language = saved_language

	var raw_owned: Variant = data.get("owned_ids", [])
	owned_ids.clear()
	if typeof(raw_owned) == TYPE_ARRAY:
		for entry in raw_owned:
			var item_id := String(entry)
			if ArsenalCatalog.has_item(item_id) and not owned_ids.has(item_id):
				owned_ids.append(item_id)
	for starter_id in ArsenalCatalog.get_starter_ids():
		if not owned_ids.has(starter_id):
			owned_ids.append(starter_id)

	var raw_loadout: Variant = data.get("loadout", {})
	loadout = ArsenalCatalog.get_default_loadout()
	if typeof(raw_loadout) == TYPE_DICTIONARY:
		for slot: String in [
			ArsenalCatalog.SLOT_CHASSIS,
			ArsenalCatalog.SLOT_WEAPON,
			ArsenalCatalog.SLOT_ABILITY_Q,
			ArsenalCatalog.SLOT_ABILITY_E,
			ArsenalCatalog.SLOT_PASSIVE,
		]:
			var candidate := String(raw_loadout.get(slot, loadout[slot]))
			if candidate.is_empty():
				if ArsenalCatalog.is_slot_optional(slot):
					loadout[slot] = ""
			elif is_owned(candidate) and ArsenalCatalog.get_category(candidate) == ArsenalCatalog.category_for_slot(slot):
				loadout[slot] = candidate

	# Prevent duplicate ability in Q and E
	if not String(loadout[ArsenalCatalog.SLOT_ABILITY_Q]).is_empty() and loadout[ArsenalCatalog.SLOT_ABILITY_Q] == loadout[ArsenalCatalog.SLOT_ABILITY_E]:
		loadout[ArsenalCatalog.SLOT_ABILITY_E] = ""

	var raw_tokens: Variant = data.get("rewarded_match_tokens", [])
	rewarded_match_tokens.clear()
	if typeof(raw_tokens) == TYPE_ARRAY:
		for token in raw_tokens:
			var text := String(token)
			if not text.is_empty() and not rewarded_match_tokens.has(text):
				rewarded_match_tokens.append(text)
	if rewarded_match_tokens.size() > 64:
		rewarded_match_tokens = rewarded_match_tokens.slice(rewarded_match_tokens.size() - 64)

	var raw_stats: Variant = data.get("stats", {})
	if typeof(raw_stats) == TYPE_DICTIONARY:
		for k: String in ["wins", "kills", "pickups"]:
			stats[k] = maxi(0, int((raw_stats as Dictionary).get(k, 0)))

	var raw_claimed: Variant = data.get("claimed_missions", [])
	claimed_missions.clear()
	if typeof(raw_claimed) == TYPE_ARRAY:
		for m in raw_claimed:
			var mid := String(m)
			if not mid.is_empty() and not claimed_missions.has(mid):
				claimed_missions.append(mid)

	var raw_settings: Variant = data.get("settings", {})
	settings = _default_settings()
	if typeof(raw_settings) == TYPE_DICTIONARY:
		for k: String in settings:
			if (raw_settings as Dictionary).has(k):
				settings[k] = (raw_settings as Dictionary)[k]

	profile_changed.emit()
	return true


func save_profile() -> bool:
	if simulate_save_failure:
		return false
	var payload := {
		"schema_version": SCHEMA_VERSION,
		"credits": credits,
		"language": language,
		"owned_ids": owned_ids,
		"loadout": loadout,
		"rewarded_match_tokens": rewarded_match_tokens,
		"stats": stats,
		"claimed_missions": claimed_missions,
		"settings": settings,
	}
	var json_text := JSON.stringify(payload, "\t")
	var tmp_path := save_path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(json_text)
	file.flush()
	file.close()

	var abs_tmp := ProjectSettings.globalize_path(tmp_path)
	var abs_dst := ProjectSettings.globalize_path(save_path)
	var err := DirAccess.rename_absolute(abs_tmp, abs_dst)
	if err != OK:
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(abs_tmp)
		return false
	return true


func apply_language() -> void:
	var system_language := TranslationServer.standardize_locale(OS.get_locale()).get_slice("_", 0)
	var locale := language if not language.is_empty() else ("vi" if system_language == "vi" else "en")
	TranslationServer.set_locale(locale)


func set_language(value: String) -> bool:
	if value not in ["", "en", "vi"]:
		return false
	var previous := language
	language = value
	if not save_profile():
		language = previous
		return false
	apply_language()
	return true


func is_owned(item_id: String) -> bool:
	return owned_ids.has(item_id)


func is_equipped(item_id: String) -> bool:
	if item_id.is_empty():
		return false
	for key in loadout:
		if loadout[key] == item_id:
			return true
	return false


func get_loadout_snapshot() -> Dictionary:
	return loadout.duplicate(true)


func purchase_item(item_id: String) -> Dictionary:
	if not ArsenalCatalog.has_item(item_id):
		return {"ok": false, "reason": "unknown_item", "message": "Item not found."}
	if is_owned(item_id):
		return {"ok": false, "reason": "already_owned", "message": "Already owned."}

	var item := ArsenalCatalog.get_item(item_id)
	var price := int(item.get("price"))
	if credits < price:
		return {
			"ok": false,
			"reason": "insufficient_credits",
			"message": tr("Need %d more Credits.") % (price - credits),
		}

	var prev_credits := credits
	var prev_owned := owned_ids.duplicate()
	credits -= price
	owned_ids.append(item_id)
	if not save_profile():
		credits = prev_credits
		owned_ids = prev_owned
		return {"ok": false, "reason": "save_failed", "message": "Could not save purchase."}

	profile_changed.emit()
	return {"ok": true, "reason": "purchased", "message": tr("Purchased %s.") % tr(String(item.get("display_name")))}


func equip_item(slot: String, item_id: String) -> Dictionary:
	var expected_cat := ArsenalCatalog.category_for_slot(slot)
	if expected_cat.is_empty():
		return {"ok": false, "reason": "invalid_slot", "message": "Invalid slot."}

	if item_id.is_empty():
		if not ArsenalCatalog.is_slot_optional(slot):
			return {"ok": false, "reason": "required_slot", "message": "This slot cannot be empty."}
		var prev := loadout.duplicate(true)
		loadout[slot] = ""
		if not save_profile():
			loadout = prev
			return {"ok": false, "reason": "save_failed", "message": "Could not save loadout."}
		profile_changed.emit()
		return {"ok": true, "reason": "unequipped", "message": "Slot cleared."}

	if not ArsenalCatalog.has_item(item_id):
		return {"ok": false, "reason": "unknown_item", "message": "Item not found."}
	if ArsenalCatalog.get_category(item_id) != expected_cat:
		return {"ok": false, "reason": "slot_mismatch", "message": "Item does not fit this slot."}
	if not is_owned(item_id):
		return {"ok": false, "reason": "not_owned", "message": "Item is locked."}

	var prev_loadout := loadout.duplicate(true)
	if slot == ArsenalCatalog.SLOT_ABILITY_Q and loadout[ArsenalCatalog.SLOT_ABILITY_E] == item_id:
		loadout[ArsenalCatalog.SLOT_ABILITY_E] = loadout[ArsenalCatalog.SLOT_ABILITY_Q]
	elif slot == ArsenalCatalog.SLOT_ABILITY_E and loadout[ArsenalCatalog.SLOT_ABILITY_Q] == item_id:
		loadout[ArsenalCatalog.SLOT_ABILITY_Q] = loadout[ArsenalCatalog.SLOT_ABILITY_E]

	loadout[slot] = item_id
	if not save_profile():
		loadout = prev_loadout
		return {"ok": false, "reason": "save_failed", "message": "Could not save loadout."}

	profile_changed.emit()
	return {"ok": true, "reason": "equipped", "message": tr("Equipped %s.") % tr(String(ArsenalCatalog.get_item(item_id).get("display_name")))}


func reset_loadout_to_default() -> bool:
	var prev := loadout.duplicate(true)
	loadout = ArsenalCatalog.get_default_loadout()
	if not save_profile():
		loadout = prev
		return false
	profile_changed.emit()
	return true


func grant_match_reward(match_token: String, victory: bool, enemies_killed: int) -> Dictionary:
	if match_token.is_empty():
		return {"awarded": false, "amount": 0, "reason": "invalid_token", "total_credits": credits}
	if rewarded_match_tokens.has(match_token):
		return {"awarded": false, "amount": 0, "reason": "duplicate_match", "total_credits": credits}

	var cfg := ArsenalCatalog.get_reward_config()
	var kills := maxi(0, enemies_killed)
	var base := cfg.victory_credits if victory else (cfg.defeat_credits if kills >= cfg.min_kills_for_defeat_bonus else 0)
	var kill_bonus := kills * cfg.credits_per_kill
	var amount := base + kill_bonus
	if amount <= 0:
		return {"awarded": false, "amount": 0, "reason": "no_reward_earned", "total_credits": credits}

	var prev_credits := credits
	var prev_tokens := rewarded_match_tokens.duplicate()
	credits += amount
	rewarded_match_tokens.append(match_token)
	if rewarded_match_tokens.size() > 64:
		rewarded_match_tokens = rewarded_match_tokens.slice(rewarded_match_tokens.size() - 64)

	if not save_profile():
		credits = prev_credits
		rewarded_match_tokens = prev_tokens
		return {"awarded": false, "amount": 0, "reason": "save_failed", "total_credits": credits}

	profile_changed.emit()
	return {
		"awarded": true,
		"amount": amount,
		"base": base,
		"kill_bonus": kill_bonus,
		"reason": "victory" if victory else "defeat_participation",
		"total_credits": credits,
	}


func record_match_stats(victory: bool, kills: int, pickups: int) -> void:
	if victory:
		stats["wins"] = int(stats.get("wins", 0)) + 1
	stats["kills"] = int(stats.get("kills", 0)) + maxi(0, kills)
	stats["pickups"] = int(stats.get("pickups", 0)) + maxi(0, pickups)
	save_profile()
	profile_changed.emit()


func get_mission_list() -> Array[Dictionary]:
	return [
		{
			"id": "mission_wins_3",
			"title": "Thắng 3 trận",
			"progress": int(stats.get("wins", 0)),
			"target": 3,
			"reward": 150,
			"claimed": claimed_missions.has("mission_wins_3"),
		},
		{
			"id": "mission_kills_10",
			"title": "Hạ 10 kẻ địch",
			"progress": int(stats.get("kills", 0)),
			"target": 10,
			"reward": 120,
			"claimed": claimed_missions.has("mission_kills_10"),
		},
		{
			"id": "mission_pickups_5",
			"title": "Nhặt 5 Energy",
			"progress": int(stats.get("pickups", 0)),
			"target": 5,
			"reward": 90,
			"claimed": claimed_missions.has("mission_pickups_5"),
		},
	]


func claim_mission(mission_id: String) -> Dictionary:
	for m in get_mission_list():
		if m["id"] != mission_id:
			continue
		if m["claimed"]:
			return {"ok": false, "reason": "already_claimed", "amount": 0}
		if int(m["progress"]) < int(m["target"]):
			return {"ok": false, "reason": "incomplete", "amount": 0}
		var prev_credits := credits
		var prev_claimed := claimed_missions.duplicate()
		var reward := int(m["reward"])
		credits += reward
		claimed_missions.append(mission_id)
		if not save_profile():
			credits = prev_credits
			claimed_missions = prev_claimed
			return {"ok": false, "reason": "save_failed", "amount": 0}
		profile_changed.emit()
		return {"ok": true, "reason": "claimed", "amount": reward}
	return {"ok": false, "reason": "unknown_mission", "amount": 0}


func update_setting(key: String, value: Variant) -> void:
	settings[key] = value
	save_profile()
	profile_changed.emit()
