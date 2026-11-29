extends RefCounted

## Builds smooth bevel profiles. Each row is height, full width, full depth,
## and corner radius. An open-ended profile can turn inward to make a recess.

static func shell(rows: Array[Vector4], caps := true, sides := 0) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	for row in rows:
		var ring := PackedVector3Array()
		if sides > 0:
			for step in range(sides):
				var angle := TAU * float(step) / sides
				ring.append(Vector3(cos(angle) * row.y * 0.5, row.x, sin(angle) * row.z * 0.5))
		else:
			var half_size := Vector2(row.y, row.z) * 0.5
			for corner in range(4):
				var angle := corner * PI * 0.5
				var diagonal := Vector2.from_angle(angle + PI * 0.25).sign()
				var center := diagonal * (half_size - Vector2.ONE * row.w)
				for step in range(4):
					var edge := center + Vector2.from_angle(angle + step * PI / 6.0) * row.w
					ring.append(Vector3(edge.x, row.x, edge.y))
		rings.append(ring)
	var count := rings[0].size()
	for i in range(1, rings.size()):
		var lower := rings[i - 1]
		var upper := rings[i]
		for j in range(count):
			var k := (j + 1) % count
			for vertex: Vector3 in [lower[j], lower[k], upper[j], upper[j], lower[k], upper[k]]:
				surface.add_vertex(vertex)
	if caps:
		surface.set_smooth_group(-1)
		for j in range(1, count - 1):
			for vertex: Vector3 in [rings[0][0], rings[0][j + 1], rings[0][j],
					rings[-1][0], rings[-1][j], rings[-1][j + 1]]:
				surface.add_vertex(vertex)
	surface.index()
	surface.generate_normals()
	return surface.commit()


static func block(size: Vector3, bevel: float) -> ArrayMesh:
	return shell([
		Vector4(-size.y * 0.5, size.x - bevel, size.z - bevel, bevel),
		Vector4(-size.y * 0.5 + bevel, size.x, size.z, bevel),
		Vector4(size.y * 0.5 - bevel, size.x, size.z, bevel),
		Vector4(size.y * 0.5, size.x - bevel, size.z - bevel, bevel),
	])


static func axial(radius: float, length: float, bore := 0.0, sides := 16) -> ArrayMesh:
	var lip := minf(radius * 0.18, length * 0.22)
	var diameter := radius * 2.0
	var rows: Array[Vector4] = [
		Vector4(0, diameter - lip, diameter - lip, 0),
		Vector4(lip, diameter, diameter, 0),
		Vector4(length - lip, diameter, diameter, 0),
		Vector4(length, diameter - lip, diameter - lip, 0),
	]
	if bore > 0.0:
		rows.append(Vector4(length, bore * 2.0, bore * 2.0, 0))
		rows.append(Vector4(length - minf(length * 0.8, radius * 1.7), bore * 1.9, bore * 1.9, 0))
	return shell(rows, true, sides)


static func append(surface: SurfaceTool, mesh: Mesh, pos: Vector3, basis := Basis.IDENTITY) -> void:
	surface.append_from(mesh, 0, Transform3D(basis, pos))
