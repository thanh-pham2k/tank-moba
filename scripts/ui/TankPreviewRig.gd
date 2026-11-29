class_name TankPreviewRig
extends SubViewportContainer

## Live 3D rotating tank preview rendered inside an isolated SubViewport for HUB and Garage.

const PLAYER_TANK_SCENE := preload("res://scenes/tanks/PlayerTank.tscn")

@export var auto_rotate := false
@export var drag_sensitivity := 0.01

var show_platform := false

var _viewport: SubViewport
var _camera: Camera3D
var _preview_chassis := ""
var _preview_weapon := ""
var _turntable: Node3D
var _tank: BaseTank
var _current_loadout: Dictionary = {}
var _dragging := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_build_rig()
	if not _current_loadout.is_empty():
		set_loadout(_current_loadout)


func _build_rig() -> void:
	if _viewport != null:
		return
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_viewport.msaa_3d = Viewport.MSAA_2X
	add_child(_viewport)

	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.0, 0.0, 0.0, 0.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.64, 0.78)
	env.ambient_light_energy = 0.62
	world_env.environment = env
	_viewport.add_child(world_env)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48.0, 37.0, 0.0)
	key_light.light_energy = 1.10
	key_light.light_color = Color(1.0, 0.96, 0.90)
	key_light.shadow_enabled = true
	key_light.shadow_blur = 1.5
	_viewport.add_child(key_light)

	var rim_light := DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-33.0, -147.0, 0.0)
	rim_light.light_energy = 0.44
	rim_light.light_color = Color(0.45, 0.78, 1.0)
	_viewport.add_child(rim_light)

	_camera = Camera3D.new()
	_camera.fov = 34.0
	_viewport.add_child(_camera)
	resized.connect(_frame_preview)
	_frame_preview()
	if show_platform:
		_add_platform()

	_turntable = Node3D.new()
	_viewport.add_child(_turntable)
	_add_contact_shadow()

	_tank = PLAYER_TANK_SCENE.instantiate() as BaseTank
	_tank.remove_from_group("player")
	_tank.set_meta("preview_only", true)
	_tank.collision_layer = 0
	_tank.collision_mask = 0
	# Disable gameplay physics/controllers on the visual preview instance.
	_tank.set_process(false)
	_tank.set_physics_process(false)
	var ctrl := _tank.get_node_or_null("PlayerController")
	if ctrl != null:
		ctrl.set_process(false)
		ctrl.set_physics_process(false)
		ctrl.set_process_input(false)
		ctrl.set_process_unhandled_input(false)
	_turntable.add_child(_tank)


func _frame_preview() -> void:
	var aspect := size.x / maxf(size.y, 1.0)
	var target := Vector3(0.0, 0.24, 0.0)
	var offset := Vector3(1.48, 0.84, -1.80)
	var base_distance := 1.12 if show_platform else 1.0
	_camera.position = target + offset * base_distance * maxf(1.0, 1.26 / maxf(aspect, 0.4))
	_camera.look_at(target, Vector3.UP)


func _add_platform() -> void:
	for layer: Array in [
		[0.904, 0.14, -0.078, Color("#263c55")],
		[0.91, 0.018, -0.04, Color("#d29a44")],
		[0.87, 0.07, -0.037, Color("#4a6078")],
	]:
		var material := StandardMaterial3D.new()
		material.albedo_color = layer[3]
		material.roughness = 0.65
		var mesh := CylinderMesh.new()
		mesh.top_radius = layer[0]
		mesh.bottom_radius = layer[0]
		mesh.height = layer[1]
		mesh.radial_segments = 48
		mesh.rings = 1
		mesh.material = material
		var platform := MeshInstance3D.new()
		platform.mesh = mesh
		platform.position.y = layer[2]
		_viewport.add_child(platform)


func _add_contact_shadow() -> void:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	fade.colors = PackedColorArray([Color(0.014, 0.020, 0.036, 0.86),
		Color(0.014, 0.020, 0.036, 0.54), Color(0.014, 0.020, 0.036, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = fade
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.34, 1.54)
	plane.material = material
	var shadow := MeshInstance3D.new()
	shadow.name = "ContactShadow"
	shadow.mesh = plane
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_turntable.add_child(shadow)


func _process(delta: float) -> void:
	if auto_rotate and _turntable != null and is_visible_in_tree():
		_turntable.rotation.y += delta * 0.55


func _gui_input(event: InputEvent) -> void:
	if _turntable == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			mouse_default_cursor_shape = Control.CURSOR_DRAG if _dragging else Control.CURSOR_POINTING_HAND
			if mb.pressed and mb.double_click:
				_turntable.rotation.y = 0.0
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_turntable.rotation.y += (event as InputEventMouseMotion).relative.x * drag_sensitivity
		accept_event()
	elif event is InputEventScreenDrag:
		_turntable.rotation.y += (event as InputEventScreenDrag).relative.x * drag_sensitivity
		accept_event()


func _input(event: InputEvent) -> void:
	if _dragging and event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			_dragging = false
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func set_loadout(loadout: Dictionary) -> void:
	_current_loadout = loadout.duplicate(true)
	if not is_instance_valid(_tank):
		return
	var chassis := ArsenalCatalog.get_chassis(String(loadout.get(ArsenalCatalog.SLOT_CHASSIS, ArsenalCatalog.DEFAULT_CHASSIS_ID)))
	var weapon := ArsenalCatalog.get_weapon(String(loadout.get(ArsenalCatalog.SLOT_WEAPON, ArsenalCatalog.DEFAULT_WEAPON_ID)))
	if chassis != null and chassis.id != _preview_chassis:
		TankVisualBuilder.apply_chassis(_tank, chassis.visual_style)
		_preview_chassis = chassis.id
	if weapon != null and weapon.id != _preview_weapon:
		TankVisualBuilder.apply_weapon(_tank, weapon.visual_style)
		_preview_weapon = weapon.id
