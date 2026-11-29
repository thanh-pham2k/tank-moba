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

@onready var _title: Label = $Content/Title
@onready var _preview: TextureRect = $Content/Preview
@onready var _description: Label = $Content/Description
@onready var _position_label: Label = $Content/Navigation/Position
@onready var _back: Button = $Content/Navigation/Back
var _index := 0
var _selected := 0
var _dots: Array[Panel] = []


func _ready() -> void:
	add_theme_stylebox_override("panel", UIThemeHelper.make_window_panel_style(18.0))
	var nav := $Content/Navigation
	UIThemeHelper.style_pill_button(nav.get_node("Previous") as Button, true, 18)
	UIThemeHelper.style_pill_button(nav.get_node("Next") as Button, true, 18)
	UIThemeHelper.style_pill_button(nav.get_node("Select") as Button, true, 18)
	UIThemeHelper.style_pill_button(_back, false, 18)
	nav.get_node("Previous").text = "<"
	nav.get_node("Next").text = ">"
	nav.get_node("Select").text = "Chọn bản đồ"
	_back.text = "Quay lại"

	# Add pagination dots above Navigation
	var dots_row := HBoxContainer.new()
	dots_row.name = "Dots"
	dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dots_row.add_theme_constant_override("separation", 8)
	$Content.add_child(dots_row)
	$Content.move_child(dots_row, nav.get_index())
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
	for i in range(_dots.size()):
		var sb := StyleBoxFlat.new()
		sb.bg_color = UIThemeHelper.COL_AMBER_BRIGHT if i == _index else Color("#33445e")
		sb.set_corner_radius_all(99)
		_dots[i].add_theme_stylebox_override("panel", sb)


func get_selected_name() -> String:
	return MAPS[_selected][0]
