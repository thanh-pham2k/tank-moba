class_name Crosshair
extends Control

## Draws a clean arcade aiming reticle at the mouse cursor position.


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var mp := get_viewport().get_mouse_position()
	var col := Color(1.0, 0.92, 0.3, 0.9)
	draw_arc(mp, 10.0, 0.0, TAU, 24, col, 2.0)
	draw_line(mp + Vector2(-15, 0), mp + Vector2(-6, 0), col, 2.0)
	draw_line(mp + Vector2(6, 0), mp + Vector2(15, 0), col, 2.0)
	draw_line(mp + Vector2(0, -15), mp + Vector2(0, -6), col, 2.0)
	draw_line(mp + Vector2(0, 6), mp + Vector2(0, 15), col, 2.0)
