class_name HUD
extends CanvasLayer

## Displays Player HP, progression stats, active Shield/Abilities, HUB, Garage, Shop, Missions, Settings, and match overlays.

signal restart_requested
signal resume_requested
signal start_requested
signal map_selected(index: int)
signal map_menu_requested
signal hub_requested

const HANGAR_BG := preload("res://assets/ui/ui_p10_hub_hangar_background.png")
const ICON_PLAY := preload("res://assets/ui/ui_p10_hub_navigation_play.png")
const ICON_GARAGE := preload("res://assets/ui/ui_p10_hub_navigation_garage.png")
const ICON_SHOP := preload("res://assets/ui/ui_p10_hub_navigation_shop.png")
const ICON_MISSIONS := preload("res://assets/ui/ui_p10_hub_navigation_abilities.png")
const ICON_SETTINGS := preload("res://assets/ui/ui_p10_hub_navigation_settings.png")
const ICON_CREDIT := preload("res://assets/ui/ui_p10_shop_equipment_icons_credit.png")
const ICON_SLOT_EMPTY := preload("res://assets/ui/ui_p10_ability_hud_icons_slot_empty.png")
const ICON_KEYCAP := preload("res://assets/ui/ui_p10_ability_hud_icons_keycap_blank.png")
const ICON_COOLDOWN_RING := preload("res://assets/ui/ui_p10_ability_hud_icons_cooldown_ring.png")
const ICON_READY_RIM := preload("res://assets/ui/ui_p10_ability_hud_icons_ready_rim.png")
const ICON_ACTIVE_RIM := preload("res://assets/ui/ui_p10_ability_hud_icons_active_rim.png")
const ICON_BLOCKED := preload("res://assets/ui/ui_p10_ability_hud_icons_blocked_badge.png")

@onready var minimap: Minimap = $Minimap
@onready var status_panel: PanelContainer = $StatusPanel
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

var garage_overlay: GarageOverlay
var shop_overlay: ShopOverlay
var missions_overlay: MissionsOverlay
var settings_overlay: SettingsOverlay
var hub_backdrop: Control
var hub_preview: TankPreviewRig
var garage_button: Button
var shop_button: Button
var missions_button: Button
var settings_button: Button

var _profile: ProfileManager
var _ability_comp: AbilityComponent
var _toast_timer: float = 0.0
var _hub_credits_badge: PanelContainer
var _hub_credits_label: Label
var _hub_loadout_label: Label
var _mission_dot: Panel
var _language_option: OptionButton
var _result_reward_label: Label
var _ability_bar: PanelContainer
var _ability_slots: Array[Dictionary] = []
var _loadout_chip_label: Label
var _pause_hud_btn: Button
var _modal_dimmer: ColorRect
var _result_banner_panel: PanelContainer
var _result_reward_pill: PanelContainer
var _shop_return_target: String = "hub"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	result_panel.visible = false
	pause_panel.visible = false
	update_shield(false, 0.0)
	toast_panel.visible = false

	_build_hub_chrome()
	_build_ability_hud()
	_style_combat_hud()
	_build_overlays()

	restart_button.pressed.connect(func(): restart_requested.emit())
	pause_restart_button.pressed.connect(func(): restart_requested.emit())
	resume_button.pressed.connect(func(): resume_requested.emit())
	start_button.pressed.connect(func(): start_requested.emit())
	$ReadyPanel/VBox/MapConcepts.pressed.connect(func():
		ready_panel.hide()
		if _hub_credits_badge != null:
			_hub_credits_badge.visible = false
		concept_gallery.open_gallery()
	)
	concept_gallery.closed.connect(func(): set_ready(true))
	$PausePanel/VBox/ChooseArena.pressed.connect(func(): map_menu_requested.emit())
	$ResultPanel/VBox/ChooseArena.pressed.connect(func(): map_menu_requested.emit())
	concept_gallery.selected.connect(func(index: int): map_selected.emit(index))
	_enhance_pause_and_result()


func bind_profile(profile: ProfileManager) -> void:
	_profile = profile
	if garage_overlay != null:
		garage_overlay.bind_profile(profile)
	if shop_overlay != null:
		shop_overlay.bind_profile(profile)
	if missions_overlay != null:
		missions_overlay.bind_profile(profile)
	if settings_overlay != null:
		settings_overlay.bind_profile(profile)
	if not _profile.profile_changed.is_connected(_refresh_hub_profile):
		_profile.profile_changed.connect(_refresh_hub_profile)
	_refresh_hub_profile()


func bind_ability_component(comp: AbilityComponent) -> void:
	if _ability_comp != null and is_instance_valid(_ability_comp):
		if _ability_comp.abilities_changed.is_connected(_refresh_ability_hud):
			_ability_comp.abilities_changed.disconnect(_refresh_ability_hud)
		if _ability_comp.ability_feedback.is_connected(_on_ability_feedback):
			_ability_comp.ability_feedback.disconnect(_on_ability_feedback)
	_ability_comp = comp
	if _ability_comp != null:
		_ability_comp.abilities_changed.connect(_refresh_ability_hud)
		_ability_comp.ability_feedback.connect(_on_ability_feedback)
	_refresh_ability_hud()


func set_active_loadout_summary(loadout: Dictionary) -> void:
	if _loadout_chip_label == null:
		return
	var weapon := ArsenalCatalog.get_weapon(String(loadout.get(ArsenalCatalog.SLOT_WEAPON, ArsenalCatalog.DEFAULT_WEAPON_ID)))
	var passive := ArsenalCatalog.get_passive(String(loadout.get(ArsenalCatalog.SLOT_PASSIVE, "")))
	var w_name := weapon.display_name if weapon != null else "Standard Cannon"
	var p_name := passive.display_name if passive != null else "No Passive"
	_loadout_chip_label.text = "%s  •  %s" % [w_name, p_name]


func _build_hub_chrome() -> void:
	hub_backdrop = Control.new()
	hub_backdrop.name = "HubBackdrop"
	hub_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hub_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(hub_backdrop)
	move_child(hub_backdrop, 0)

	var bg_tex := TextureRect.new()
	bg_tex.texture = HANGAR_BG
	bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hub_backdrop.add_child(bg_tex)

	hub_preview = TankPreviewRig.new()
	hub_preview.name = "HubPreview"
	hub_preview.anchor_left = 0.34
	hub_preview.anchor_top = 0.12
	hub_preview.anchor_right = 0.98
	hub_preview.anchor_bottom = 0.92
	hub_backdrop.add_child(hub_preview)

	# Top-right Credits Pill (Panel 1 style)
	_hub_credits_badge = PanelContainer.new()
	_hub_credits_badge.name = "HubCreditsBadge"
	var credits_pill := _hub_credits_badge
	credits_pill.anchor_left = 1.0
	credits_pill.anchor_top = 0.0
	credits_pill.anchor_right = 1.0
	credits_pill.anchor_bottom = 0.0
	credits_pill.offset_left = -168.0
	credits_pill.offset_top = 18.0
	credits_pill.offset_right = -20.0
	credits_pill.offset_bottom = 54.0
	var cp_style := StyleBoxFlat.new()
	cp_style.bg_color = Color(0.06, 0.09, 0.15, 0.88)
	cp_style.border_color = UIThemeHelper.COL_AMBER
	cp_style.set_border_width_all(1)
	cp_style.set_corner_radius_all(99)
	cp_style.content_margin_left = 12.0
	cp_style.content_margin_right = 14.0
	cp_style.content_margin_top = 4.0
	cp_style.content_margin_bottom = 4.0
	credits_pill.add_theme_stylebox_override("panel", cp_style)
	hub_backdrop.add_child(credits_pill)

	var credits_row := HBoxContainer.new()
	credits_row.alignment = BoxContainer.ALIGNMENT_CENTER
	credits_row.add_theme_constant_override("separation", 6)
	credits_pill.add_child(credits_row)

	var c_icon := TextureRect.new()
	c_icon.texture = ICON_CREDIT
	c_icon.custom_minimum_size = Vector2(20, 20)
	c_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	credits_row.add_child(c_icon)

	_hub_credits_label = Label.new()
	_hub_credits_label.text = "0 xu"
	_hub_credits_label.add_theme_font_size_override("font_size", 16)
	_hub_credits_label.modulate = UIThemeHelper.COL_AMBER_BRIGHT
	credits_row.add_child(_hub_credits_label)

	# Left floating HUB navigation (Panel 1 style)
	ready_panel.anchor_left = 0.03
	ready_panel.anchor_top = 0.5
	ready_panel.anchor_right = 0.03
	ready_panel.anchor_bottom = 0.5
	ready_panel.offset_left = 0.0
	ready_panel.offset_top = -235.0
	ready_panel.offset_right = 310.0
	ready_panel.offset_bottom = 235.0
	var hub_card := StyleBoxFlat.new()
	hub_card.bg_color = Color(0.055, 0.09, 0.145, 0.72)
	hub_card.border_color = Color(0.24, 0.33, 0.47, 0.75)
	hub_card.set_border_width_all(1)
	hub_card.set_corner_radius_all(14)
	hub_card.set_content_margin_all(14)
	ready_panel.add_theme_stylebox_override("panel", hub_card)
	move_child(ready_panel, get_child_count() - 1)

	var vbox := ready_panel.get_node("VBox") as VBoxContainer
	vbox.add_theme_constant_override("separation", 8)

	var controls_lbl := vbox.get_node_or_null("Controls") as Label
	if controls_lbl != null:
		controls_lbl.visible = false

	_hub_loadout_label = Label.new()
	_hub_loadout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hub_loadout_label.add_theme_font_size_override("font_size", 13)
	_hub_loadout_label.modulate = Color(0.76, 0.88, 1.0)
	vbox.add_child(_hub_loadout_label)
	vbox.move_child(_hub_loadout_label, 1)

	# Primary Amber-Gold Pill: Vào trận
	start_button.text = "Vào trận"
	start_button.icon = ICON_PLAY
	start_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	start_button.size_flags_horizontal = Control.SIZE_FILL
	start_button.custom_minimum_size = Vector2(0, 44)
	UIThemeHelper.style_pill_button(start_button, true, 22)

	# Secondary Navy-Slate Pills: Nhà xe, Cửa hàng, Nhiệm vụ, Cài đặt, Bản đồ
	var map_btn := $ReadyPanel/VBox/MapConcepts as Button
	map_btn.size_flags_horizontal = Control.SIZE_FILL
	map_btn.custom_minimum_size = Vector2(0, 34)
	UIThemeHelper.style_pill_button(map_btn, false, 18)

	garage_button = Button.new()
	garage_button.name = "Garage"
	garage_button.text = "Nhà xe"
	garage_button.icon = ICON_GARAGE
	garage_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	garage_button.custom_minimum_size = Vector2(0, 40)
	UIThemeHelper.style_pill_button(garage_button, false, 20)
	garage_button.pressed.connect(open_garage)
	vbox.add_child(garage_button)
	vbox.move_child(garage_button, start_button.get_index() + 1)

	shop_button = Button.new()
	shop_button.name = "Shop"
	shop_button.text = "Cửa hàng"
	shop_button.icon = ICON_SHOP
	shop_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	shop_button.custom_minimum_size = Vector2(0, 40)
	UIThemeHelper.style_pill_button(shop_button, false, 20)
	shop_button.pressed.connect(func(): open_shop("", "hub"))
	vbox.add_child(shop_button)
	vbox.move_child(shop_button, garage_button.get_index() + 1)

	missions_button = Button.new()
	missions_button.name = "Missions"
	missions_button.text = "Nhiệm vụ"
	missions_button.icon = ICON_MISSIONS
	missions_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	missions_button.custom_minimum_size = Vector2(0, 40)
	UIThemeHelper.style_pill_button(missions_button, false, 20)
	missions_button.pressed.connect(open_missions)
	vbox.add_child(missions_button)
	vbox.move_child(missions_button, shop_button.get_index() + 1)

	_mission_dot = Panel.new()
	_mission_dot.anchor_left = 1.0
	_mission_dot.anchor_top = 0.5
	_mission_dot.anchor_right = 1.0
	_mission_dot.anchor_bottom = 0.5
	_mission_dot.offset_left = -18.0
	_mission_dot.offset_top = -5.0
	_mission_dot.offset_right = -8.0
	_mission_dot.offset_bottom = 5.0
	_mission_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dot_sb := StyleBoxFlat.new()
	dot_sb.bg_color = Color("#ff4242")
	dot_sb.set_corner_radius_all(99)
	_mission_dot.add_theme_stylebox_override("panel", dot_sb)
	_mission_dot.visible = false
	missions_button.add_child(_mission_dot)

	settings_button = Button.new()
	settings_button.name = "Settings"
	settings_button.text = "Cài đặt"
	settings_button.icon = ICON_SETTINGS
	settings_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	settings_button.custom_minimum_size = Vector2(0, 40)
	UIThemeHelper.style_pill_button(settings_button, false, 20)
	settings_button.pressed.connect(open_settings)
	vbox.add_child(settings_button)
	vbox.move_child(settings_button, missions_button.get_index() + 1)

	_language_option = OptionButton.new()
	_language_option.visible = false
	_language_option.add_item("System", 0)
	_language_option.add_item("English", 1)
	_language_option.add_item("Tiếng Việt", 2)
	_language_option.item_selected.connect(func(idx: int):
		if _profile == null:
			return
		var code := "" if idx == 0 else ("en" if idx == 1 else "vi")
		if _profile.set_language(code):
			_refresh_hub_profile()
	)
	add_child(_language_option)


func _build_ability_hud() -> void:
	_ability_bar = PanelContainer.new()
	_ability_bar.name = "AbilityBar"
	_ability_bar.anchor_left = 0.0
	_ability_bar.anchor_top = 1.0
	_ability_bar.anchor_right = 0.0
	_ability_bar.anchor_bottom = 1.0
	_ability_bar.offset_left = 16.0
	_ability_bar.offset_top = -108.0
	_ability_bar.offset_right = 330.0
	_ability_bar.offset_bottom = -16.0
	_ability_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.06, 0.09, 0.14, 0.88)
	bg_style.border_color = Color(0.28, 0.38, 0.52, 0.95)
	bg_style.set_border_width_all(2)
	bg_style.set_corner_radius_all(8)
	bg_style.set_content_margin_all(8)
	_ability_bar.add_theme_stylebox_override("panel", bg_style)
	add_child(_ability_bar)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ability_bar.add_child(vbox)

	var slots_row := HBoxContainer.new()
	slots_row.add_theme_constant_override("separation", 10)
	slots_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(slots_row)

	for i in range(2):
		var slot_box := Control.new()
		slot_box.custom_minimum_size = Vector2(54, 54)
		slot_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slots_row.add_child(slot_box)

		var icon_tex := TextureRect.new()
		icon_tex.texture = ICON_SLOT_EMPTY
		icon_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icon_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_box.add_child(icon_tex)

		var rim_tex := TextureRect.new()
		rim_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rim_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rim_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rim_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rim_tex.visible = false
		slot_box.add_child(rim_tex)

		var cd_label := Label.new()
		cd_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cd_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cd_label.add_theme_font_size_override("font_size", 15)
		cd_label.add_theme_color_override("font_outline_color", Color.BLACK)
		cd_label.add_theme_constant_override("outline_size", 4)
		cd_label.visible = false
		slot_box.add_child(cd_label)

		var key_badge := TextureRect.new()
		key_badge.texture = ICON_KEYCAP
		key_badge.anchor_left = 0.0
		key_badge.anchor_top = 0.0
		key_badge.offset_left = -3.0
		key_badge.offset_top = -3.0
		key_badge.offset_right = 19.0
		key_badge.offset_bottom = 19.0
		key_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		key_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		key_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_box.add_child(key_badge)

		var key_lbl := Label.new()
		key_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		key_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		key_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		key_lbl.add_theme_font_size_override("font_size", 11)
		key_lbl.add_theme_color_override("font_color", Color(0.08, 0.12, 0.18))
		key_badge.add_child(key_lbl)

		var name_col := VBoxContainer.new()
		name_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_col.alignment = BoxContainer.ALIGNMENT_CENTER
		slots_row.add_child(name_col)

		var ab_name := Label.new()
		ab_name.add_theme_font_size_override("font_size", 12)
		ab_name.text = "Empty"
		name_col.add_child(ab_name)

		var ab_state := Label.new()
		ab_state.add_theme_font_size_override("font_size", 11)
		ab_state.modulate = Color(0.72, 0.85, 0.98)
		name_col.add_child(ab_state)

		_ability_slots.append({
			"icon": icon_tex,
			"rim": rim_tex,
			"cd_label": cd_label,
			"key_label": key_lbl,
			"name_label": ab_name,
			"state_label": ab_state,
		})

	_loadout_chip_label = Label.new()
	_loadout_chip_label.add_theme_font_size_override("font_size", 12)
	_loadout_chip_label.modulate = Color(0.84, 0.90, 0.98)
	vbox.add_child(_loadout_chip_label)


func _style_combat_hud() -> void:
	var hud_panel_sb := StyleBoxFlat.new()
	hud_panel_sb.bg_color = Color(0.045, 0.082, 0.145, 0.88)
	hud_panel_sb.border_color = Color("#395073")
	hud_panel_sb.set_border_width_all(1)
	hud_panel_sb.set_corner_radius_all(10)
	hud_panel_sb.content_margin_left = 12.0
	hud_panel_sb.content_margin_right = 12.0
	hud_panel_sb.content_margin_top = 8.0
	hud_panel_sb.content_margin_bottom = 8.0
	status_panel.add_theme_stylebox_override("panel", hud_panel_sb)
	_ability_bar.add_theme_stylebox_override("panel", hud_panel_sb)

	var toast_sb := hud_panel_sb.duplicate() as StyleBoxFlat
	toast_sb.border_color = Color("#38a8e8")
	toast_panel.add_theme_stylebox_override("panel", toast_sb)
	intro_panel.add_theme_stylebox_override("panel", hud_panel_sb)

	var bar_track := StyleBoxFlat.new()
	bar_track.bg_color = UIThemeHelper.COL_TRACK
	bar_track.border_color = Color("#28374f")
	bar_track.set_border_width_all(1)
	bar_track.set_corner_radius_all(5)

	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = Color("#45d952")
	hp_fill.set_corner_radius_all(5)
	hp_bar.add_theme_stylebox_override("background", bar_track)
	hp_bar.add_theme_stylebox_override("fill", hp_fill)

	var shield_fill := StyleBoxFlat.new()
	shield_fill.bg_color = Color("#38c8ff")
	shield_fill.set_corner_radius_all(5)
	shield_bar.add_theme_stylebox_override("background", bar_track)
	shield_bar.add_theme_stylebox_override("fill", shield_fill)

	# Top-right Pause/Settings icon button during combat
	_pause_hud_btn = UIThemeHelper.make_icon_back_button(ICON_SETTINGS)
	_pause_hud_btn.name = "PauseHudButton"
	_pause_hud_btn.anchor_left = 1.0
	_pause_hud_btn.anchor_top = 0.0
	_pause_hud_btn.anchor_right = 1.0
	_pause_hud_btn.anchor_bottom = 0.0
	_pause_hud_btn.offset_left = -58.0
	_pause_hud_btn.offset_top = 14.0
	_pause_hud_btn.offset_right = -16.0
	_pause_hud_btn.offset_bottom = 56.0
	_pause_hud_btn.visible = false
	_pause_hud_btn.pressed.connect(func(): resume_requested.emit())
	add_child(_pause_hud_btn)


func _build_overlays() -> void:
	concept_gallery.anchor_left = 0.0
	concept_gallery.anchor_top = 0.0
	concept_gallery.anchor_right = 1.0
	concept_gallery.anchor_bottom = 1.0
	concept_gallery.offset_left = 0.0
	concept_gallery.offset_top = 0.0
	concept_gallery.offset_right = 0.0
	concept_gallery.offset_bottom = 0.0

	garage_overlay = GarageOverlay.new()
	garage_overlay.name = "GarageOverlay"
	garage_overlay.anchor_left = 0.0
	garage_overlay.anchor_top = 0.0
	garage_overlay.anchor_right = 1.0
	garage_overlay.anchor_bottom = 1.0
	garage_overlay.visible = false
	add_child(garage_overlay)
	garage_overlay.closed.connect(func():
		garage_overlay.hide()
		set_ready(true)
	)
	garage_overlay.open_shop_requested.connect(func(item_id: String):
		garage_overlay.hide()
		open_shop(item_id, "garage")
	)

	shop_overlay = ShopOverlay.new()
	shop_overlay.name = "ShopOverlay"
	shop_overlay.anchor_left = 0.0
	shop_overlay.anchor_top = 0.0
	shop_overlay.anchor_right = 1.0
	shop_overlay.anchor_bottom = 1.0
	shop_overlay.visible = false
	add_child(shop_overlay)
	shop_overlay.closed.connect(func():
		shop_overlay.hide()
		if _shop_return_target == "garage":
			open_garage()
		else:
			set_ready(true)
	)
	shop_overlay.open_garage_requested.connect(func(item_id: String):
		shop_overlay.hide()
		open_garage(item_id)
	)

	missions_overlay = MissionsOverlay.new()
	missions_overlay.name = "MissionsOverlay"
	missions_overlay.anchor_left = 0.0
	missions_overlay.anchor_top = 0.0
	missions_overlay.anchor_right = 1.0
	missions_overlay.anchor_bottom = 1.0
	missions_overlay.visible = false
	add_child(missions_overlay)
	missions_overlay.closed.connect(func():
		missions_overlay.hide()
		set_ready(true)
	)

	settings_overlay = SettingsOverlay.new()
	settings_overlay.name = "SettingsOverlay"
	settings_overlay.anchor_left = 0.0
	settings_overlay.anchor_top = 0.0
	settings_overlay.anchor_right = 1.0
	settings_overlay.anchor_bottom = 1.0
	settings_overlay.visible = false
	add_child(settings_overlay)
	settings_overlay.closed.connect(func():
		settings_overlay.hide()
		set_ready(true)
	)


func _enhance_pause_and_result() -> void:
	_modal_dimmer = ColorRect.new()
	_modal_dimmer.name = "ModalDimmer"
	_modal_dimmer.color = Color(0.02, 0.04, 0.08, 0.65)
	_modal_dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_dimmer.visible = false
	add_child(_modal_dimmer)
	move_child(_modal_dimmer, mini(pause_panel.get_index(), result_panel.get_index()))

	# Pause Modal (Panel 2 style: crisp navy + golden border & pause emblem)
	var modal_sb := StyleBoxFlat.new()
	modal_sb.bg_color = Color(0.055, 0.092, 0.155, 0.96)
	modal_sb.border_color = UIThemeHelper.COL_AMBER
	modal_sb.set_border_width_all(2)
	modal_sb.set_corner_radius_all(14)
	modal_sb.set_content_margin_all(22)
	modal_sb.shadow_color = Color(1.0, 0.72, 0.15, 0.25)
	modal_sb.shadow_size = 14
	pause_panel.add_theme_stylebox_override("panel", modal_sb)
	pause_panel.offset_left = -165.0
	pause_panel.offset_top = -155.0
	pause_panel.offset_right = 165.0
	pause_panel.offset_bottom = 155.0

	var pause_vbox := pause_panel.get_node("VBox") as VBoxContainer
	pause_vbox.add_theme_constant_override("separation", 10)
	var pause_title := pause_vbox.get_node("PauseTitle") as Label
	pause_title.text = "TẠM DỪNG"
	pause_title.add_theme_font_size_override("font_size", 24)

	var pause_badge := PanelContainer.new()
	pause_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var pb_sb := StyleBoxFlat.new()
	pb_sb.bg_color = UIThemeHelper.COL_AMBER
	pb_sb.set_corner_radius_all(99)
	pb_sb.content_margin_left = 12.0
	pb_sb.content_margin_right = 12.0
	pb_sb.content_margin_top = 4.0
	pb_sb.content_margin_bottom = 4.0
	pause_badge.add_theme_stylebox_override("panel", pb_sb)
	var pb_lbl := Label.new()
	pb_lbl.text = "II"
	pb_lbl.add_theme_font_size_override("font_size", 16)
	pb_lbl.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_DARK)
	pause_badge.add_child(pb_lbl)
	pause_vbox.add_child(pause_badge)
	pause_vbox.move_child(pause_badge, 0)

	resume_button.text = "Tiếp tục"
	resume_button.custom_minimum_size = Vector2(220, 40)
	pause_restart_button.text = "Chơi lại"
	pause_restart_button.custom_minimum_size = Vector2(220, 38)
	var pause_map := $PausePanel/VBox/ChooseArena as Button
	pause_map.text = "Bản đồ"
	pause_map.custom_minimum_size = Vector2(220, 38)

	UIThemeHelper.style_pill_button(resume_button, true, 18)
	UIThemeHelper.style_pill_button(pause_restart_button, false, 18)
	UIThemeHelper.style_pill_button(pause_map, false, 18)

	var pause_hub := Button.new()
	pause_hub.name = "ReturnToHub"
	pause_hub.text = "Về HUB"
	pause_hub.custom_minimum_size = Vector2(220, 38)
	pause_hub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UIThemeHelper.style_pill_button(pause_hub, false, 18)
	pause_hub.pressed.connect(func(): hub_requested.emit())
	pause_vbox.add_child(pause_hub)

	# Result Modal (Panel 3 style: golden banner + reward pill + horizontal action row)
	result_panel.add_theme_stylebox_override("panel", modal_sb.duplicate())
	result_panel.offset_left = -240.0
	result_panel.offset_top = -145.0
	result_panel.offset_right = 240.0
	result_panel.offset_bottom = 145.0

	var result_vbox := result_panel.get_node("VBox") as VBoxContainer
	result_vbox.add_theme_constant_override("separation", 12)

	_result_banner_panel = PanelContainer.new()
	var banner_sb := StyleBoxFlat.new()
	banner_sb.bg_color = Color("#1e365c")
	banner_sb.border_color = UIThemeHelper.COL_AMBER
	banner_sb.set_border_width_all(2)
	banner_sb.set_corner_radius_all(10)
	banner_sb.content_margin_left = 18.0
	banner_sb.content_margin_right = 18.0
	banner_sb.content_margin_top = 8.0
	banner_sb.content_margin_bottom = 8.0
	_result_banner_panel.add_theme_stylebox_override("panel", banner_sb)
	result_vbox.add_child(_result_banner_panel)
	result_vbox.move_child(_result_banner_panel, 0)

	result_vbox.remove_child(result_title)
	_result_banner_panel.add_child(result_title)

	_result_reward_pill = PanelContainer.new()
	_result_reward_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var rp_sb := StyleBoxFlat.new()
	rp_sb.bg_color = UIThemeHelper.COL_TRACK
	rp_sb.border_color = UIThemeHelper.COL_AMBER
	rp_sb.set_border_width_all(1)
	rp_sb.set_corner_radius_all(99)
	rp_sb.content_margin_left = 14.0
	rp_sb.content_margin_right = 16.0
	rp_sb.content_margin_top = 5.0
	rp_sb.content_margin_bottom = 5.0
	_result_reward_pill.add_theme_stylebox_override("panel", rp_sb)
	result_vbox.add_child(_result_reward_pill)
	result_vbox.move_child(_result_reward_pill, 2)

	var reward_row := HBoxContainer.new()
	reward_row.add_theme_constant_override("separation", 6)
	_result_reward_pill.add_child(reward_row)

	var r_coin := TextureRect.new()
	r_coin.texture = ICON_CREDIT
	r_coin.custom_minimum_size = Vector2(20, 20)
	r_coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r_coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	reward_row.add_child(r_coin)

	_result_reward_label = Label.new()
	_result_reward_label.name = "RewardLabel"
	_result_reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_reward_label.add_theme_font_size_override("font_size", 15)
	_result_reward_label.modulate = UIThemeHelper.COL_AMBER_BRIGHT
	reward_row.add_child(_result_reward_label)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	result_vbox.add_child(btn_row)

	var res_map := $ResultPanel/VBox/ChooseArena as Button
	result_vbox.remove_child(restart_button)
	result_vbox.remove_child(res_map)

	restart_button.text = "Chơi lại"
	restart_button.custom_minimum_size = Vector2(128, 40)
	res_map.text = "Bản đồ"
	res_map.custom_minimum_size = Vector2(120, 40)
	UIThemeHelper.style_pill_button(restart_button, true, 18)
	UIThemeHelper.style_pill_button(res_map, false, 18)
	btn_row.add_child(restart_button)
	btn_row.add_child(res_map)

	var result_hub := Button.new()
	result_hub.name = "ReturnToHub"
	result_hub.text = "Về HUB"
	result_hub.custom_minimum_size = Vector2(120, 40)
	UIThemeHelper.style_pill_button(result_hub, false, 18)
	result_hub.pressed.connect(func(): hub_requested.emit())
	btn_row.add_child(result_hub)


func _hide_all_hub_overlays() -> void:
	ready_panel.hide()
	concept_gallery.hide()
	garage_overlay.hide()
	shop_overlay.hide()
	missions_overlay.hide()
	settings_overlay.hide()
	hub_backdrop.visible = true
	hub_preview.visible = false
	if _hub_credits_badge != null:
		_hub_credits_badge.visible = false


func open_garage(focus_item_id: String = "") -> void:
	_hide_all_hub_overlays()
	garage_overlay.open_garage(focus_item_id)


func open_shop(focus_item_id: String = "", return_to: String = "hub") -> void:
	_shop_return_target = return_to
	_hide_all_hub_overlays()
	shop_overlay.open_shop(focus_item_id)


func open_missions() -> void:
	_hide_all_hub_overlays()
	missions_overlay.open_missions()


func open_settings() -> void:
	_hide_all_hub_overlays()
	settings_overlay.open_settings()


func _refresh_hub_profile() -> void:
	if _profile == null:
		return
	if _hub_credits_label != null:
		var is_en := TranslationServer.get_locale().begins_with("en")
		_hub_credits_label.text = ("%d Credits" if is_en else "%d xu") % _profile.credits
	if _hub_loadout_label != null:
		var ch := ArsenalCatalog.get_chassis(String(_profile.loadout.get(ArsenalCatalog.SLOT_CHASSIS, "")))
		var wp := ArsenalCatalog.get_weapon(String(_profile.loadout.get(ArsenalCatalog.SLOT_WEAPON, "")))
		_hub_loadout_label.text = "%s  •  %s" % [
			ch.display_name if ch != null else "Vanguard",
			wp.display_name if wp != null else "Standard Cannon",
		]
	if hub_preview != null:
		hub_preview.set_loadout(_profile.loadout)
	if _mission_dot != null:
		var has_claimable := false
		for m in _profile.get_mission_list():
			if not bool(m["claimed"]) and int(m["progress"]) >= int(m["target"]):
				has_claimable = true
				break
		_mission_dot.visible = has_claimable
	set_active_loadout_summary(_profile.loadout)


func _refresh_ability_hud() -> void:
	var actions := ["ability_1", "ability_2"]
	var fallbacks := ["Q", "E"]
	for i in range(2):
		if i >= _ability_slots.size():
			break
		var ui: Dictionary = _ability_slots[i]
		(ui["key_label"] as Label).text = UIThemeHelper.get_action_key_label(actions[i], fallbacks[i])
		if _ability_comp == null or not is_instance_valid(_ability_comp):
			(ui["icon"] as TextureRect).texture = ICON_SLOT_EMPTY
			(ui["rim"] as TextureRect).visible = false
			(ui["cd_label"] as Label).visible = false
			(ui["name_label"] as Label).text = "Empty"
			(ui["state_label"] as Label).text = "—"
			continue
		var st := _ability_comp.get_slot_state(i)
		var def := st.get("def") as AbilityDef
		if def == null:
			(ui["icon"] as TextureRect).texture = ICON_SLOT_EMPTY
			(ui["icon"] as TextureRect).modulate = Color(0.65, 0.72, 0.80, 0.75)
			(ui["rim"] as TextureRect).visible = false
			(ui["cd_label"] as Label).visible = false
			(ui["name_label"] as Label).text = "Empty"
			(ui["state_label"] as Label).text = "—"
			continue

		if ResourceLoader.exists(def.icon_path):
			(ui["icon"] as TextureRect).texture = load(def.icon_path)
		var active_rem := float(st.get("active_remaining", 0.0))
		var cd_rem := float(st.get("cooldown_remaining", 0.0))
		(ui["name_label"] as Label).text = def.display_name
		if active_rem > 0.0:
			(ui["icon"] as TextureRect).modulate = Color.WHITE
			(ui["rim"] as TextureRect).texture = ICON_ACTIVE_RIM
			(ui["rim"] as TextureRect).visible = true
			(ui["cd_label"] as Label).text = "%.1f" % active_rem
			(ui["cd_label"] as Label).visible = true
			(ui["state_label"] as Label).text = "ACTIVE"
		elif cd_rem > 0.0:
			(ui["icon"] as TextureRect).modulate = Color(0.45, 0.50, 0.58, 0.9)
			(ui["rim"] as TextureRect).texture = ICON_COOLDOWN_RING
			(ui["rim"] as TextureRect).visible = true
			(ui["cd_label"] as Label).text = "%.1f" % cd_rem
			(ui["cd_label"] as Label).visible = true
			(ui["state_label"] as Label).text = "%.1fs" % cd_rem
		else:
			(ui["icon"] as TextureRect).modulate = Color.WHITE
			(ui["rim"] as TextureRect).texture = ICON_READY_RIM
			(ui["rim"] as TextureRect).visible = true
			(ui["cd_label"] as Label).visible = false
			(ui["state_label"] as Label).text = "READY"


func _on_ability_feedback(_slot: int, message: String, is_error: bool) -> void:
	if message.is_empty():
		return
	var color := Color(1.0, 0.72, 0.42) if is_error else Color(0.55, 0.95, 1.0)
	show_toast(message, color, ICON_BLOCKED if is_error else null)


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_panel.visible = false


func set_arena(arena_ref: Arena) -> void:
	if minimap != null:
		minimap.set_arena(arena_ref)
	if arena_ref != null and is_instance_valid(arena_ref.player_tank):
		bind_ability_component(arena_ref.player_tank.ability_component)
		set_active_loadout_summary(arena_ref.player_tank.active_loadout)
	else:
		bind_ability_component(null)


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
		text = tr("Rapid Fire   •   Your tank shoots faster")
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
		ready_panel.visible or pause_panel.visible or result_panel.visible
		or garage_overlay.visible or shop_overlay.visible
		or missions_overlay.visible or settings_overlay.visible)


func update_enemies(remaining: int, total: int) -> void:
	enemy_label.text = "Enemies %d / %d" % [remaining, total]


func show_victory(reward: Dictionary = {}) -> void:
	pause_panel.visible = false
	result_title.text = "CHIẾN THẮNG!"
	result_title.modulate = UIThemeHelper.COL_AMBER_BRIGHT
	result_subtitle.text = "Đã hạ toàn bộ xe tăng địch."
	_update_result_reward(reward)
	if _modal_dimmer != null:
		_modal_dimmer.visible = true
	result_panel.visible = true
	_refresh_intro_hint()


func show_defeat(reward: Dictionary = {}) -> void:
	pause_panel.visible = false
	result_title.text = "THẤT BẠI"
	result_title.modulate = Color(0.95, 0.35, 0.35, 1.0)
	result_subtitle.text = "Xe tăng của bạn đã bị phá hủy."
	_update_result_reward(reward)
	if _modal_dimmer != null:
		_modal_dimmer.visible = true
	result_panel.visible = true
	_refresh_intro_hint()


func _update_result_reward(reward: Dictionary) -> void:
	if _result_reward_label == null:
		return
	var amount := int(reward.get("amount", 0))
	if reward.get("awarded", false) and amount > 0:
		_result_reward_label.text = "+%d xu (Tổng: %d xu)" % [amount, int(reward.get("total_credits", 0))]
	else:
		_result_reward_label.text = "Số dư: %d xu" % (_profile.credits if _profile != null else 0)


func set_paused(paused: bool) -> void:
	if result_panel.visible:
		pause_panel.visible = false
		return
	pause_panel.visible = paused
	if _modal_dimmer != null:
		_modal_dimmer.visible = paused
	_refresh_intro_hint()


func set_ready(waiting: bool) -> void:
	concept_gallery.hide()
	garage_overlay.hide()
	shop_overlay.hide()
	missions_overlay.hide()
	settings_overlay.hide()
	$ReadyPanel/VBox/MapConcepts.text = "Bản đồ: %s" % concept_gallery.get_selected_name()
	ready_panel.visible = waiting
	if hub_backdrop != null:
		hub_backdrop.visible = waiting
	if _hub_credits_badge != null:
		_hub_credits_badge.visible = waiting
	if hub_preview != null:
		hub_preview.visible = waiting
	if minimap != null:
		minimap.visible = not waiting
	if status_panel != null:
		status_panel.visible = not waiting
	if _ability_bar != null:
		_ability_bar.visible = not waiting
	if _pause_hud_btn != null:
		_pause_hud_btn.visible = not waiting
	if _modal_dimmer != null and waiting:
		_modal_dimmer.visible = false
	_refresh_hub_profile()
	_refresh_intro_hint()
	if waiting:
		start_button.grab_focus()


func reset_overlays() -> void:
	set_intro_hint("")
	set_ready(false)
	result_panel.visible = false
	pause_panel.visible = false
	if _modal_dimmer != null:
		_modal_dimmer.visible = false
	update_shield(false, 0.0)
	toast_panel.visible = false
	_toast_timer = 0.0
