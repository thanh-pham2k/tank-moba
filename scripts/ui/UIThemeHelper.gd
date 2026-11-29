class_name UIThemeHelper
extends RefCounted

## Shared navy-slate & amber-gold UI theme builders matching the Tank Chaos HUB/Garage/Shop/Missions/Settings style.

const TEX_PANEL := preload("res://assets/ui/ui_p10_garage_ui_components_panel_frame.png")
const TEX_CARD := preload("res://assets/ui/ui_p10_garage_ui_components_item_card.png")
const TEX_CARD_SELECTED := preload("res://assets/ui/ui_p10_garage_ui_components_item_card_selected.png")
const TEX_CARD_LOCKED := preload("res://assets/ui/ui_p10_garage_ui_components_item_card_locked.png")
const TEX_BTN_DEFAULT := preload("res://assets/ui/ui_p10_garage_ui_components_action_default.png")
const TEX_BTN_FOCUSED := preload("res://assets/ui/ui_p10_garage_ui_components_action_focused.png")
const TEX_BTN_PRESSED := preload("res://assets/ui/ui_p10_garage_ui_components_action_pressed.png")
const TEX_SLOT := preload("res://assets/ui/ui_p10_garage_ui_components_slot_frame.png")

const COL_BG_NAVY := Color("#111b2b")
const COL_BG_PANEL := Color("#182438")
const COL_BG_CARD := Color("#152033")
const COL_BG_CARD_LOCKED := Color("#101724")
const COL_BORDER_STEEL := Color("#3b4f6e")
const COL_BORDER_BRIGHT := Color("#5b78a1")
const COL_AMBER := Color("#f4a81d")
const COL_AMBER_BRIGHT := Color("#ffbe3b")
const COL_AMBER_DARK := Color("#c9820d")
const COL_TEXT_LIGHT := Color("#eef4ff")
const COL_TEXT_MUTED := Color("#8ea2c0")
const COL_TEXT_DARK := Color("#131a24")
const COL_GREEN := Color("#52cc47")
const COL_TRACK := Color("#0c131f")


static func make_panel_style(texture: Texture2D = TEX_PANEL, margin: float = 18.0, pad: float = 14.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = texture
	sb.texture_margin_left = margin
	sb.texture_margin_top = margin
	sb.texture_margin_right = margin
	sb.texture_margin_bottom = margin
	sb.content_margin_left = pad
	sb.content_margin_top = pad
	sb.content_margin_right = pad
	sb.content_margin_bottom = pad
	return sb


static func make_window_panel_style(pad: float = 18.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.065, 0.105, 0.165, 0.96)
	sb.border_color = COL_BORDER_STEEL
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(pad)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 12
	return sb


static func make_header_bar_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#1e2d45")
	sb.border_color = COL_BORDER_BRIGHT
	sb.border_width_bottom = 2
	sb.border_width_top = 1
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb


static func make_screen_backdrop_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.032, 0.055, 0.102, 0.80)
	sb.content_margin_left = 28.0
	sb.content_margin_right = 28.0
	sb.content_margin_top = 20.0
	sb.content_margin_bottom = 22.0
	return sb


static func make_card_style(selected: bool = false, locked: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.055, 0.088, 0.145, 0.90) if locked else (Color(0.095, 0.155, 0.250, 0.95) if selected else Color(0.068, 0.112, 0.185, 0.92))
	sb.border_color = COL_AMBER_BRIGHT if selected else (Color("#23324a") if locked else Color("#2e4466"))
	sb.set_border_width_all(2 if selected else 1)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(12)
	if selected:
		sb.shadow_color = Color(1.0, 0.72, 0.15, 0.25)
		sb.shadow_size = 8
	return sb


static func make_icon_back_button(icon_tex: Texture2D) -> Button:
	var btn := Button.new()
	btn.icon = icon_tex
	btn.custom_minimum_size = Vector2(42, 42)
	btn.expand_icon = true
	btn.add_theme_constant_override("icon_max_width", 22)
	for state_name: String in ["normal", "hover", "focus", "pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#243652") if state_name in ["hover", "focus"] else Color("#152236")
		sb.border_color = COL_BORDER_BRIGHT if state_name in ["hover", "focus"] else COL_BORDER_STEEL
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(99)
		sb.set_content_margin_all(8)
		btn.add_theme_stylebox_override(state_name, sb)
	return btn


static func style_amber_slider(slider: HSlider) -> void:
	if slider == null:
		return
	var track := StyleBoxFlat.new()
	track.bg_color = COL_TRACK
	track.border_color = Color("#28374f")
	track.set_border_width_all(1)
	track.set_corner_radius_all(6)
	track.content_margin_top = 4.0
	track.content_margin_bottom = 4.0
	slider.add_theme_stylebox_override("slider", track)

	var fill := StyleBoxFlat.new()
	fill.bg_color = COL_AMBER
	fill.set_corner_radius_all(6)
	slider.add_theme_stylebox_override("grabber_area", fill)

	var fill_hl := StyleBoxFlat.new()
	fill_hl.bg_color = COL_AMBER_BRIGHT
	fill_hl.set_corner_radius_all(6)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_hl)


static func style_amber_toggle(toggle: CheckButton) -> void:
	if toggle == null:
		return
	toggle.modulate = COL_AMBER_BRIGHT if toggle.button_pressed else Color.WHITE
	toggle.toggled.connect(func(on: bool):
		toggle.modulate = COL_AMBER_BRIGHT if on else Color.WHITE
	)


static func make_pill_button_style(primary: bool, state: String = "normal") -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	if primary:
		match state:
			"hover":
				sb.bg_color = COL_AMBER_BRIGHT
				sb.border_color = Color("#ffe08a")
			"pressed":
				sb.bg_color = COL_AMBER_DARK
				sb.border_color = COL_AMBER
			_:
				sb.bg_color = COL_AMBER
				sb.border_color = COL_AMBER_BRIGHT
		sb.set_border_width_all(2)
	else:
		match state:
			"hover":
				sb.bg_color = Color("#253754")
				sb.border_color = COL_BORDER_BRIGHT
			"pressed":
				sb.bg_color = Color("#141e2f")
				sb.border_color = COL_BORDER_STEEL
			_:
				sb.bg_color = Color("#1b2940")
				sb.border_color = COL_BORDER_STEEL
		sb.set_border_width_all(1)
	return sb


static func style_pill_button(btn: Button, primary: bool = false, icon_width: int = 20) -> void:
	if btn == null:
		return
	btn.add_theme_constant_override("icon_max_width", icon_width)
	btn.add_theme_stylebox_override("normal", make_pill_button_style(primary, "normal"))
	btn.add_theme_stylebox_override("hover", make_pill_button_style(primary, "hover"))
	btn.add_theme_stylebox_override("focus", make_pill_button_style(primary, "hover"))
	btn.add_theme_stylebox_override("pressed", make_pill_button_style(primary, "pressed"))
	btn.add_theme_stylebox_override("disabled", make_pill_button_style(false, "pressed"))
	var font_col := COL_TEXT_DARK if primary else COL_TEXT_LIGHT
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", font_col)
	btn.add_theme_color_override("font_focus_color", font_col)
	btn.add_theme_color_override("font_pressed_color", font_col)


static func style_button(btn: Button) -> void:
	style_pill_button(btn, false, 20)


static func make_stat_bar(value: float, max_val: float, fill_color: Color = COL_AMBER) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = maxf(0.01, max_val)
	bar.value = clampf(value, 0.0, bar.max_value)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 12)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var track := StyleBoxFlat.new()
	track.bg_color = COL_TRACK
	track.border_color = Color("#28374f")
	track.set_border_width_all(1)
	track.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("background", track)

	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


static func make_badge_pill(text: String, bg_color: Color, text_color: Color = COL_TEXT_LIGHT) -> PanelContainer:
	var pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.set_corner_radius_all(99)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 3.0
	sb.content_margin_bottom = 3.0
	pill.add_theme_stylebox_override("panel", sb)
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", text_color)
	pill.add_child(lbl)
	return pill


static func get_action_key_label(action_name: String, fallback: String = "?") -> String:
	if not InputMap.has_action(action_name):
		return fallback
	var events := InputMap.action_get_events(action_name)
	for ev in events:
		if ev is InputEventKey:
			var key_ev := ev as InputEventKey
			var code := key_ev.physical_keycode if key_ev.physical_keycode != KEY_NONE else key_ev.keycode
			if code != KEY_NONE:
				return OS.get_keycode_string(code).to_upper()
	return fallback
