class_name GarageOverlay
extends PanelContainer

## Garage & Arsenal overlay matching the Tank Chaos navy-slate & amber-gold reference (Panels 4-6).

signal closed
signal open_shop_requested(item_id: String)

const ICON_GARAGE := preload("res://assets/ui/ui_p10_hub_navigation_garage.png")
const ICON_CHASSIS := preload("res://assets/ui/ui_p10_hub_navigation_chassis.png")
const ICON_ARSENAL := preload("res://assets/ui/ui_p10_hub_navigation_arsenal.png")
const ICON_ABILITIES := preload("res://assets/ui/ui_p10_hub_navigation_abilities.png")
const ICON_EQUIPMENT := preload("res://assets/ui/ui_p10_hub_navigation_equipment.png")
const ICON_BACK := preload("res://assets/ui/ui_p10_hub_navigation_back.png")
const ICON_OWNED := preload("res://assets/ui/ui_p10_shop_equipment_icons_owned.png")
const ICON_LOCKED := preload("res://assets/ui/ui_p10_shop_equipment_icons_locked.png")
const ICON_EQUIPPED := preload("res://assets/ui/ui_p10_shop_equipment_icons_equipped.png")

var _profile: ProfileManager
var _category: String = ArsenalCatalog.CATEGORY_CHASSIS
var _selected_id: String = ArsenalCatalog.DEFAULT_CHASSIS_ID
var _pending_replace_slot: String = ""
var _pending_replace_id: String = ""

var _tab_buttons: Dictionary = {}
var _items_grid: GridContainer
var _preview_rig: TankPreviewRig
var _slot_labels: Dictionary = {}
var _stat_rows: Dictionary = {}
var _detail_title: Label
var _detail_role: Label
var _detail_desc: Label
var _status_label: Label
var _equip_btn: Button
var _equip_alt_btn: Button
var _unequip_btn: Button
var _shop_btn: Button
var _confirm_box: HBoxContainer
var _confirm_label: Label
var _confirm_yes_btn: Button
var _confirm_no_btn: Button
var _reset_btn: Button
var _back_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_theme_stylebox_override("panel", UIThemeHelper.make_window_panel_style(16.0))
	_build_ui()


func bind_profile(profile: ProfileManager) -> void:
	_profile = profile
	if not _profile.profile_changed.is_connected(_refresh):
		_profile.profile_changed.connect(_refresh)


func open_garage(focus_item_id: String = "") -> void:
	if _profile == null:
		bind_profile(ProfileManager.get_shared())
	_pending_replace_slot = ""
	_pending_replace_id = ""
	if not focus_item_id.is_empty() and ArsenalCatalog.has_item(focus_item_id):
		_category = ArsenalCatalog.get_category(focus_item_id)
		_selected_id = focus_item_id
	elif not ArsenalCatalog.has_item(_selected_id):
		_category = ArsenalCatalog.CATEGORY_CHASSIS
		_selected_id = String(_profile.loadout.get(ArsenalCatalog.SLOT_CHASSIS, ArsenalCatalog.DEFAULT_CHASSIS_ID))
	show()
	_refresh()
	_back_btn.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


func _build_ui() -> void:
	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	add_child(root_vbox)

	# Chamfered Header Bar
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_header_bar_style())
	root_vbox.add_child(header_panel)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	header_panel.add_child(header)

	var icon := TextureRect.new()
	icon.texture = ICON_GARAGE
	icon.custom_minimum_size = Vector2(28, 28)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(icon)

	var title := Label.new()
	title.text = "Nhà xe"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_LIGHT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	_reset_btn = Button.new()
	_reset_btn.text = "Mặc định"
	UIThemeHelper.style_pill_button(_reset_btn, false, 18)
	_reset_btn.pressed.connect(func():
		if _profile != null:
			_profile.reset_loadout_to_default()
			_status_label.text = "Đã khôi phục trang bị mặc định."
	)
	header.add_child(_reset_btn)

	_back_btn = Button.new()
	_back_btn.text = "Quay lại"
	_back_btn.icon = ICON_BACK
	UIThemeHelper.style_pill_button(_back_btn, false, 18)
	_back_btn.pressed.connect(func(): closed.emit())
	header.add_child(_back_btn)

	# Main split
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	root_vbox.add_child(body)

	# Left column: 3D Preview + Visual Stat Bars + Active Loadout
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(360, 0)
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 0.88
	left_col.add_theme_constant_override("separation", 8)
	body.add_child(left_col)

	var preview_panel := PanelContainer.new()
	preview_panel.custom_minimum_size = Vector2(0, 195)
	preview_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(false, false))
	left_col.add_child(preview_panel)

	_preview_rig = TankPreviewRig.new()
	_preview_rig.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_rig.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_panel.add_child(_preview_rig)

	# Visual Stat Bars (Panel 5 style)
	var stats_panel := PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(false, false))
	left_col.add_child(stats_panel)

	var stats_vbox := VBoxContainer.new()
	stats_vbox.add_theme_constant_override("separation", 6)
	stats_panel.add_child(stats_vbox)

	for stat_spec: Array in [
		["hp", "Máu", 210.0],
		["speed", "Tốc độ", 9.0],
		["damage", "Sát thương", 55.0],
		["firerate", "Nhịp bắn", 8.0],
	]:
		var srow := HBoxContainer.new()
		srow.add_theme_constant_override("separation", 8)
		stats_vbox.add_child(srow)

		var slbl := Label.new()
		slbl.text = stat_spec[1]
		slbl.custom_minimum_size = Vector2(82, 0)
		slbl.add_theme_font_size_override("font_size", 13)
		slbl.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_MUTED)
		srow.add_child(slbl)

		var sbar := UIThemeHelper.make_stat_bar(0.0, float(stat_spec[2]), UIThemeHelper.COL_AMBER)
		srow.add_child(sbar)

		var sval := Label.new()
		sval.custom_minimum_size = Vector2(74, 0)
		sval.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		sval.add_theme_font_size_override("font_size", 13)
		srow.add_child(sval)

		_stat_rows[stat_spec[0]] = [sbar, sval, float(stat_spec[2])]

	# Active Loadout Strip
	var loadout_panel := PanelContainer.new()
	loadout_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(false, false))
	left_col.add_child(loadout_panel)

	var loadout_vbox := VBoxContainer.new()
	loadout_vbox.add_theme_constant_override("separation", 3)
	loadout_panel.add_child(loadout_vbox)

	var loadout_hdr := Label.new()
	loadout_hdr.text = "TRANG BỊ ĐANG GẮN"
	loadout_hdr.add_theme_font_size_override("font_size", 12)
	loadout_hdr.add_theme_color_override("font_color", UIThemeHelper.COL_AMBER_BRIGHT)
	loadout_vbox.add_child(loadout_hdr)

	for slot_entry: Array in [
		[ArsenalCatalog.SLOT_CHASSIS, "Thân xe"],
		[ArsenalCatalog.SLOT_WEAPON, "Vũ khí"],
		[ArsenalCatalog.SLOT_ABILITY_Q, "Kỹ năng Q"],
		[ArsenalCatalog.SLOT_ABILITY_E, "Kỹ năng E"],
		[ArsenalCatalog.SLOT_PASSIVE, "Trang bị"],
	]:
		var lbl := Label.new()
		lbl.add_theme_font_size_override("font_size", 13)
		loadout_vbox.add_child(lbl)
		_slot_labels[slot_entry[0]] = [slot_entry[1], lbl]

	# Right column: Pill Tabs + Item Grid + Item Details & Actions
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 1.25
	right_col.add_theme_constant_override("separation", 10)
	body.add_child(right_col)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	right_col.add_child(tabs)

	for tab_spec: Array in [
		[ArsenalCatalog.CATEGORY_CHASSIS, "Thân xe", ICON_CHASSIS],
		[ArsenalCatalog.CATEGORY_WEAPON, "Vũ khí", ICON_ARSENAL],
		[ArsenalCatalog.CATEGORY_ABILITY, "Kỹ năng", ICON_ABILITIES],
		[ArsenalCatalog.CATEGORY_PASSIVE, "Trang bị", ICON_EQUIPMENT],
	]:
		var btn := Button.new()
		btn.text = tab_spec[1]
		btn.icon = tab_spec[2]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cat: String = tab_spec[0]
		btn.pressed.connect(func(): _switch_category(cat))
		tabs.add_child(btn)
		_tab_buttons[cat] = btn

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_child(scroll)

	_items_grid = GridContainer.new()
	_items_grid.columns = 3
	_items_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_grid.add_theme_constant_override("h_separation", 8)
	_items_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_items_grid)

	# Selected Item Detail + Actions
	var detail_panel := PanelContainer.new()
	detail_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(false, false))
	right_col.add_child(detail_panel)

	var detail_vbox := VBoxContainer.new()
	detail_vbox.add_theme_constant_override("separation", 6)
	detail_panel.add_child(detail_vbox)

	var title_row := HBoxContainer.new()
	detail_vbox.add_child(title_row)
	_detail_title = Label.new()
	_detail_title.add_theme_font_size_override("font_size", 18)
	_detail_title.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_LIGHT)
	_detail_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(_detail_title)
	_detail_role = Label.new()
	_detail_role.modulate = UIThemeHelper.COL_AMBER_BRIGHT
	title_row.add_child(_detail_role)

	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_MUTED)
	detail_vbox.add_child(_detail_desc)

	_status_label = Label.new()
	_status_label.modulate = Color(0.55, 0.92, 1.0)
	detail_vbox.add_child(_status_label)

	_confirm_box = HBoxContainer.new()
	_confirm_box.visible = false
	_confirm_box.add_theme_constant_override("separation", 8)
	detail_vbox.add_child(_confirm_box)
	_confirm_label = Label.new()
	_confirm_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_box.add_child(_confirm_label)
	_confirm_yes_btn = Button.new()
	_confirm_yes_btn.text = "Xác nhận thay"
	UIThemeHelper.style_pill_button(_confirm_yes_btn, true, 18)
	_confirm_yes_btn.pressed.connect(_confirm_replace)
	_confirm_box.add_child(_confirm_yes_btn)
	_confirm_no_btn = Button.new()
	_confirm_no_btn.text = "Hủy"
	UIThemeHelper.style_pill_button(_confirm_no_btn, false, 18)
	_confirm_no_btn.pressed.connect(func():
		_pending_replace_slot = ""
		_pending_replace_id = ""
		_confirm_box.visible = false
	)
	_confirm_box.add_child(_confirm_no_btn)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	detail_vbox.add_child(actions)

	_equip_btn = Button.new()
	_equip_btn.text = "Trang bị"
	UIThemeHelper.style_pill_button(_equip_btn, true, 18)
	_equip_btn.pressed.connect(func(): _on_equip_pressed(0))
	actions.add_child(_equip_btn)

	_equip_alt_btn = Button.new()
	_equip_alt_btn.text = "Gắn [E]"
	UIThemeHelper.style_pill_button(_equip_alt_btn, false, 18)
	_equip_alt_btn.pressed.connect(func(): _on_equip_pressed(1))
	actions.add_child(_equip_alt_btn)

	_unequip_btn = Button.new()
	_unequip_btn.text = "Gỡ bỏ"
	UIThemeHelper.style_pill_button(_unequip_btn, false, 18)
	_unequip_btn.pressed.connect(_on_unequip_pressed)
	actions.add_child(_unequip_btn)

	_shop_btn = Button.new()
	_shop_btn.text = "Mở Cửa hàng"
	UIThemeHelper.style_pill_button(_shop_btn, true, 18)
	_shop_btn.pressed.connect(func(): open_shop_requested.emit(_selected_id))
	actions.add_child(_shop_btn)


func _switch_category(cat: String) -> void:
	_category = cat
	_pending_replace_slot = ""
	_pending_replace_id = ""
	_confirm_box.visible = false
	var list := _items_for_category(cat)
	if not list.is_empty():
		_selected_id = String(list[0].get("id"))
	_refresh()


func select_item(item_id: String) -> void:
	if not ArsenalCatalog.has_item(item_id):
		return
	_category = ArsenalCatalog.get_category(item_id)
	_selected_id = item_id
	_pending_replace_slot = ""
	_pending_replace_id = ""
	_confirm_box.visible = false
	_refresh()


func _items_for_category(cat: String) -> Array:
	match cat:
		ArsenalCatalog.CATEGORY_CHASSIS:
			return ArsenalCatalog.get_chassis_list()
		ArsenalCatalog.CATEGORY_WEAPON:
			return ArsenalCatalog.get_weapon_list()
		ArsenalCatalog.CATEGORY_ABILITY:
			return ArsenalCatalog.get_ability_list()
		ArsenalCatalog.CATEGORY_PASSIVE:
			return ArsenalCatalog.get_passive_list()
		_:
			return []


func _refresh() -> void:
	if _profile == null or not is_inside_tree():
		return

	for cat: String in _tab_buttons:
		UIThemeHelper.style_pill_button(_tab_buttons[cat] as Button, cat == _category, 18)

	for slot: String in _slot_labels:
		var entry: Array = _slot_labels[slot]
		var prefix: String = entry[0]
		var lbl: Label = entry[1]
		var eq_id := String(_profile.loadout.get(slot, ""))
		if slot == ArsenalCatalog.SLOT_ABILITY_Q:
			prefix = "Kỹ năng [%s]" % UIThemeHelper.get_action_key_label("ability_1", "Q")
		elif slot == ArsenalCatalog.SLOT_ABILITY_E:
			prefix = "Kỹ năng [%s]" % UIThemeHelper.get_action_key_label("ability_2", "E")
		if eq_id.is_empty() or not ArsenalCatalog.has_item(eq_id):
			lbl.text = "%s: (Trống)" % prefix
			lbl.modulate = UIThemeHelper.COL_TEXT_MUTED
		else:
			lbl.text = "%s: %s" % [prefix, String(ArsenalCatalog.get_item(eq_id).get("display_name"))]
			lbl.modulate = UIThemeHelper.COL_TEXT_LIGHT

	for child in _items_grid.get_children():
		_items_grid.remove_child(child)
		child.queue_free()

	for def in _items_for_category(_category):
		var item_id := String(def.get("id"))
		var owned := _profile.is_owned(item_id)
		var equipped := _profile.is_equipped(item_id)
		var selected := item_id == _selected_id

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(selected, not owned))

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 4)
		card.add_child(vbox)

		var top := HBoxContainer.new()
		vbox.add_child(top)

		var tex_rect := TextureRect.new()
		var icon_path := String(def.get("icon_path"))
		if ResourceLoader.exists(icon_path):
			tex_rect.texture = load(icon_path)
		tex_rect.custom_minimum_size = Vector2(46, 46)
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		top.add_child(tex_rect)

		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(spacer)

		var badge := TextureRect.new()
		badge.texture = ICON_EQUIPPED if equipped else (ICON_OWNED if owned else ICON_LOCKED)
		badge.custom_minimum_size = Vector2(20, 20)
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		top.add_child(badge)

		var name_btn := Button.new()
		name_btn.text = String(def.get("display_name"))
		name_btn.flat = true
		name_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_btn.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_LIGHT)
		name_btn.pressed.connect(func(): select_item(item_id))
		vbox.add_child(name_btn)

		var state_lbl := Label.new()
		state_lbl.add_theme_font_size_override("font_size", 12)
		if equipped:
			state_lbl.text = "ĐANG GẮN"
			state_lbl.modulate = UIThemeHelper.COL_AMBER_BRIGHT
		elif owned:
			state_lbl.text = "MẶC ĐỊNH" if def.get("starter") else "ĐÃ SỞ HỮU"
			state_lbl.modulate = UIThemeHelper.COL_GREEN
		else:
			state_lbl.text = "%d xu" % int(def.get("price"))
			state_lbl.modulate = UIThemeHelper.COL_TEXT_MUTED
		vbox.add_child(state_lbl)

		_items_grid.add_child(card)

	_refresh_detail_and_preview()


func _refresh_detail_and_preview() -> void:
	var item := ArsenalCatalog.get_item(_selected_id)
	if item == null:
		return

	_detail_title.text = tr(String(item.get("display_name")))
	_detail_role.text = tr(String(item.get("role")))
	var desc := tr(String(item.get("description")))
	if item is WeaponDef:
		desc += "\nEnergy: %s" % (item as WeaponDef).energy_notes
	elif item is AbilityDef:
		var ab := item as AbilityDef
		desc += "\nHiệu lực: %.1fs   •   Hồi chiêu: %.1fs" % [ab.duration, ab.cooldown]
	_detail_desc.text = desc

	var preview_loadout := _profile.get_loadout_snapshot()
	match _category:
		ArsenalCatalog.CATEGORY_CHASSIS:
			preview_loadout[ArsenalCatalog.SLOT_CHASSIS] = _selected_id
		ArsenalCatalog.CATEGORY_WEAPON:
			preview_loadout[ArsenalCatalog.SLOT_WEAPON] = _selected_id
		ArsenalCatalog.CATEGORY_PASSIVE:
			preview_loadout[ArsenalCatalog.SLOT_PASSIVE] = _selected_id
	_preview_rig.set_loadout(preview_loadout)

	var cur := ArsenalCatalog.build_tank_stats(_profile.loadout)
	var nxt := ArsenalCatalog.build_tank_stats(preview_loadout)
	var cur_rps := 1.0 / maxf(0.01, cur.fire_cooldown)
	var nxt_rps := 1.0 / maxf(0.01, nxt.fire_cooldown)

	_update_stat_row("hp", nxt.max_hp, nxt.max_hp - cur.max_hp, "%.0f")
	_update_stat_row("speed", nxt.move_speed, nxt.move_speed - cur.move_speed, "%.1f")
	_update_stat_row("damage", nxt.projectile_damage, nxt.projectile_damage - cur.projectile_damage, "%.0f")
	_update_stat_row("firerate", nxt_rps, nxt_rps - cur_rps, "%.1f/s")

	var owned := _profile.is_owned(_selected_id)
	var equipped := _profile.is_equipped(_selected_id)
	var q_key := UIThemeHelper.get_action_key_label("ability_1", "Q")
	var e_key := UIThemeHelper.get_action_key_label("ability_2", "E")

	_equip_btn.visible = owned and (_category == ArsenalCatalog.CATEGORY_ABILITY or not equipped)
	_equip_alt_btn.visible = owned and _category == ArsenalCatalog.CATEGORY_ABILITY
	_equip_btn.text = ("Gắn [%s]" % q_key) if _category == ArsenalCatalog.CATEGORY_ABILITY else "Trang bị"
	_equip_alt_btn.text = "Gắn [%s]" % e_key
	_unequip_btn.visible = owned and equipped and (_category == ArsenalCatalog.CATEGORY_ABILITY or _category == ArsenalCatalog.CATEGORY_PASSIVE)
	_shop_btn.visible = not owned


func _update_stat_row(key: String, value: float, diff: float, fmt: String) -> void:
	if not _stat_rows.has(key):
		return
	var row: Array = _stat_rows[key]
	var bar: ProgressBar = row[0]
	var lbl: Label = row[1]
	bar.value = clampf(value, 0.0, bar.max_value)
	var val_str := fmt % value
	if absf(diff) >= 0.05:
		var sign_s := "+" if diff > 0.0 else ""
		lbl.text = "%s (%s%s)" % [val_str, sign_s, fmt % diff]
		lbl.modulate = UIThemeHelper.COL_GREEN if diff > 0.0 else Color(1.0, 0.52, 0.52)
	else:
		lbl.text = val_str
		lbl.modulate = UIThemeHelper.COL_TEXT_LIGHT


func _on_equip_pressed(ability_slot_index: int) -> void:
	if _profile == null:
		return
	var target_slot := _target_slot_for_category(_category, ability_slot_index)
	var existing := String(_profile.loadout.get(target_slot, ""))
	if ArsenalCatalog.is_slot_optional(target_slot) and not existing.is_empty() and existing != _selected_id:
		_pending_replace_slot = target_slot
		_pending_replace_id = _selected_id
		var existing_name := String(ArsenalCatalog.get_item(existing).get("display_name"))
		_confirm_label.text = "Thay thế %s trong ô này?" % existing_name
		_confirm_box.visible = true
		return
	_apply_equip(target_slot, _selected_id)


func _confirm_replace() -> void:
	if not _pending_replace_slot.is_empty():
		_apply_equip(_pending_replace_slot, _pending_replace_id)
	_pending_replace_slot = ""
	_pending_replace_id = ""
	_confirm_box.visible = false


func _apply_equip(slot: String, item_id: String) -> void:
	var res := _profile.equip_item(slot, item_id)
	_status_label.text = String(res.get("message", ""))


func _on_unequip_pressed() -> void:
	if _profile == null:
		return
	if _category == ArsenalCatalog.CATEGORY_PASSIVE:
		_apply_equip(ArsenalCatalog.SLOT_PASSIVE, "")
	elif _category == ArsenalCatalog.CATEGORY_ABILITY:
		if _profile.loadout.get(ArsenalCatalog.SLOT_ABILITY_Q) == _selected_id:
			_apply_equip(ArsenalCatalog.SLOT_ABILITY_Q, "")
		elif _profile.loadout.get(ArsenalCatalog.SLOT_ABILITY_E) == _selected_id:
			_apply_equip(ArsenalCatalog.SLOT_ABILITY_E, "")


func _target_slot_for_category(cat: String, ability_slot_index: int) -> String:
	match cat:
		ArsenalCatalog.CATEGORY_CHASSIS:
			return ArsenalCatalog.SLOT_CHASSIS
		ArsenalCatalog.CATEGORY_WEAPON:
			return ArsenalCatalog.SLOT_WEAPON
		ArsenalCatalog.CATEGORY_ABILITY:
			return ArsenalCatalog.SLOT_ABILITY_Q if ability_slot_index == 0 else ArsenalCatalog.SLOT_ABILITY_E
		ArsenalCatalog.CATEGORY_PASSIVE:
			return ArsenalCatalog.SLOT_PASSIVE
		_:
			return ""
