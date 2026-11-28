class_name HUD
extends CanvasLayer

## Displays Player HP, progression stats, active Shield timer, pickup notifications, and match overlays.

signal restart_requested
signal resume_requested
signal start_requested
signal map_selected(index: int)
signal map_menu_requested

@onready var minimap: Minimap = $Minimap
@onready var hp_bar: ProgressBar = $StatusPanel/Stats/HPBox/HPBar
@onready var hp_label: Label = $StatusPanel/Stats/HPBox/HPLabel
@onready var stats_label: RichTextLabel = $StatusPanel/Stats/StatsLabel
@onready var shield_row: HBoxContainer = $StatusPanel/Stats/ShieldRow
@onready var shield_label: Label = $StatusPanel/Stats/ShieldRow/ShieldLabel
@onready var shield_bar: ProgressBar = $StatusPanel/Stats/ShieldRow/ShieldBar
@onready var enemy_label: Label = $StatusPanel/Stats/HPBox/EnemyLabel
@onready var toast_label: Label = $ToastPanel/Content/ToastLabel
@onready var toast_icon: TextureRect = $ToastPanel/Content/Icon
@onready var result_panel: PanelContainer = $ResultPanel
@onready var result_title: Label = $ResultPanel/VBox/ResultTitle
@onready var result_subtitle: Label = $ResultPanel/VBox/ResultSubtitle
@onready var restart_button: Button = $ResultPanel/VBox/RestartButton
@onready var pause_panel: PanelContainer = $PausePanel
@onready var resume_button: Button = $PausePanel/VBox/ResumeButton
@onready var pause_restart_button: Button = $PausePanel/VBox/PauseRestartButton

@onready var ready_panel: PanelContainer = $ReadyPanel
@onready var concept_gallery = $MapConceptGallery
@onready var intro_panel: PanelContainer = $IntroPanel
@onready var intro_label: Label = $IntroPanel/Hint
@onready var toast_panel: PanelContainer = $ToastPanel
@onready var start_button: Button = $ReadyPanel/VBox/Start

var _toast_timer: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	result_panel.visible = false
	pause_panel.visible = false
	update_shield(false, 0.0)
	toast_panel.visible = false
	restart_button.pressed.connect(func(): restart_requested.emit())
	pause_restart_button.pressed.connect(func(): restart_requested.emit())
	resume_button.pressed.connect(func(): resume_requested.emit())
	start_button.pressed.connect(func(): start_requested.emit())
	$ReadyPanel/VBox/MapConcepts.pressed.connect(func():
		ready_panel.hide()
		concept_gallery.open_gallery()
	)
	concept_gallery.closed.connect(func(): set_ready(true))
	$PausePanel/VBox/ChooseArena.pressed.connect(func(): map_menu_requested.emit())
	$ResultPanel/VBox/ChooseArena.pressed.connect(func(): map_menu_requested.emit())
	concept_gallery.selected.connect(func(index: int): map_selected.emit(index))


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_panel.visible = false


func set_arena(arena_ref: Arena) -> void:
	if minimap != null:
		minimap.set_arena(arena_ref)


func update_hp(current_hp: float, max_hp: float) -> void:
	hp_bar.max_value = maxf(1.0, max_hp)
	hp_bar.value = clampf(current_hp, 0.0, max_hp)
	hp_label.text = "HP %d / %d" % [int(ceilf(current_hp)), int(roundf(max_hp))]


func update_progression(prog: TankProgressionComponent) -> void:
	if prog == null:
		return
	var rate_pct := int(roundf(prog.get_fire_rate_multiplier() * 100.0))
	var spd_pct := int(roundf(prog.get_move_speed_multiplier() * 100.0))
	var dmg_pct := int(roundf(prog.get_damage_multiplier() * 100.0))
	var shots := prog.get_projectile_count()
	var pierce := prog.get_pierce_count()
	stats_label.text = (
		"[color=#ffc183]Fire %d%%[/color]    [color=#9bea9c]Speed %d%%[/color]    [color=#ffabab]Damage %d%%[/color]\n"
		+ "[color=#dfb6ff]Volley ×%d[/color]    [color=#a0f2fa]Pierce %d[/color]    [color=#ffe996]Shell %d%%[/color]"
	) % [rate_pct, spd_pct, dmg_pct, shots, pierce, roundi(prog.get_bullet_speed_multiplier() * 100.0)]



func update_shield(active: bool, remaining: float) -> void:
	shield_row.visible = active
	if active:
		shield_bar.max_value = maxf(shield_bar.max_value, remaining)
		shield_bar.value = remaining
		shield_label.text = "Shield %.1fs" % remaining
	else:
		shield_bar.max_value = 0.01
		shield_bar.value = 0.0


func show_pickup_notification(energy: EnergyType, summary: String) -> void:
	var text := "+ %s" % summary
	if energy != null and energy.kind == EnergyType.Kind.RAPID_FIRE and not intro_label.text.is_empty():
		text = "Rapid Fire   •   Your tank shoots faster"
	show_toast(text, energy.color.lightened(0.35) if energy != null else Color.WHITE, EnergyCatalog.icon_for(energy))


func show_toast(text: String, color: Color, icon: Texture2D = null) -> void:
	toast_icon.texture = icon
	toast_icon.visible = icon != null
	toast_label.text = text
	toast_label.modulate = color
	toast_panel.visible = true
	_toast_timer = 2.2


func set_intro_hint(text: String) -> void:
	intro_label.text = text
	_refresh_intro_hint()


func _refresh_intro_hint() -> void:
	intro_panel.visible = not intro_label.text.is_empty() and not (
		ready_panel.visible or pause_panel.visible or result_panel.visible)


func update_enemies(remaining: int, total: int) -> void:
	enemy_label.text = "Enemies %d / %d" % [remaining, total]


func show_victory() -> void:
	pause_panel.visible = false
	result_title.text = "VICTORY!"
	result_title.modulate = Color(0.3, 0.95, 0.45, 1.0)
	result_subtitle.text = "All enemy tanks destroyed."
	result_panel.visible = true
	_refresh_intro_hint()


func show_defeat() -> void:
	pause_panel.visible = false
	result_title.text = "DEFEAT"
	result_title.modulate = Color(0.95, 0.3, 0.3, 1.0)
	result_subtitle.text = "Your tank was destroyed."
	result_panel.visible = true
	_refresh_intro_hint()


func set_paused(paused: bool) -> void:
	if result_panel.visible:
		pause_panel.visible = false
		return
	pause_panel.visible = paused
	_refresh_intro_hint()


func set_ready(waiting: bool) -> void:
	concept_gallery.hide()
	$ReadyPanel/VBox/MapConcepts.text = "Map: %s" % concept_gallery.get_selected_name()
	ready_panel.visible = waiting
	_refresh_intro_hint()
	if waiting:
		start_button.grab_focus()


func reset_overlays() -> void:
	set_intro_hint("")
	set_ready(false)
	result_panel.visible = false
	pause_panel.visible = false
	update_shield(false, 0.0)
	toast_panel.visible = false
	_toast_timer = 0.0
