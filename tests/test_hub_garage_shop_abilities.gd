extends SceneTree

## Automated headless verification for Tank Chaos P10 (HUB-01 through HUB-08).

const MAIN_SCENE := preload("res://scenes/Main.tscn")
const ARENA_SCENE := preload("res://scenes/Arena.tscn")

var _failures: Array[String] = []
var _temp_files: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)
	else:
		print("PASS: " + msg)


func _step_physics(frames: int) -> void:
	for _i in range(frames):
		await physics_frame


func _initialize() -> void:
	create_timer(30.0).timeout.connect(func():
		push_error("WATCHDOG TIMEOUT")
		_cleanup_temp_files()
		quit(1)
	)
	call_deferred("_run_all")


func _make_temp_profile_path(tag: String) -> String:
	var path := "user://test_p10_%s_%d.json" % [tag, Time.get_ticks_usec()]
	_temp_files.append(path)
	return path


func _cleanup_temp_files() -> void:
	for p in _temp_files:
		var abs_p := ProjectSettings.globalize_path(p)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(abs_p)
		if FileAccess.file_exists(p + ".tmp"):
			DirAccess.remove_absolute(abs_p + ".tmp")


func _run_all() -> void:
	print("=== Starting Tank Chaos P10 HUB/Garage/Shop/Weapons/Abilities Tests ===")
	_test_profile_save_load_and_recovery()
	_test_shop_and_rewards()
	_test_missions_and_settings()
	await _test_language_selection()
	await _test_hub_navigation_and_match_flow()
	await _test_weapons_and_chassis()
	await _test_abilities_and_passives()
	_cleanup_temp_files()

	if _failures.is_empty():
		print("=== ALL P10 TESTS PASSED ===")
		quit(0)
	else:
		push_error("=== P10 TESTS FAILED (%d) ===" % _failures.size())
		quit(1)


func _test_language_selection() -> void:
	var previous_locale := TranslationServer.get_locale()
	var path := _make_temp_profile_path("language")
	var profile := ProfileManager.new(path)
	profile.load_profile()
	_assert(profile.language == "vi", "New profile defaults to Vietnamese")
	profile.credits = 23
	var main := MAIN_SCENE.instantiate() as Main
	main.set_profile(profile)
	root.add_child(main)
	main.hud._language_option.item_selected.emit(2)
	_assert(TranslationServer.get_locale() == "vi" and main.hud._hub_credits_label.text == "23 xu",
		"Vietnamese switch localizes live HUB balances")
	var reloaded := ProfileManager.new(path)
	reloaded.load_profile()
	_assert(reloaded.language == "vi" and reloaded.credits == 23, "Language and credits survive a save/reload")
	main.hud.open_shop("passive_armor_plate")
	_assert(main.hud.shop_overlay._detail_desc.text == "Tăng 30 máu tối đa khi bắt đầu trận."
		and profile.purchase_item("passive_armor_plate").message == "Cần thêm 77 xu.",
		"Vietnamese inventory details and purchase feedback localize values")
	main._return_to_hub()
	main.hud._language_option.item_selected.emit(1)
	_assert(TranslationServer.get_locale() == "en" and main.hud._hub_credits_label.text == "23 Credits",
		"English can be restored live")
	profile.simulate_save_failure = true
	main.hud._language_option.item_selected.emit(2)
	_assert(profile.language == "en" and TranslationServer.get_locale() == "en",
		"Failed settings save leaves the current language selected")
	profile.simulate_save_failure = false
	main.hud._language_option.item_selected.emit(0)
	reloaded.load_profile()
	_assert(reloaded.language.is_empty(), "Explicit system-language choice survives reload")
	root.remove_child(main)
	main.queue_free()
	paused = false
	TranslationServer.set_locale(previous_locale)
	await process_frame


func _test_profile_save_load_and_recovery() -> void:
	var path := _make_temp_profile_path("profile")
	var pm := ProfileManager.new(path)
	_assert(pm.load_profile(), "Missing profile initializes cleanly")
	_assert(pm.credits == 0 and pm.is_owned("chassis_vanguard") and pm.is_owned("weapon_standard_cannon")
		and pm.is_owned("ability_shield_pulse"), "Starter profile owns default items")

	# Corrupted JSON recovery
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{not valid json")
	f.close()
	var recovered := ProfileManager.new(path)
	_assert(not recovered.load_profile(), "Corrupted JSON reports recovery")
	_assert(recovered.loadout[ArsenalCatalog.SLOT_CHASSIS] == "chassis_vanguard"
		and recovered.loadout[ArsenalCatalog.SLOT_WEAPON] == "weapon_standard_cannon",
		"Corrupted JSON recovers valid starter loadout")

	# Unknown IDs, missing fields, duplicate abilities
	var bad_data := {
		"credits": 250,
		"owned_ids": ["chassis_vanguard", "weapon_deleted_99", "ability_turbo_boost"],
		"loadout": {
			"chassis": "chassis_deleted",
			"weapon": "weapon_standard_cannon",
			"ability_q": "ability_turbo_boost",
			"ability_e": "ability_turbo_boost",
		}
	}
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(bad_data))
	f.close()
	var sanitized := ProfileManager.new(path)
	_assert(sanitized.load_profile() and sanitized.credits == 250, "Loads valid credits from partial profile")
	_assert(not sanitized.is_owned("weapon_deleted_99"), "Unknown IDs are stripped on load")
	_assert(sanitized.loadout[ArsenalCatalog.SLOT_CHASSIS] == "chassis_vanguard", "Unknown equipped chassis falls back to starter")
	_assert(sanitized.loadout[ArsenalCatalog.SLOT_ABILITY_Q] == "ability_turbo_boost"
		and sanitized.loadout[ArsenalCatalog.SLOT_ABILITY_E] == "", "Duplicate Q/E ability is deduplicated on load")

	# Authoritative equip checks
	var unowned_res := sanitized.equip_item(ArsenalCatalog.SLOT_CHASSIS, "chassis_scout")
	_assert(not unowned_res["ok"] and unowned_res["reason"] == "not_owned", "Rejects equipping unowned item")
	var mismatch_res := sanitized.equip_item(ArsenalCatalog.SLOT_CHASSIS, "weapon_standard_cannon")
	_assert(not mismatch_res["ok"] and mismatch_res["reason"] == "slot_mismatch", "Rejects slot mismatch")
	var empty_req := sanitized.equip_item(ArsenalCatalog.SLOT_WEAPON, "")
	_assert(not empty_req["ok"] and empty_req["reason"] == "required_slot", "Rejects clearing required weapon slot")


func _test_shop_and_rewards() -> void:
	var path := _make_temp_profile_path("shop")
	var pm := ProfileManager.new(path)
	pm.load_profile()

	var poor_res := pm.purchase_item("chassis_scout")
	_assert(not poor_res["ok"] and poor_res["reason"] == "insufficient_credits", "Insufficient credits rejected")
	_assert(not pm.is_owned("chassis_scout") and pm.credits == 0, "Failed purchase mutates no state")

	var rw1 := pm.grant_match_reward("tok_1", true, 5)
	_assert(rw1["awarded"] and rw1["amount"] == 180 and pm.credits == 180, "Victory grants 120 + 5*12 = 180 Credits")
	var rw_dup := pm.grant_match_reward("tok_1", true, 5)
	_assert(not rw_dup["awarded"] and pm.credits == 180, "Duplicate match token does not double-award")
	var rw_defeat0 := pm.grant_match_reward("tok_2", false, 0)
	_assert(not rw_defeat0["awarded"] and pm.credits == 180, "Defeat with 0 kills grants 0 Credits")
	var rw_defeat2 := pm.grant_match_reward("tok_3", false, 2)
	_assert(rw_defeat2["awarded"] and rw_defeat2["amount"] == 59 and pm.credits == 239, "Defeat with 2 kills grants 35 + 24 = 59 Credits")

	# Save failure rollback
	pm.simulate_save_failure = true
	var fail_buy := pm.purchase_item("chassis_scout")
	_assert(not fail_buy["ok"] and fail_buy["reason"] == "save_failed" and pm.credits == 239 and not pm.is_owned("chassis_scout"),
		"Save failure rolls back purchase atomically")
	pm.simulate_save_failure = false

	# Successful purchase + duplicate guard + reload persistence
	var ok_buy := pm.purchase_item("chassis_scout")
	_assert(ok_buy["ok"] and pm.is_owned("chassis_scout") and pm.credits == 99, "Purchase deducts 140 Credits and grants Scout")
	var dup_buy := pm.purchase_item("chassis_scout")
	_assert(not dup_buy["ok"] and dup_buy["reason"] == "already_owned", "Duplicate purchase rejected")

	pm.equip_item(ArsenalCatalog.SLOT_CHASSIS, "chassis_scout")
	var reloaded := ProfileManager.new(path)
	reloaded.load_profile()
	_assert(reloaded.credits == 99 and reloaded.is_owned("chassis_scout")
		and reloaded.loadout[ArsenalCatalog.SLOT_CHASSIS] == "chassis_scout",
		"Credits, ownership, and loadout persist across reload")


func _test_missions_and_settings() -> void:
	var path := _make_temp_profile_path("missions")
	var pm := ProfileManager.new(path)
	pm.load_profile()

	var incomplete := pm.claim_mission("mission_wins_3")
	_assert(not incomplete["ok"] and incomplete["reason"] == "incomplete", "Rejects claiming incomplete mission")

	pm.record_match_stats(true, 5, 5)
	pm.record_match_stats(true, 5, 0)
	pm.record_match_stats(true, 0, 0)
	var claim_wins := pm.claim_mission("mission_wins_3")
	_assert(claim_wins["ok"] and claim_wins["amount"] == 150 and pm.credits == 150, "Claiming completed mission awards 150 xu")
	var dup_claim := pm.claim_mission("mission_wins_3")
	_assert(not dup_claim["ok"] and dup_claim["reason"] == "already_claimed" and pm.credits == 150,
		"Duplicate mission claim is blocked")

	pm.update_setting("auto_fire", false)
	pm.update_setting("master_volume", 0.5)
	var reloaded := ProfileManager.new(path)
	reloaded.load_profile()
	_assert(reloaded.claimed_missions.has("mission_wins_3")
		and not bool(reloaded.settings.get("auto_fire", true))
		and is_equal_approx(float(reloaded.settings.get("master_volume", 1.0)), 0.5),
		"Missions and settings persist across reload")


func _test_hub_navigation_and_match_flow() -> void:
	var path := _make_temp_profile_path("flow")
	var pm := ProfileManager.new(path)
	pm.load_profile()
	pm.credits = 500
	pm.save_profile()

	var main := MAIN_SCENE.instantiate() as Main
	main.intro_enabled = false
	main.set_profile(pm)
	root.add_child(main)
	await process_frame

	_assert(main.state == Main.MatchState.READY and paused
		and main.hud.ready_panel.visible and main.hud.hub_backdrop.visible,
		"Game boots into HUB with gameplay paused")

	# Responsive layout check at 1280x720, 900x900, 1920x540
	for vp_size: Vector2i in [Vector2i(1280, 720), Vector2i(900, 900), Vector2i(1920, 540)]:
		root.size = vp_size
		await process_frame
		_assert(main.hud.ready_panel.get_rect().end.x <= vp_size.x + 2,
			"HUB fits within %dx%d viewport" % [vp_size.x, vp_size.y])
	root.size = Vector2i(1280, 720)
	await process_frame

	# Open Shop from HUB, buy Gatling Gun, jump to Garage, equip it
	main.hud.shop_button.pressed.emit()
	_assert(main.hud.shop_overlay.visible and not main.hud.ready_panel.visible, "Shop opens from HUB")
	main.hud.shop_overlay.select_item("weapon_gatling_gun")
	main.hud.shop_overlay._on_buy_pressed()
	_assert(pm.is_owned("weapon_gatling_gun") and pm.credits == 350, "Bought Gatling Gun in Shop UI")
	main.hud.shop_overlay._garage_btn.pressed.emit()
	_assert(main.hud.garage_overlay.visible and not main.hud.shop_overlay.visible, "Jumped from Shop to Garage")
	main.hud.garage_overlay._on_equip_pressed(0)
	_assert(pm.loadout[ArsenalCatalog.SLOT_WEAPON] == "weapon_gatling_gun", "Equipped Gatling Gun in Garage")
	main.hud.garage_overlay._back_btn.pressed.emit()
	_assert(main.hud.ready_panel.visible and not main.hud.garage_overlay.visible, "Back from Garage returns to HUB")

	# Open Missions and Settings from HUB
	main.hud.missions_button.pressed.emit()
	_assert(main.hud.missions_overlay.visible and not main.hud.ready_panel.visible, "Missions opens from HUB")
	main.hud.missions_overlay._back_btn.pressed.emit()
	_assert(main.hud.ready_panel.visible and not main.hud.missions_overlay.visible, "Back from Missions returns to HUB")

	main.hud.settings_button.pressed.emit()
	_assert(main.hud.settings_overlay.visible and not main.hud.ready_panel.visible, "Settings opens from HUB")
	main.hud.settings_overlay._back_btn.pressed.emit()
	_assert(main.hud.ready_panel.visible and not main.hud.settings_overlay.visible, "Back from Settings returns to HUB")

	# Start match -> verify loadout applied -> Pause -> Return to HUB (no reward)
	main.begin_match()
	_assert(main.state == Main.MatchState.PLAYING and not paused, "Match starts from HUB")
	_assert(main.arena.player_tank.weapon_def.id == "weapon_gatling_gun", "Equipped weapon active in Arena")
	main.toggle_pause()
	_assert(main.state == Main.MatchState.PAUSED and main.hud.pause_panel.visible, "Pause panel opens")
	(main.hud.pause_panel.get_node("VBox/ReturnToHub") as Button).pressed.emit()
	_assert(main.state == Main.MatchState.READY and main.hud.ready_panel.visible and pm.credits == 350,
		"Return to HUB mid-match pauses game and grants no Credits")

	# Preview tank must stay isolated from combat groups/damage and remain alive on HUB return
	var preview_tank := main.hud.hub_preview._tank
	_assert(is_instance_valid(preview_tank) and not preview_tank.is_in_group("player")
		and preview_tank.take_damage(9999.0, 1) == BaseTank.HitResult.IGNORED
		and preview_tank.is_alive(),
		"HUB preview tank is isolated from player group and ignores damage")

	var preview_rig := main.hud.hub_preview
	var yaw_before := preview_rig._turntable.rotation.y
	await process_frame
	await process_frame
	_assert(is_equal_approx(preview_rig._turntable.rotation.y, yaw_before),
		"HUB preview tank does not auto-rotate")
	var drag := InputEventScreenDrag.new()
	drag.relative = Vector2(50.0, 0.0)
	preview_rig._gui_input(drag)
	_assert(preview_rig._turntable.rotation.y > yaw_before,
		"HUB preview tank rotates on user drag input")

	# Start match -> Victory -> Restart does not double-award
	main.begin_match()
	for enemy in main.arena.enemy_tanks.duplicate():
		if is_instance_valid(enemy):
			enemy.take_damage(9999.0, 0)
	await process_frame
	_assert(main.state == Main.MatchState.VICTORY and pm.credits == 530, "Victory awards +180 Credits once")
	main.restart_match()
	_assert(main.state == Main.MatchState.PLAYING and main.arena.player_tank.weapon_def.id == "weapon_gatling_gun"
		and pm.credits == 530, "Restart preserves loadout and does not double-award")

	root.remove_child(main)
	main.queue_free()
	await process_frame


func _test_weapons_and_chassis() -> void:
	var arena := ARENA_SCENE.instantiate() as Arena
	arena.layout_id = 1
	arena.enemy_count = 3
	arena.intro_enabled = false
	root.add_child(arena)
	await _step_physics(2)

	# Verify all 3 chassis stats & collider parity
	for spec: Array in [
		["chassis_vanguard", 120.0, 6.0],
		["chassis_scout", 90.0, 7.3],
		["chassis_bulwark", 175.0, 5.0],
	]:
		var lo := ArsenalCatalog.get_default_loadout()
		lo[ArsenalCatalog.SLOT_CHASSIS] = spec[0]
		arena.player_tank.apply_loadout(lo)
		var shape := (arena.player_tank.get_node("CollisionShape3D") as CollisionShape3D).shape as BoxShape3D
		_assert(is_equal_approx(arena.player_tank.health_component.max_hp, spec[1])
			and is_equal_approx(arena.player_tank.movement_component.move_speed, spec[2])
			and is_equal_approx(shape.size.x, 0.84),
			"Chassis %s applies HP/speed with preserved 0.84m collider" % spec[0])

	# Verify all 8 weapons fire and execute special behaviors
	var controller := arena.player_tank.get_node("PlayerController") as PlayerController
	controller.set_manual_input(Vector2.ZERO, arena.player_tank.position + Vector3.FORWARD, false)
	var enemies := arena.enemy_tanks
	for e in enemies:
		e.get_node("NPCController").set_physics_process(false)
		e.health_component.max_hp = 500.0
		e.health_component.current_hp = 500.0

	for weapon_def in ArsenalCatalog.get_weapon_list():
		var lo := ArsenalCatalog.get_default_loadout()
		lo[ArsenalCatalog.SLOT_WEAPON] = weapon_def.id
		arena.player_tank.apply_loadout(lo)
		arena.player_tank.weapon_component.aim_turret_at(enemies[0].global_position, 0.1, true)
		var proj := arena.player_tank.weapon_component.fire()
		_assert(proj != null, "Weapon %s fires projectile" % weapon_def.id)
		if proj != null:
			proj.queue_free()
	await _step_physics(2)

	# Test Rocket AoE splash (direct + nearby enemy, no double hit on direct target)
	var rocket_lo := ArsenalCatalog.get_default_loadout()
	rocket_lo[ArsenalCatalog.SLOT_WEAPON] = "weapon_rocket_launcher"
	arena.player_tank.apply_loadout(rocket_lo)
	enemies[0].global_position = arena.player_tank.global_position + Vector3(0, 0, -4.0)
	enemies[1].global_position = enemies[0].global_position + Vector3(1.4, 0, 0)
	enemies[0].health_component.current_hp = 500.0
	enemies[1].health_component.current_hp = 500.0
	arena.player_tank.weapon_component.aim_turret_at(enemies[0].global_position, 0.1, true)
	arena.player_tank.weapon_component.fire()
	await _step_physics(25)
	_assert(is_equal_approx(enemies[0].health_component.current_hp, 500.0 - 42.0),
		"Rocket direct hit deals 42 dmg without double-counting splash")
	_assert(enemies[1].health_component.current_hp < 500.0,
		"Rocket splash damages nearby enemy in blast radius")

	# Test Tesla chain lightning
	var tesla_lo := ArsenalCatalog.get_default_loadout()
	tesla_lo[ArsenalCatalog.SLOT_WEAPON] = "weapon_tesla_cannon"
	arena.player_tank.apply_loadout(tesla_lo)
	enemies[1].global_position = enemies[0].global_position + Vector3(2.5, 0, 0)
	enemies[0].health_component.current_hp = 500.0
	enemies[1].health_component.current_hp = 500.0
	arena.player_tank.weapon_component.aim_turret_at(enemies[0].global_position, 0.1, true)
	arena.player_tank.weapon_component.fire()
	await _step_physics(16)
	_assert(enemies[0].health_component.current_hp < 500.0 and enemies[1].health_component.current_hp < 500.0,
		"Tesla Cannon chains lightning to nearby enemy")

	# Test Cryo chill slow
	var cryo_lo := ArsenalCatalog.get_default_loadout()
	cryo_lo[ArsenalCatalog.SLOT_WEAPON] = "weapon_cryo_cannon"
	arena.player_tank.apply_loadout(cryo_lo)
	enemies[0].health_component.current_hp = 500.0
	arena.player_tank.weapon_component.aim_turret_at(enemies[0].global_position, 0.1, true)
	arena.player_tank.weapon_component.fire()
	await _step_physics(20)
	_assert(enemies[0].progression_component.chill_speed_multiplier < 1.0, "Cryo Cannon chills target speed")

	root.remove_child(arena)
	arena.queue_free()
	await process_frame


func _test_abilities_and_passives() -> void:
	var path := _make_temp_profile_path("abilities")
	var pm := ProfileManager.new(path)
	pm.load_profile()
	pm.credits = 1000
	pm.purchase_item("ability_turbo_boost")
	pm.purchase_item("ability_field_repair")
	pm.purchase_item("passive_armor_plate")
	pm.equip_item(ArsenalCatalog.SLOT_ABILITY_Q, "ability_turbo_boost")
	pm.equip_item(ArsenalCatalog.SLOT_ABILITY_E, "ability_field_repair")
	pm.equip_item(ArsenalCatalog.SLOT_PASSIVE, "passive_armor_plate")

	var main := MAIN_SCENE.instantiate() as Main
	main.intro_enabled = false
	main.set_profile(pm)
	root.add_child(main)
	await process_frame
	main.begin_match()
	await _step_physics(2)

	var player := main.arena.player_tank
	_assert(is_equal_approx(player.health_component.max_hp, 150.0), "Armor Plate passive grants +30 Max HP")

	# Field Repair blocked at full HP without consuming cooldown
	var ctrl := player.get_node("PlayerController") as PlayerController
	var full_repair := ctrl.trigger_ability(1)
	_assert(not full_repair["ok"] and full_repair["reason"] == "full_hp"
		and is_equal_approx(float(player.ability_component.get_slot_state(1)["cooldown_remaining"]), 0.0),
		"Field Repair blocked at full HP without consuming cooldown")

	# Damage player then trigger Field Repair -> heals capped at max_hp
	player.take_damage(20.0, 1)
	var ok_repair := ctrl.trigger_ability(1)
	_assert(ok_repair["ok"] and is_equal_approx(player.health_component.current_hp, 150.0),
		"Field Repair heals capped at max_hp")

	# Trigger Turbo Boost -> increases speed; Pause freezes cooldown
	var base_spd := player.movement_component.move_speed
	var ok_turbo := ctrl.trigger_ability(0)
	_assert(ok_turbo["ok"] and player.movement_component.move_speed > base_spd * 1.4,
		"Turbo Boost increases movement speed")
	var cd_before_pause := float(player.ability_component.get_slot_state(0)["cooldown_remaining"])
	main.toggle_pause()
	await _step_physics(20)
	var cd_after_pause := float(player.ability_component.get_slot_state(0)["cooldown_remaining"])
	_assert(is_equal_approx(cd_before_pause, cd_after_pause), "Pause freezes ability cooldowns")
	main.toggle_pause()

	# Restart clears cooldowns and restores full HP
	main.restart_match()
	await _step_physics(2)
	var restarted := main.arena.player_tank
	_assert(is_equal_approx(float(restarted.ability_component.get_slot_state(0)["cooldown_remaining"]), 0.0)
		and is_equal_approx(float(restarted.ability_component.get_slot_state(1)["cooldown_remaining"]), 0.0),
		"Restart resets ability cooldowns cleanly")

	root.remove_child(main)
	main.queue_free()
	await process_frame
