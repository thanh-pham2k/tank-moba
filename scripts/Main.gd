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
var _closing := false
var _intro_completed := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	hud.restart_requested.connect(restart_match)
	hud.resume_requested.connect(toggle_pause)
	hud.start_requested.connect(begin_match)
	hud.map_selected.connect(_select_map)
	hud.map_menu_requested.connect(_return_to_map_menu)
	_start_match()
	state = MatchState.READY
	get_tree().paused = true
	hud.set_ready(true)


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


func begin_match() -> void:
	if state == MatchState.READY:
		state = MatchState.PLAYING
		get_tree().paused = false
		hud.set_ready(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if state == MatchState.PLAYING or state == MatchState.PAUSED:
			toggle_pause()


func _start_match() -> void:
	get_tree().paused = false
	state = MatchState.PLAYING
	hud.reset_overlays()

	if arena != null and is_instance_valid(arena):
		remove_child(arena)
		arena.queue_free()

	arena = ARENA_SCENE.instantiate() as Arena
	arena.layout_id = map_index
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
	arena.player_energy_collected.connect(hud.show_pickup_notification)
	if arena.intro_enabled and arena.total_enemies > 0:
		hud.set_intro_hint("WASD to drive   •   Drive up to the Rapid Fire pickup")
		arena.player_energy_collected.connect(_on_intro_pickup)
		arena.intro_completed.connect(_on_intro_completed)
	arena.player_shield_changed.connect(hud.update_shield)
	arena.enemies_remaining_changed.connect(hud.update_enemies)
	arena.player_died.connect(_on_player_died)
	arena.all_enemies_defeated.connect(_on_all_enemies_defeated)
	hud.set_arena(arena)

	if arena.player_tank != null:
		hud.update_hp(arena.player_tank.health_component.current_hp, arena.player_tank.health_component.max_hp)
		hud.update_progression(arena.player_tank.progression_component)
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


func restart_match() -> void:
	if not _closing:
		_start_match()


func _on_player_died() -> void:
	if state != MatchState.PLAYING:
		return
	state = MatchState.DEFEAT
	get_tree().paused = true
	hud.show_defeat()


func _on_all_enemies_defeated() -> void:
	if state != MatchState.PLAYING:
		return
	state = MatchState.VICTORY
	get_tree().paused = true
	hud.show_victory()
