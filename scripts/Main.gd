class_name Main
extends Node

## Top-level match controller managing Arena lifecycle, HUD progression updates, Victory/Defeat, Pause, and Restart.

enum MatchState { READY, PLAYING, PAUSED, VICTORY, DEFEAT }

const ARENA_SCENE := preload("res://scenes/Arena.tscn")

@export var intro_enabled := true

@onready var hud: HUD = $HUD

var map_index := 0
var arena: Arena
var state: MatchState = MatchState.READY
var profile: ProfileManager
var _closing := false
var _intro_completed := false
var _match_loadout: Dictionary = {}
var _match_token: String = ""
var _match_counter: int = 0
var _enemies_killed: int = 0
var _pickups_in_match: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	if profile == null:
		profile = ProfileManager.get_shared()
	profile.apply_language()
	hud.bind_profile(profile)
	hud.restart_requested.connect(restart_match)
	hud.resume_requested.connect(toggle_pause)
	hud.start_requested.connect(begin_match)
	hud.map_selected.connect(_select_map)
	hud.map_menu_requested.connect(_return_to_map_menu)
	hud.hub_requested.connect(_return_to_hub)
	_start_match()
	state = MatchState.READY
	get_tree().paused = true
	hud.set_ready(true)


func set_profile(custom_profile: ProfileManager) -> void:
	profile = custom_profile
	if hud != null:
		profile.apply_language()
		hud.bind_profile(profile)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		close_game()


func close_game(exit_code: int = 0) -> void:
	if _closing:
		return
	_closing = true
	var tree := get_tree()
	if is_instance_valid(arena):
		hud.set_arena(null)
		remove_child(arena)
		arena.queue_free()
		arena = null
	if DisplayServer.get_name() != "headless":
		# Let the mixer release live one-shots before the engine shuts down.
		var deadline := Time.get_ticks_msec() + 160
		while Time.get_ticks_msec() < deadline:
			await tree.process_frame
	tree.quit(exit_code)


func _select_map(index: int) -> void:
	if state != MatchState.READY:
		return
	map_index = index
	_start_match()
	state = MatchState.READY
	get_tree().paused = true
	hud.set_ready(true)


func _return_to_map_menu() -> void:
	state = MatchState.READY
	_select_map(map_index)


func _return_to_hub() -> void:
	state = MatchState.READY
	_start_match()
	state = MatchState.READY
	get_tree().paused = true
	hud.set_ready(true)


func begin_match() -> void:
	if state == MatchState.READY:
		if profile != null:
			_match_loadout = profile.get_loadout_snapshot()
			if arena != null and is_instance_valid(arena) and arena.player_tank != null:
				arena.player_loadout = _match_loadout
				arena.player_tank.apply_loadout(_match_loadout)
				hud.set_arena(arena)
				hud.update_hp(arena.player_tank.health_component.current_hp, arena.player_tank.health_component.max_hp)
				hud.update_progression(arena.player_tank.progression_component)
		state = MatchState.PLAYING
		get_tree().paused = false
		hud.set_ready(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if state == MatchState.PLAYING or state == MatchState.PAUSED:
			toggle_pause()


func _start_match(keep_loadout: bool = false) -> void:
	get_tree().paused = false
	state = MatchState.PLAYING
	hud.reset_overlays()

	if not keep_loadout or _match_loadout.is_empty():
		_match_loadout = profile.get_loadout_snapshot() if profile != null else ArsenalCatalog.get_default_loadout()
	_match_counter += 1
	_match_token = "match_%d_%d" % [Time.get_ticks_usec(), _match_counter]
	_enemies_killed = 0
	_pickups_in_match = 0

	if arena != null and is_instance_valid(arena):
		remove_child(arena)
		arena.queue_free()

	arena = ARENA_SCENE.instantiate() as Arena
	arena.layout_id = map_index
	arena.player_loadout = _match_loadout.duplicate(true)
	arena.intro_enabled = map_index == 0 and intro_enabled and not _intro_completed
	arena.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(arena)
	move_child(arena, 0)

	arena.player_health_changed.connect(hud.update_hp)
	arena.player_progression_changed.connect(
		func():
			if arena.player_tank != null:
				hud.update_progression(arena.player_tank.progression_component)
	)
	arena.player_energy_collected.connect(func(energy: EnergyType, summary: String):
		_pickups_in_match += 1
		hud.show_pickup_notification(energy, summary)
	)
	if arena.intro_enabled and arena.total_enemies > 0:
		hud.set_intro_hint("WASD to drive   •   Drive up to the Rapid Fire pickup")
		arena.player_energy_collected.connect(_on_intro_pickup)
		arena.intro_completed.connect(_on_intro_completed)
	arena.player_shield_changed.connect(hud.update_shield)
	arena.enemies_remaining_changed.connect(_on_enemies_remaining_changed)
	arena.player_died.connect(_on_player_died)
	arena.all_enemies_defeated.connect(_on_all_enemies_defeated)
	hud.set_arena(arena)

	if arena.player_tank != null:
		_apply_player_settings()
		hud.update_hp(arena.player_tank.health_component.current_hp, arena.player_tank.health_component.max_hp)
		hud.update_progression(arena.player_tank.progression_component)


func _apply_player_settings() -> void:
	if profile == null or arena == null or not is_instance_valid(arena.player_tank):
		return
	var ctrl := arena.player_tank.get_node_or_null("PlayerController") as PlayerController
	if ctrl != null:
		ctrl.auto_fire_enabled = bool(profile.settings.get("auto_fire", true))
		ctrl.auto_focus_enabled = bool(profile.settings.get("auto_focus", true))
	var master_idx := AudioServer.get_bus_index("Master")
	if master_idx >= 0:
		var muted := not bool(profile.settings.get("sfx_enabled", true))
		var vol := clampf(float(profile.settings.get("master_volume", 1.0)), 0.0, 1.0)
		AudioServer.set_bus_mute(master_idx, muted)
		AudioServer.set_bus_volume_db(master_idx, linear_to_db(maxf(0.001, vol)))
	hud.update_enemies(arena.get_alive_enemy_count(), arena.total_enemies)


func _on_intro_pickup(energy: EnergyType, _summary: String) -> void:
	if not _intro_completed and energy.kind == EnergyType.Kind.RAPID_FIRE:
		hud.set_intro_hint("Aim at the patrol   •   Dodge when ! appears")


func _on_intro_completed() -> void:
	_intro_completed = true
	hud.set_intro_hint("")
	if state == MatchState.PLAYING:
		hud.show_toast("Arena open   •   Explore and defeat the remaining tanks", Color.WHITE)


func toggle_pause() -> void:
	if state == MatchState.PLAYING:
		state = MatchState.PAUSED
		get_tree().paused = true
		hud.set_paused(true)
	elif state == MatchState.PAUSED:
		state = MatchState.PLAYING
		get_tree().paused = false
		hud.set_paused(false)


func _on_enemies_remaining_changed(remaining: int, total: int) -> void:
	_enemies_killed = maxi(0, total - remaining)
	hud.update_enemies(remaining, total)


func restart_match() -> void:
	if not _closing:
		_start_match(true)


func _on_player_died() -> void:
	if state != MatchState.PLAYING:
		return
	state = MatchState.DEFEAT
	get_tree().paused = true
	var reward := {}
	if profile != null:
		reward = profile.grant_match_reward(_match_token, false, _enemies_killed)
		profile.record_match_stats(false, _enemies_killed, _pickups_in_match)
	hud.show_defeat(reward)


func _on_all_enemies_defeated() -> void:
	if state != MatchState.PLAYING:
		return
	state = MatchState.VICTORY
	get_tree().paused = true
	var reward := {}
	if profile != null:
		reward = profile.grant_match_reward(_match_token, true, _enemies_killed)
		profile.record_match_stats(true, _enemies_killed, _pickups_in_match)
	hud.show_victory(reward)
