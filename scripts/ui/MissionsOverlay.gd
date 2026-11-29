class_name MissionsOverlay
extends PanelContainer

## Missions overlay matching the Tank Chaos navy-slate & amber-gold reference (Panel 8).

signal closed

const ICON_TARGET := preload("res://assets/ui/ui_p10_hub_navigation_abilities.png")
const ICON_BACK := preload("res://assets/ui/ui_p10_hub_navigation_back.png")
const ICON_CREDIT := preload("res://assets/ui/ui_p10_shop_equipment_icons_credit.png")
const ICON_REWARD := preload("res://assets/ui/ui_p10_shop_equipment_icons_reward.png")
const ICON_OWNED := preload("res://assets/ui/ui_p10_shop_equipment_icons_owned.png")
const ICON_TROPHY := preload("res://assets/ui/ui_p10_hub_navigation_play.png")
const ICON_ENERGY := preload("res://assets/ui/icon_energy_rapid_fire.png")

var _profile: ProfileManager
var _list_vbox: VBoxContainer
var _status_label: Label
var _back_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_theme_stylebox_override("panel", UIThemeHelper.make_window_panel_style(18.0))
	_build_ui()


func bind_profile(profile: ProfileManager) -> void:
	_profile = profile
	if not _profile.profile_changed.is_connected(_refresh):
		_profile.profile_changed.connect(_refresh)


func open_missions() -> void:
	if _profile == null:
		bind_profile(ProfileManager.get_shared())
	_status_label.text = ""
	show()
	_refresh()
	_back_btn.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


func _build_ui() -> void:
	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 14)
	add_child(root_vbox)

	# Chamfered Header Bar
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_header_bar_style())
	root_vbox.add_child(header_panel)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	header_panel.add_child(header)

	var icon := TextureRect.new()
	icon.texture = ICON_TARGET
	icon.custom_minimum_size = Vector2(28, 28)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(icon)

	var title := Label.new()
	title.text = "Nhiệm vụ"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_LIGHT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	_back_btn = Button.new()
	_back_btn.text = "Quay lại"
	_back_btn.icon = ICON_BACK
	UIThemeHelper.style_pill_button(_back_btn, false, 18)
	_back_btn.pressed.connect(func(): closed.emit())
	header.add_child(_back_btn)

	# Mission Rows
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 12)
	scroll.add_child(_list_vbox)

	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 14)
	_status_label.modulate = UIThemeHelper.COL_AMBER_BRIGHT
	root_vbox.add_child(_status_label)


func _refresh() -> void:
	if _profile == null or not is_inside_tree():
		return
	for child in _list_vbox.get_children():
		_list_vbox.remove_child(child)
		child.queue_free()

	var icons := {
		"mission_wins_3": ICON_TROPHY,
		"mission_kills_10": ICON_REWARD,
		"mission_pickups_5": ICON_ENERGY,
	}

	for m in _profile.get_mission_list():
		var mid := String(m["id"])
		var progress := mini(int(m["progress"]), int(m["target"]))
		var target := int(m["target"])
		var claimed := bool(m["claimed"])
		var complete := progress >= target

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(complete and not claimed, false))
		_list_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)

		var m_icon := TextureRect.new()
		m_icon.texture = icons.get(mid, ICON_REWARD)
		m_icon.custom_minimum_size = Vector2(44, 44)
		m_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		m_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(m_icon)

		var mid_col := VBoxContainer.new()
		mid_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid_col.add_theme_constant_override("separation", 6)
		row.add_child(mid_col)

		var m_title := Label.new()
		m_title.text = String(m["title"])
		m_title.add_theme_font_size_override("font_size", 17)
		m_title.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_LIGHT)
		mid_col.add_child(m_title)

		var bar_row := HBoxContainer.new()
		bar_row.add_theme_constant_override("separation", 10)
		mid_col.add_child(bar_row)

		var fill_col := UIThemeHelper.COL_GREEN if complete else UIThemeHelper.COL_AMBER
		var bar := UIThemeHelper.make_stat_bar(float(progress), float(target), fill_col)
		bar_row.add_child(bar)

		var count_lbl := Label.new()
		count_lbl.text = "%d/%d" % [progress, target]
		count_lbl.custom_minimum_size = Vector2(54, 0)
		count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count_lbl.add_theme_font_size_override("font_size", 14)
		count_lbl.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_MUTED)
		bar_row.add_child(count_lbl)

		if claimed:
			var done_icon := TextureRect.new()
			done_icon.texture = ICON_OWNED
			done_icon.custom_minimum_size = Vector2(36, 36)
			done_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			done_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			row.add_child(done_icon)
		else:
			var claim_btn := Button.new()
			claim_btn.text = "+%d xu" % int(m["reward"])
			claim_btn.icon = ICON_CREDIT
			claim_btn.disabled = not complete
			UIThemeHelper.style_pill_button(claim_btn, complete, 20)
			claim_btn.pressed.connect(func(): _on_claim_pressed(mid))
			row.add_child(claim_btn)


func _on_claim_pressed(mission_id: String) -> void:
	if _profile == null:
		return
	var res := _profile.claim_mission(mission_id)
	if res.get("ok", false):
		_status_label.text = "Đã nhận +%d xu!" % int(res.get("amount", 0))
	_refresh()
