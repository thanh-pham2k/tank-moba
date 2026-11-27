class_name GameCamera
extends Camera3D

@export var follow_smoothness: float = 10.0
@export_range(0.0, 0.5) var dead_zone_ratio: float = 0.12
@export_range(70.0, 90.0) var pitch_degrees: float = 80.0
@export var initial_zoom: float = 13.0
@export var min_zoom: float = 10.0
@export var max_zoom: float = 24.0
@export var zoom_step: float = 2.0
@export_range(0.0, 3.0) var edge_margin := 2.25
@export var arena_half_size := Vector2(40.0, 40.0)

var target: Node3D
var _requested_zoom: float


func _ready() -> void:
	projection = PROJECTION_ORTHOGONAL
	keep_aspect = KEEP_HEIGHT
	rotation_degrees.x = -pitch_degrees
	position.y = 28.0
	_requested_zoom = initial_zoom
	get_viewport().size_changed.connect(_apply_zoom)
	_apply_zoom()


func set_arena_bounds(half_size: Vector2) -> void:
	arena_half_size = half_size
	_apply_zoom()


func set_zoom(new_size: float) -> void:
	_requested_zoom = clampf(new_size, min_zoom, max_zoom)
	_apply_zoom()


func set_target(node: Node3D) -> void:
	target = node
	if is_instance_valid(target):
		_place(Vector2(target.global_position.x, target.global_position.z))


func screen_to_plane(point: Vector2, height: float = 0.0) -> Vector3:
	var origin := project_ray_origin(point)
	var direction := project_ray_normal(point)
	return origin + direction * ((height - origin.y) / direction.y)


func ground_view() -> Rect2:
	var viewport := get_viewport().get_visible_rect()
	var a := screen_to_plane(viewport.position)
	var b := screen_to_plane(viewport.end)
	return Rect2(Vector2(minf(a.x, b.x), minf(a.z, b.z)), Vector2(absf(b.x - a.x), absf(b.z - a.z)))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom(size - zoom_step)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom(size + zoom_step)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var center := ground_view().get_center()
	var tracked := Vector2(target.global_position.x, target.global_position.z)
	var dead_zone := ground_view().size * 0.5 * dead_zone_ratio
	var offset := tracked - center
	var desired := tracked - offset.clamp(-dead_zone, dead_zone)
	_place(center.lerp(desired, 1.0 - exp(-follow_smoothness * delta)))


func _aspect() -> float:
	var dimensions := get_viewport().get_visible_rect().size
	return dimensions.x / maxf(1.0, dimensions.y)


func _apply_zoom() -> void:
	var center := ground_view().get_center()
	var max_fit := minf(2.0 * arena_half_size.x / _aspect(),
		2.0 * arena_half_size.y * sin(deg_to_rad(pitch_degrees)))
	size = minf(_requested_zoom, max_fit)
	_place(center)


func _place(center: Vector2) -> void:
	var half_view := Vector2(size * _aspect(), size / sin(deg_to_rad(pitch_degrees))) * 0.5
	var travel := (arena_half_size + Vector2.ONE * edge_margin - half_view).max(Vector2.ZERO)
	var clamped := center.clamp(-travel, travel)
	position.x = clamped.x
	position.z = clamped.y + position.y / tan(deg_to_rad(pitch_degrees))
