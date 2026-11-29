extends PanelContainer

signal closed
signal selected(index: int)

const MAPS := [
	["Green Frontier", "Forest paths and concealment brush.", preload("res://assets/maps/previews/green_frontier_overview.png")],
	["Desert Outpost", "Sand gusts, trap zones and a sheltered detour.", preload("res://assets/maps/previews/desert_outpost_overview.png")],
	["Frozen Valley", "A slippery frozen basin with safer snow routes.", preload("res://assets/maps/previews/frozen_valley_overview.png")],
	["Industrial Zone", "Conveyors, breakable drums and service lanes.", preload("res://assets/maps/previews/industrial_zone_overview.png")],
	["Volcanic Wasteland", "Lava channels, heated ground and crossings.", preload("res://assets/maps/previews/volcanic_wasteland_overview.png")],
	["Abandoned City", "A central avenue, side alleys and breakable shortcuts.", preload("res://assets/maps/previews/abandoned_city_overview.png")],
	["Toxic Swamp", "Slow mud, toxic pools and raised causeways.", preload("res://assets/maps/previews/toxic_swamp_overview.png")],
	["Iron Fortress", "Defensive gates, turret lanes and an inner arena.", preload("res://assets/maps/previews/iron_fortress_overview.png")],
]

const ICON_BACK := preload("res://assets/ui/ui_p10_hub_navigation_back.png")

@onready var _title: Label = $Content/Title
@onready var _preview: TextureRect = $Content/Preview
@onready var _description: Label = $Content/Description
@onready var _position_label: Label = $Content/Navigation/Position
@onready var _back: Button = $Content/Navigation/Back

var _index := 0
var _selected := 0
var _dots: Array[Panel] = []
var _left_preview: TextureRect
var _left_title: Label
var _right_preview: TextureRect
var _right_title: Label


func _ready() -> void:
	add_theme_stylebox_override("panel", UIThemeHelper.make_screen_backdrop_style())
	var content := $Content as VBoxContainer
	content.add_theme_constant_override("separation", 10)

	# Top bar with circular < back + centered "Chọn bản đồ"
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	content.add_child(top_bar)
	content.move_child(top_bar, 0)

	var top_back := UIThemeHelper.make_icon_back_button(ICON_BACK)
	top_back.pressed.connect(func(): closed.emit())
	top_bar.add_child(top_back)

	var hdr_lbl := Label.new()
	hdr_lbl.text = "Chọn bản đồ"
	hdr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_lbl.add_theme_font_size_override("font_size", 24)
	hdr_lbl.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_LIGHT)
	top_bar.add_child(hdr_lbl)

	var right_spacer := Control.new()
	right_spacer.custom_minimum_size = Vector2(42, 42)
	top_bar.add_child(right_spacer)

	# Build 3-card carousel around _preview
	var carousel := HBoxContainer.new()
	carousel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	carousel.alignment = BoxContainer.ALIGNMENT_CENTER
	carousel.add_theme_constant_override("separation", 16)
	content.add_child(carousel)
	content.move_child(carousel, _title.get_index())

	var left_card := _make_side_card()
	_left_preview = left_card["preview"]
	_left_title = left_card["title"]
	carousel.add_child(left_card["panel"])

	var center_card := PanelContainer.new()
	center_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_card.size_flags_stretch_ratio = 1.65
	center_card.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(true, false))
	carousel.add_child(center_card)

	content.remove_child(_preview)
	_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_card.add_child(_preview)

	_title.add_theme_font_size_override("font_size", 22)
	_title.add_theme_color_override("font_color", UIThemeHelper.COL_AMBER_BRIGHT)

	var right_card := _make_side_card()
	_right_preview = right_card["preview"]
	_right_title = right_card["title"]
	carousel.add_child(right_card["panel"])

	# Navigation & dots
	var nav := $Content/Navigation
	UIThemeHelper.style_pill_button(nav.get_node("Previous") as Button, true, 18)
	UIThemeHelper.style_pill_button(nav.get_node("Next") as Button, true, 18)
	UIThemeHelper.style_pill_button(nav.get_node("Select") as Button, true, 18)
	UIThemeHelper.style_pill_button(_back, false, 18)
	nav.get_node("Previous").text = "<"
	nav.get_node("Next").text = ">"
	nav.get_node("Select").text = "Chọn bản đồ"
	_back.text = "Quay lại"

	var dots_row := HBoxContainer.new()
	dots_row.name = "Dots"
	dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dots_row.add_theme_constant_override("separation", 8)
	content.add_child(dots_row)
	content.move_child(dots_row, nav.get_index())
	for _i in range(MAPS.size()):
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(10, 10)
		dots_row.add_child(dot)
		_dots.append(dot)

	$Content/Navigation/Previous.pressed.connect(func(): _show_map(_index - 1))
	$Content/Navigation/Next.pressed.connect(func(): _show_map(_index + 1))
	$Content/Navigation/Select.pressed.connect(func():
		_selected = _index
		selected.emit(_selected)
	)
	_back.pressed.connect(func(): closed.emit())


func _make_side_card() -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.custom_minimum_size = Vector2(210, 220)
	panel.modulate = Color(0.75, 0.80, 0.88, 0.72)
	panel.add_theme_stylebox_override("panel", UIThemeHelper.make_card_style(false, false))

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var preview := TextureRect.new()
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	vbox.add_child(preview)

	var title := Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", UIThemeHelper.COL_TEXT_MUTED)
	vbox.add_child(title)
	return {"panel": panel, "preview": preview, "title": title}


func open_gallery() -> void:
	_show_map(_selected)
	show()
	_back.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


func _show_map(index: int) -> void:
	_index = posmod(index, MAPS.size())
	var entry: Array = MAPS[_index]
	_title.text = entry[0]
	_description.text = entry[1]
	_preview.texture = entry[2]
	_position_label.text = "%d / %d" % [_index + 1, MAPS.size()]

	if _left_preview != null:
		var prev_entry: Array = MAPS[posmod(_index - 1, MAPS.size())]
		_left_title.text = prev_entry[0]
		_left_preview.texture = prev_entry[2]
	if _right_preview != null:
		var next_entry: Array = MAPS[posmod(_index + 1, MAPS.size())]
		_right_title.text = next_entry[0]
		_right_preview.texture = next_entry[2]

	for i in range(_dots.size()):
		var sb := StyleBoxFlat.new()
		sb.bg_color = UIThemeHelper.COL_AMBER_BRIGHT if i == _index else Color("#33445e")
		sb.set_corner_radius_all(99)
		_dots[i].add_theme_stylebox_override("panel", sb)


func get_selected_name() -> String:
	return MAPS[_selected][0]
