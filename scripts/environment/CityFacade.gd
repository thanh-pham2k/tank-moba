extends RefCounted

# The lower barricade owns the hitbox. The broken upper storey is silhouette
# detail above the shot plane. Each variant has one mesh surface.
static func build_variants() -> Array[ArrayMesh]:
	var meshes: Array[ArrayMesh] = []
	for style in range(4):
		meshes.append(_build_mesh(style))
	return meshes


static func _build_mesh(style: int) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var unit := BoxMesh.new().surface_get_arrays(0)
	var concrete := Color(0.40, 0.42, 0.41)
	var plaster := Color(0.58, 0.57, 0.51)
	var brick := Color(0.47, 0.25, 0.17)
	var inset := Color(0.16, 0.17, 0.16)
	_block(surface, unit, Vector3(0, 0.37, 0), Vector3(1, 0.74, 1), concrete)
	_block(surface, unit, Vector3(0, 0.44, 0.489), Vector3(0.94, 0.25, 0.03), brick)
	_block(surface, unit, Vector3(0, 0.44, -0.489), Vector3(0.94, 0.25, 0.03), brick)
	if style == 0:
		_block(surface, unit, Vector3(-0.18, 0.81, -0.09), Vector3(0.58, 0.14, 0.59), plaster)
		_block(surface, unit, Vector3(0.23, 0.85, 0.19), Vector3(0.23, 0.22, 0.34), brick)
	else:
		var storey := 1.18 + style * 0.24
		_block(surface, unit, Vector3(0, (storey + 0.74) * 0.5, 0), Vector3(0.84, storey - 0.74, 0.80), plaster)
		for side: float in [-1.0, 1.0]:
			_block(surface, unit, Vector3(0.02, 0.96, side * 0.404), Vector3(0.48, 0.26, 0.018), inset)
			_block(surface, unit, Vector3(-0.22, storey + 0.07, side * 0.29), Vector3(0.35, 0.14, 0.18), concrete)
		_block(surface, unit, Vector3(0.30, storey + 0.10, -0.17), Vector3(0.18, 0.20, 0.37), brick)
	surface.index()
	return surface.commit()


static func _block(surface: SurfaceTool, unit: Array, center: Vector3, size: Vector3, tint: Color) -> void:
	var positions: PackedVector3Array = unit[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = unit[Mesh.ARRAY_NORMAL]
	for index: int in unit[Mesh.ARRAY_INDEX]:
		surface.set_color(tint)
		surface.set_normal(normals[index])
		surface.add_vertex(center + positions[index] * size)
