class_name SettingsOverlay
extends PanelContainer

## Settings overlay matching the Tank Chaos navy-slate & amber-gold reference (Panel 9).

signal closed

const ICON_GEAR := preload("res://assets/ui/ui_p10_hub_navigation_settings.png")
const ICON_BACK := preload("res://assets/ui/ui_p10_hub_navigation_back.png")

var _profile: ProfileManager
var _tab: String = "graphics"
var _tab_buttons: Dictionary = {}
var _content_vbox: VBoxContainer
var _back_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_theme_stylebox_override("panel", UIThemeHelper.make_window_panel_style(18.0))
	_build_ui()


func bind_profile(profile: ProfileManager) -> void:
	_profile = profile
	if not _profile.profile_changed.is_connected(_refresh):
		_profile.profile_changed.connect(_refresh)


func open_settings() -> void:
	if _profile == null:
		bind_profile(ProfileManager.get_shared())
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

	# Chamfered Header
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_header_bar_style())
	root_vbox.add_child(header_panel)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	header_panel.add_child(header)

	var icon := TextureRect.new()
	icon.texture = ICON_GEAR
	icon.custom_minimum_size = Vector2(28, 28)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(icon)

	var title := Label.new()
	title.text = "Cài đặt"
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

	# Split body: Left vertical pill tabs + Right settings panel
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	root_vbox.add_child(body)

	var sidebar := VBoxContainer.new()
	sidebar.custom_minimum_size = Vector2(180, 0)
	sidebar.add_theme_constant_override("separation", 8)
	body.add_child(sidebar)

	for tab_spec: Array in [
		["graphics", "Đồ họa"],
		["audio", "Âm thanh"],
		["controls", "Điều khiển"],
		["language", "Ngôn ngữ"],
	]:
		var btn := Button.new()
		btn.text = tab_spec[1]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 42)
		var key: String = tab_spec[0]
		btn.pressed.connect(func():
			_tab = key
			_refresh()
		)
		sidebar.add_child(btn)
		_tab_buttons[key] = btn

	var content_panel := PanelContainer.new()
	content_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(false, false))
	body.add_child(content_panel)

	_content_vbox = VBoxContainer.new()
	_content_vbox.add_theme_constant_override("separation", 16)
	content_panel.add_child(_content_vbox)


func _refresh() -> void:
	if _profile == null or not is_inside_tree():
		return
	for key: String in _tab_buttons:
		UIThemeHelper.style_pill_button(_tab_buttons[key] as Button, key == _tab, 18)

	for child in _content_vbox.get_children():
		_content_vbox.remove_child(child)
		child.queue_free()

	match _tab:
		"graphics":
			_add_option_row("Chất lượng", ["Cao", "Trung bình", "Thấp"], int(_profile.settings.get("quality", 0)),
				func(idx: int): _profile.update_setting("quality", idx))
			_add_slider_row("Độ sáng", 0.5, 1.5, float(_profile.settings.get("brightness", 1.0)),
				func(val: float): _profile.update_setting("brightness", val))
			_add_slider_row("Tương phản", 0.5, 1.5, float(_profile.settings.get("contrast", 1.0)),
				func(val: float): _profile.update_setting("contrast", val))
			_add_toggle_row("Hiệu ứng", bool(_profile.settings.get("vfx_enabled", true)),
				func(on: bool): _profile.update_setting("vfx_enabled", on))
		"audio":
			_add_slider_row("Âm lượng tổng", 0.0, 1.0, float(_profile.settings.get("master_volume", 1.0)),
				func(val: float):
					_profile.update_setting("master_volume", val)
					var idx := AudioServer.get_bus_index("Master")
					if idx >= 0:
						AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(0.001, val)))
			)
			_add_toggle_row("Bật âm thanh", bool(_profile.settings.get("sfx_enabled", true)),
				func(on: bool):
					_profile.update_setting("sfx_enabled", on)
					var idx := AudioServer.get_bus_index("Master")
					if idx >= 0:
						AudioServer.set_bus_mute(idx, not on)
			)
		"controls":
			_add_toggle_row("Tự bắn khi khóa địch", bool(_profile.settings.get("auto_fire", true)),
				func(on: bool): _profile.update_setting("auto_fire", on))
			_add_toggle_row("Tự khóa mục tiêu", bool(_profile.settings.get("auto_focus", true)),
				func(on: bool): _profile.update_setting("auto_focus", on))
			var hint := Label.new()
			hint.text = "Di chuyển: WASD / Mũi tên   •   Ngắm: Chuột   •   Bắn: Space\nKỹ năng: %s / %s   •   Tạm dừng: ESC" % [
				UIThemeHelper.get_action_key_label("ability_1", "Q"),
				UIThemeHelper.get_action_key_label("ability_2", "E"),
			]
			hint.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_MUTED)
			hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_content_vbox.add_child(hint)
		"language":
			var lang_idx := 0 if _profile.language.is_empty() else (1 if _profile.language == "en" else 2)
			_add_option_row("Ngôn ngữ", ["Theo hệ thống", "English", "Tiếng Việt"], lang_idx,
				func(idx: int):
					var code := "" if idx == 0 else ("en" if idx == 1 else "vi")
					_profile.set_language(code)
			)


func _add_option_row(label_text: String, options: Array[String], selected_idx: int, on_change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_content_vbox.add_child(row)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 16)
	row.add_child(lbl)

	var opt := OptionButton.new()
	opt.custom_minimum_size = Vector2(180, 36)
	for item in options:
		opt.add_item(item)
	opt.selected = clampi(selected_idx, 0, options.size() - 1)
	opt.item_selected.connect(on_change)
	row.add_child(opt)


func _add_slider_row(label_text: String, min_v: float, max_v: float, current_v: float, on_change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_content_vbox.add_child(row)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 16)
	row.add_child(lbl)

	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = 0.05
	slider.value = current_v
	slider.custom_minimum_size = Vector2(180, 24)
	slider.value_changed.connect(on_change)
	row.add_child(slider)


func _add_toggle_row(label_text: String, current_v: bool, on_change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_content_vbox.add_child(row)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 16)
	row.add_child(lbl)

	var toggle := CheckButton.new()
	toggle.button_pressed = current_v
	toggle.toggled.connect(on_change)
	row.add_child(toggle)
