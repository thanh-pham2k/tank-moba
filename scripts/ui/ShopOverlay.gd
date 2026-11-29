class_name ShopOverlay
extends PanelContainer

## Shop overlay matching the Tank Chaos navy-slate & amber-gold reference (Panel 7).

signal closed
signal open_garage_requested(item_id: String)

const ICON_SHOP := preload("res://assets/ui/ui_p10_hub_navigation_shop.png")
const ICON_CHASSIS := preload("res://assets/ui/ui_p10_hub_navigation_chassis.png")
const ICON_ARSENAL := preload("res://assets/ui/ui_p10_hub_navigation_arsenal.png")
const ICON_ABILITIES := preload("res://assets/ui/ui_p10_hub_navigation_abilities.png")
const ICON_EQUIPMENT := preload("res://assets/ui/ui_p10_hub_navigation_equipment.png")
const ICON_BACK := preload("res://assets/ui/ui_p10_hub_navigation_back.png")
const ICON_CREDIT := preload("res://assets/ui/ui_p10_shop_equipment_icons_credit.png")
const ICON_OWNED := preload("res://assets/ui/ui_p10_shop_equipment_icons_owned.png")
const ICON_LOCKED := preload("res://assets/ui/ui_p10_shop_equipment_icons_locked.png")
const ICON_EQUIPPED := preload("res://assets/ui/ui_p10_shop_equipment_icons_equipped.png")
const ICON_INSUFFICIENT := preload("res://assets/ui/ui_p10_shop_equipment_icons_insufficient_credits.png")

var _profile: ProfileManager
var _category: String = ArsenalCatalog.CATEGORY_CHASSIS
var _selected_id: String = ArsenalCatalog.DEFAULT_CHASSIS_ID
var _buying_lock: bool = false

var _credits_label: Label
var _tab_buttons: Dictionary = {}
var _items_grid: GridContainer
var _detail_icon: TextureRect
var _detail_title: Label
var _detail_price: Label
var _detail_desc: Label
var _feedback_icon: TextureRect
var _feedback_label: Label
var _buy_btn: Button
var _garage_btn: Button
var _back_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_theme_stylebox_override("panel", UIThemeHelper.make_screen_backdrop_style())
	_build_ui()


func bind_profile(profile: ProfileManager) -> void:
	_profile = profile
	if not _profile.profile_changed.is_connected(_refresh):
		_profile.profile_changed.connect(_refresh)


func open_shop(focus_item_id: String = "") -> void:
	if _profile == null:
		bind_profile(ProfileManager.get_shared())
	_buying_lock = false
	if not focus_item_id.is_empty() and ArsenalCatalog.has_item(focus_item_id):
		_category = ArsenalCatalog.get_category(focus_item_id)
		_selected_id = focus_item_id
	elif not ArsenalCatalog.has_item(_selected_id):
		_category = ArsenalCatalog.CATEGORY_CHASSIS
		_selected_id = ArsenalCatalog.DEFAULT_CHASSIS_ID
	_feedback_icon.visible = false
	_feedback_label.text = ""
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

	# Top Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	root_vbox.add_child(header)

	_back_btn = UIThemeHelper.make_icon_back_button(ICON_BACK)
	_back_btn.pressed.connect(func(): closed.emit())
	header.add_child(_back_btn)

	var title := Label.new()
	title.text = "Cửa hàng"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_LIGHT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var credit_pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = UIThemeHelper.COL_TRACK
	sb.border_color = UIThemeHelper.COL_AMBER
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(99)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	credit_pill.add_theme_stylebox_override("panel", sb)
	header.add_child(credit_pill)

	var credit_row := HBoxContainer.new()
	credit_row.add_theme_constant_override("separation", 6)
	credit_pill.add_child(credit_row)

	var credit_icon := TextureRect.new()
	credit_icon.texture = ICON_CREDIT
	credit_icon.custom_minimum_size = Vector2(20, 20)
	credit_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	credit_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	credit_row.add_child(credit_icon)

	_credits_label = Label.new()
	_credits_label.add_theme_font_size_override("font_size", 16)
	_credits_label.modulate = UIThemeHelper.COL_AMBER_BRIGHT
	credit_row.add_child(_credits_label)

	# Split body: Left vertical pill sidebar + Right grid & detail
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	root_vbox.add_child(body)

	var sidebar := VBoxContainer.new()
	sidebar.custom_minimum_size = Vector2(180, 0)
	sidebar.add_theme_constant_override("separation", 8)
	body.add_child(sidebar)

	for tab_spec: Array in [
		[ArsenalCatalog.CATEGORY_CHASSIS, "Thân xe", ICON_CHASSIS],
		[ArsenalCatalog.CATEGORY_WEAPON, "Vũ khí", ICON_ARSENAL],
		[ArsenalCatalog.CATEGORY_ABILITY, "Kỹ năng", ICON_ABILITIES],
		[ArsenalCatalog.CATEGORY_PASSIVE, "Trang bị", ICON_EQUIPMENT],
	]:
		var btn := Button.new()
		btn.text = tab_spec[1]
		btn.icon = tab_spec[2]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 44)
		var cat: String = tab_spec[0]
		btn.pressed.connect(func(): _switch_category(cat))
		sidebar.add_child(btn)
		_tab_buttons[cat] = btn

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	body.add_child(right_col)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_child(scroll)

	_items_grid = GridContainer.new()
	_items_grid.columns = 3
	_items_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_grid.add_theme_constant_override("h_separation", 8)
	_items_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_items_grid)

	# Detail Footer (icon left + info center + price/action right)
	var detail_panel := PanelContainer.new()
	detail_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(false, false))
	right_col.add_child(detail_panel)

	var detail_hbox := HBoxContainer.new()
	detail_hbox.add_theme_constant_override("separation", 14)
	detail_panel.add_child(detail_hbox)

	_detail_icon = TextureRect.new()
	_detail_icon.custom_minimum_size = Vector2(58, 58)
	_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail_hbox.add_child(_detail_icon)

	var detail_vbox := VBoxContainer.new()
	detail_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_vbox.add_theme_constant_override("separation", 4)
	detail_hbox.add_child(detail_vbox)

	_detail_title = Label.new()
	_detail_title.add_theme_font_size_override("font_size", 18)
	_detail_title.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_LIGHT)
	detail_vbox.add_child(_detail_title)

	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_MUTED)
	detail_vbox.add_child(_detail_desc)

	var feedback_row := HBoxContainer.new()
	feedback_row.add_theme_constant_override("separation", 6)
	detail_vbox.add_child(feedback_row)
	_feedback_icon = TextureRect.new()
	_feedback_icon.custom_minimum_size = Vector2(18, 18)
	_feedback_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_feedback_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_feedback_icon.visible = false
	feedback_row.add_child(_feedback_icon)
	_feedback_label = Label.new()
	feedback_row.add_child(_feedback_label)

	var right_actions := VBoxContainer.new()
	right_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	right_actions.add_theme_constant_override("separation", 6)
	detail_hbox.add_child(right_actions)

	_detail_price = Label.new()
	_detail_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_detail_price.add_theme_font_size_override("font_size", 16)
	_detail_price.modulate = UIThemeHelper.COL_AMBER_BRIGHT
	right_actions.add_child(_detail_price)

	_buy_btn = Button.new()
	_buy_btn.text = "Mua ngay"
	_buy_btn.custom_minimum_size = Vector2(140, 38)
	UIThemeHelper.style_pill_button(_buy_btn, true, 18)
	_buy_btn.pressed.connect(_on_buy_pressed)
	right_actions.add_child(_buy_btn)

	_garage_btn = Button.new()
	_garage_btn.text = "Gắn trong Nhà xe"
	_garage_btn.custom_minimum_size = Vector2(140, 38)
	UIThemeHelper.style_pill_button(_garage_btn, false, 18)
	_garage_btn.pressed.connect(func(): open_garage_requested.emit(_selected_id))
	right_actions.add_child(_garage_btn)


func _switch_category(cat: String) -> void:
	_category = cat
	var list := _items_for_category(cat)
	if not list.is_empty():
		_selected_id = String(list[0].get("id"))
	_feedback_icon.visible = false
	_feedback_label.text = ""
	_refresh()


func select_item(item_id: String) -> void:
	if not ArsenalCatalog.has_item(item_id):
		return
	_category = ArsenalCatalog.get_category(item_id)
	_selected_id = item_id
	_feedback_icon.visible = false
	_feedback_label.text = ""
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

	_credits_label.text = "%d xu" % _profile.credits
	for cat: String in _tab_buttons:
		UIThemeHelper.style_pill_button(_tab_buttons[cat] as Button, cat == _category, 18)

	for child in _items_grid.get_children():
		_items_grid.remove_child(child)
		child.queue_free()

	for def in _items_for_category(_category):
		var item_id := String(def.get("id"))
		var owned := _profile.is_owned(item_id)
		var equipped := _profile.is_equipped(item_id)
		var selected := item_id == _selected_id
		var price := int(def.get("price"))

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

		var price_lbl := Label.new()
		price_lbl.add_theme_font_size_override("font_size", 12)
		if equipped:
			price_lbl.text = "ĐANG GẮN"
			price_lbl.modulate = UIThemeHelper.COL_AMBER_BRIGHT
		elif owned:
			price_lbl.text = "ĐÃ SỞ HỮU"
			price_lbl.modulate = UIThemeHelper.COL_GREEN
		else:
			price_lbl.text = "%d xu" % price
			price_lbl.modulate = UIThemeHelper.COL_AMBER_BRIGHT if _profile.credits >= price else Color(1.0, 0.52, 0.48)
		vbox.add_child(price_lbl)

		_items_grid.add_child(card)

	var item := ArsenalCatalog.get_item(_selected_id)
	if item == null:
		return
	var owned_sel := _profile.is_owned(_selected_id)
	var price_sel := int(item.get("price"))
	var sel_icon_path := String(item.get("icon_path"))
	if _detail_icon != null and ResourceLoader.exists(sel_icon_path):
		_detail_icon.texture = load(sel_icon_path)
	_detail_title.text = "%s (%s)" % [tr(String(item.get("display_name"))), tr(String(item.get("role")))]
	_detail_price.text = "Đã sở hữu" if owned_sel else ("%d xu" % price_sel)
	_detail_desc.text = tr(String(item.get("description")))
	_buy_btn.visible = not owned_sel
	_buy_btn.disabled = owned_sel
	_garage_btn.visible = owned_sel


func _on_buy_pressed() -> void:
	if _profile == null or _buying_lock:
		return
	_buying_lock = true
	var res := _profile.purchase_item(_selected_id)
	_buying_lock = false
	_feedback_label.text = String(res.get("message", ""))
	if res.get("ok", false):
		_feedback_icon.texture = ICON_OWNED
		_feedback_icon.visible = true
		_feedback_label.modulate = UIThemeHelper.COL_GREEN
	else:
		_feedback_icon.texture = ICON_INSUFFICIENT
		_feedback_icon.visible = true
		_feedback_label.modulate = Color(1.0, 0.65, 0.38)
	_refresh()
