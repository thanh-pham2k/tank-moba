class_name HUD
extends CanvasLayer

## Displays Player HP, progression stats, active Shield timer, pickup notifications, and match overlays.

signal restart_requested
signal resume_requested
signal start_requested

@onready var minimap: Minimap = $Minimap
@onready var crosshair: Control = $Crosshair
@onready var hp_bar: ProgressBar = $StatusPanel/Stats/HPBox/HPBar
@onready var hp_label: Label = $StatusPanel/Stats/HPBox/HPLabel
@onready var stats_label: RichTextLabel = $StatusPanel/Stats/StatsLabel
@onready var shield_label: Label = $StatusPanel/Stats/ShieldLabel
@onready var enemy_label: Label = $StatusPanel/Stats/HPBox/EnemyLabel
@onready var toast_label: Label = $ToastPanel/ToastLabel
@onready var result_panel: PanelContainer = $ResultPanel
@onready var result_title: Label = $ResultPanel/VBox/ResultTitle
@onready var result_subtitle: Label = $ResultPanel/VBox/ResultSubtitle
@onready var restart_button: Button = $ResultPanel/VBox/RestartButton
@onready var pause_panel: PanelContainer = $PausePanel
@onready var resume_button: Button = $PausePanel/VBox/ResumeButton
@onready var pause_restart_button: Button = $PausePanel/VBox/PauseRestartButton

@onready var ready_panel: PanelContainer = $ReadyPanel
@onready var toast_panel: PanelContainer = $ToastPanel
@onready var start_button: Button = $ReadyPanel/VBox/Start

var _toast_timer: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	result_panel.visible = false
	pause_panel.visible = false
	shield_label.visible = false
	toast_panel.visible = false
	restart_button.pressed.connect(func(): restart_requested.emit())
	pause_restart_button.pressed.connect(func(): restart_requested.emit())
	resume_button.pressed.connect(func(): resume_requested.emit())
	start_button.pressed.connect(func(): start_requested.emit())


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
	shield_label.visible = active
	if active:
		shield_label.text = "Shield %.1fs" % remaining


func show_pickup_notification(energy: EnergyType, summary: String) -> void:
	toast_label.text = "+ %s" % summary
	if energy != null:
		toast_label.modulate = energy.color.lightened(0.35)
	toast_panel.visible = true
	_toast_timer = 2.2


func update_enemies(remaining: int, total: int) -> void:
	enemy_label.text = "Enemies %d / %d" % [remaining, total]


func show_victory() -> void:
	pause_panel.visible = false
	result_title.text = "VICTORY!"
	result_title.modulate = Color(0.3, 0.95, 0.45, 1.0)
	result_subtitle.text = "All enemy tanks destroyed."
	result_panel.visible = true
	crosshair.hide()


func show_defeat() -> void:
	pause_panel.visible = false
	result_title.text = "DEFEAT"
	result_title.modulate = Color(0.95, 0.3, 0.3, 1.0)
	result_subtitle.text = "Your tank was destroyed."
	result_panel.visible = true
	crosshair.hide()


func set_paused(paused: bool) -> void:
	if result_panel.visible:
		pause_panel.visible = false
		return
	pause_panel.visible = paused
	crosshair.visible = not paused


func set_ready(waiting: bool) -> void:
	ready_panel.visible = waiting
	crosshair.visible = not waiting
	if waiting:
		start_button.grab_focus()


func reset_overlays() -> void:
	set_ready(false)
	result_panel.visible = false
	pause_panel.visible = false
	shield_label.visible = false
	toast_panel.visible = false
	_toast_timer = 0.0
