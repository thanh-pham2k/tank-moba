class_name TankVisualBuilder
extends RefCounted

## Shared satin geometry for the arena and turntable. All groups are opaque
## and baked by material, with one armor material per tank for damage feedback.

const GEO := preload("res://scripts/tanks/ToyMesh.gd")
const FORWARD := Basis(Vector3.RIGHT, -PI / 2.0)
const SIDE := Basis(Vector3.FORWARD, PI / 2.0)
const GUN := Color("#373c54")
const BELT := Color("#282b3a")
const RIM := Color("#626b84")
const GOLD := Color("#edab32")
const CYAN := Color("#52c5e7")
const MUZZLES := {
	"gatling_gun": Vector3(0, 0, -0.74), "rocket_launcher": Vector3(0, 0.10, -0.56),
	"railgun": Vector3(0, 0.03, -0.90), "tesla_cannon": Vector3(0, 0.02, -0.68),
	"cryo_cannon": Vector3(0, 0, -0.68), "flamethrower": Vector3(0, 0, -0.58),
	"plasma_cannon": Vector3(0, 0, -0.66),
}

static var _chassis_meshes: Dictionary = {}
static var _weapon_meshes: Dictionary = {}
static var _materials: Dictionary = {}


static func armor_material(color: Color) -> StandardMaterial3D:
	return _material(color, 0.44)


static func apply_chassis(tank: BaseTank, style: String) -> void:
	if not _chassis_meshes.has(style):
		_chassis_meshes[style] = _build_chassis(style)
	var meshes: Array = _chassis_meshes[style]
	tank.chassis_mesh.mesh = meshes[0]
	var root := _reset(tank.chassis_visual, "ChassisDetails")
	_install(root, "TrackBelts", meshes[1], BELT, 0.66)
	_install(root, "Wheels", meshes[2], RIM, 0.48)
	_install(root, "ChassisTrim", meshes[3], GOLD, 0.41)


static func apply_weapon(tank: BaseTank, style: String) -> void:
	if not _weapon_meshes.has(style):
		_weapon_meshes[style] = _build_weapon(style)
	var meshes: Array = _weapon_meshes[style]
	tank.turret_mesh.mesh = meshes[0]
	var root := _reset(tank.turret, "WeaponDetails")
	_install(root, "Gunmetal", meshes[1], GUN, 0.43)
	_install(root, "WeaponTrim", meshes[2], GOLD, 0.41)
	_install(root, "WeaponInsert", meshes[3], CYAN, 0.46)
	tank.muzzle.position = MUZZLES.get(style, Vector3(0, 0, -0.76))


static func _build_chassis(style: String) -> Array:
	var width := 0.90
	var length := 1.05
	var shoulder := 0.34
	var roof := 0.39
	match style:
		"scout":
			width = 0.80
			length = 1.10
			shoulder = 0.30
			roof = 0.365
		"bulwark":
			width = 0.99
			length = 1.10
			shoulder = 0.37
			roof = 0.405
		"patrol":
			width = 0.84
			shoulder = 0.32
		"fortress":
			width = 0.98
			shoulder = 0.37
			roof = 0.405
	var armor := GEO.shell([
		Vector4(0.225, width - 0.065, length - 0.045, 0.07),
		Vector4(0.253, width, length, 0.09),
		Vector4(shoulder, width - 0.026, length - 0.032, 0.09),
		Vector4(roof, width - 0.17, length - 0.17, 0.085),
		Vector4(roof + 0.008, width - 0.21, length - 0.21, 0.075),
	])
	var track := GEO.shell([
		Vector4(-0.111, 0.26, length - 0.08, 0.12),
		Vector4(-0.092, 0.29, length - 0.04, 0.135),
		Vector4(0.096, 0.29, length - 0.04, 0.135),
		Vector4(0.115, 0.26, length - 0.08, 0.12),
		Vector4(0.115, 0.198, length - 0.147, 0.09),
		Vector4(0.094, 0.176, length - 0.175, 0.081),
		Vector4(-0.09, 0.176, length - 0.175, 0.081),
		Vector4(-0.111, 0.198, length - 0.147, 0.09),
		Vector4(-0.111, 0.26, length - 0.08, 0.12),
	], false)
	var tracks := SurfaceTool.new()
	var wheels := SurfaceTool.new()
	var trim := SurfaceTool.new()
	var wheel := GEO.axial(0.103, 0.105, 0.057, 14)
	var hub := GEO.axial(0.039, 0.027, 0.0, 12)
	var cleat := GEO.block(Vector3(0.20, 0.024, 0.088), 0.008)
	var guard := GEO.block(Vector3(0.25, 0.065, 0.91), 0.022)
	GEO.append(tracks, GEO.block(Vector3(width * 0.74, 0.17, length * 0.81), 0.032), Vector3(0, 0.144, 0))
	GEO.append(wheels, GEO.block(Vector3(width * 0.55, 0.087, 0.078), 0.018),
		Vector3(0, 0.21, -length * 0.44))
	var panel := GEO.block(Vector3(0.16, 0.041, 0.23), 0.016)
	for side: float in [-1.0, 1.0]:
		var track_x := (width * 0.5 - 0.09) * side
		GEO.append(tracks, track, Vector3(track_x, 0.151, 0), SIDE)
		GEO.append(wheels, guard, Vector3(track_x, 0.282, 0.02))
		for z: float in [-0.31, -0.102, 0.102, 0.31]:
			var outward := Basis(Vector3.FORWARD, side * PI * 0.5)
			GEO.append(wheels, wheel, Vector3(track_x + side * 0.002, 0.143, z), outward)
			GEO.append(trim, hub, Vector3(track_x + side * 0.087, 0.143, z), outward)
		for z: float in [-0.37, -0.235, 0.235, 0.37]:
			GEO.append(tracks, cleat, Vector3(track_x, 0.291, z))
	GEO.append(trim, panel, Vector3(width * 0.29, roof - 0.004, -length * 0.29),
		Basis(Vector3.RIGHT, 0.29))
	return [armor, tracks.commit(), wheels.commit(), trim.commit()]


static func _build_weapon(style: String) -> Array:
	var width := 0.59 if style != "rocket_launcher" else 0.64
	var armor := GEO.shell([
		Vector4(-0.09, width - 0.08, 0.47, 0.09),
		Vector4(-0.059, width, 0.55, 0.11),
		Vector4(0.132, width - 0.065, 0.48, 0.10),
		Vector4(0.179, width - 0.145, 0.404, 0.085),
		Vector4(0.192, width - 0.18, 0.37, 0.076),
	])
	var dark := SurfaceTool.new()
	var trim := SurfaceTool.new()
	var insert := SurfaceTool.new()
	GEO.append(dark, GEO.axial(0.246, 0.036), Vector3(0, -0.105, 0.026))
	GEO.append(dark, GEO.block(Vector3(0.295, 0.054, 0.248), 0.025), Vector3(0, 0.211, 0.061))
	match style:
		"gatling_gun":
			_tube(dark, 0.125, 0.21, Vector3(0, 0, -0.215))
			for offset: Vector2 in [Vector2(-0.055, 0.035), Vector2(0.055, 0.035), Vector2(0, -0.05)]:
				_tube(dark, 0.034, 0.34, Vector3(offset.x, offset.y, -0.40), 0.021, 12)
			_tube(trim, 0.118, 0.064, Vector3(0, 0, -0.438))
		"rocket_launcher":
			GEO.append(dark, GEO.block(Vector3(0.40, 0.285, 0.38), 0.047), Vector3(0, 0.10, -0.30))
			for x: float in [-0.104, 0.104]:
				for y: float in [0.041, 0.163]:
					_tube(trim, 0.061, 0.082, Vector3(x, y, -0.478), 0.041, 12)
		"railgun", "tesla_cannon":
			var rail := style == "railgun"
			var length := 0.624 if rail else 0.443
			var offset := 0.086 if rail else 0.112
			for side: float in [-1.0, 1.0]:
				GEO.append(dark, GEO.block(Vector3(0.074, 0.102, length), 0.028),
					Vector3(side * offset, 0.023, -0.24 - length * 0.5))
			if rail:
				GEO.append(insert, GEO.block(Vector3(0.051, 0.051, 0.44), 0.016), Vector3(0, 0.03, -0.48))
			else:
				for z: float in [-0.29, -0.37, -0.45]:
					_tube(insert, 0.106, 0.052, Vector3(0, 0.02, z))
		_:
			var muzzle: Vector3 = MUZZLES.get(style, Vector3(0, 0, -0.76))
			var radius := 0.097
			match style:
				"cryo_cannon", "plasma_cannon": radius = 0.125
				"flamethrower": radius = 0.081
			var start := -0.21
			_tube(dark, radius * 1.27, 0.126, Vector3(0, 0, start))
			_tube(dark, radius, start - muzzle.z, Vector3(0, 0, start), radius * 0.68, 24)
			var band := insert if style in ["cryo_cannon", "plasma_cannon"] else trim
			_tube(band, radius * 1.26, 0.09, Vector3(0, 0, -0.37))
			match style:
				"cryo_cannon":
					for z: float in [-0.32, -0.47]:
						GEO.append(dark, GEO.block(Vector3(0.315, 0.115, 0.052), 0.018), Vector3(0, 0.055, z))
				"plasma_cannon":
					GEO.append(insert, GEO.block(Vector3(0.13, 0.09, 0.21), 0.024), Vector3(0, 0.097, -0.32))
				"flamethrower":
					for x: float in [-0.125, 0.125]:
						_tube(trim, 0.059, 0.204, Vector3(x, 0.031, 0.25))
	var colored_insert := style in ["railgun", "tesla_cannon", "cryo_cannon", "plasma_cannon"]
	return [armor, dark.commit(), null if colored_insert else trim.commit(), insert.commit() if colored_insert else null]


static func _tube(surface: SurfaceTool, radius: float, length: float, pos: Vector3,
		bore := 0.0, sides := 16) -> void:
	GEO.append(surface, GEO.axial(radius, length, bore, sides), pos, FORWARD)


static func _reset(parent: Node3D, label: String) -> Node3D:
	var root := parent.get_node_or_null(label) as Node3D
	if root != null:
		root.free()
	root = Node3D.new()
	root.name = label
	parent.add_child(root)
	return root


static func _install(parent: Node3D, label: String, mesh: ArrayMesh, color: Color, roughness: float) -> void:
	if mesh == null:
		return
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	if not _materials.has(color):
		_materials[color] = _material(color, roughness)
	instance.material_override = _materials[color]
	parent.add_child(instance)


static func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = 0.07
	return material
