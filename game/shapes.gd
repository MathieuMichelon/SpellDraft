extends RefCounted

# Géométrie commune aux accessoires, au décor et au personnage.
var materials := {}

func paint(code: String) -> StandardMaterial3D:
	if materials.has(code):
		return materials[code]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(code.trim_prefix("+"))
	m.roughness = 0.84
	if code.begins_with("+"):
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if m.albedo_color.a < 1:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materials[code] = m
	return m

func place(parent: Node3D, mesh: Mesh, p: Vector3, code: String) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.position = p
	if code != "":
		obj.material_override = paint(code)
		if code.begins_with("+"):
			obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(obj)
	return obj

func tube(parent: Node3D, p: Vector3, base: float, top: float, height: float, code: String, sides := 12) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = base
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 0
	return place(parent, mesh, p, code)

func ball(parent: Node3D, p: Vector3, radii: Vector3, code: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 6
	var obj := place(parent, mesh, p, code)
	obj.scale = radii * 2.0
	return obj

func hoop(parent: Node3D, p: Vector3, radius: float, width: float, code: String) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - width * 0.5
	mesh.outer_radius = radius + width * 0.5
	mesh.rings = 80
	mesh.ring_segments = 6
	return place(parent, mesh, p, code)

# Profil décentré, utile pour les pointes des cristaux et le chapeau plié.
func facets(parent: Node3D, profile: Array, colors: Array, sides: int) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in sides:
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / sides)
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i+1) / sides)
		for j in range(profile.size()-1):
			var u: Vector3 = profile[j][0]
			var v: Vector3 = profile[j+1][0]
			var r: float = profile[j][1]
			var s: float = profile[j+1][1]
			st.set_color(Color(colors[(i + j) % colors.size()]))
			for vertex in [u+a*r, v+a*s, v+b*s, u+a*r, v+b*s, u+b*r]:
				st.add_vertex(vertex)
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(mat)
	return place(parent, st.commit(), Vector3.ZERO, "")

func group(parent: Node3D, p: Vector3) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = p
	return node
