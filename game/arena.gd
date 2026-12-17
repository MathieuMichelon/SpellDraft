extends Node3D

const Shapes = preload("res://shapes.gd")
const AZUR := ["26b9cf", "3dddda", "7affed", "3494cc", "6be9fa"]
const IRIS := ["9961e5", "6776dd", "ab92ff", "5853b1", "d3b6ff"]
const STONE := ["303853", "394364", "424e72", "343c5e"]
const CAM := Vector3(0, 15.8, 15.6)
var art := Shapes.new()
var rng := RandomNumberGenerator.new()
var motes: Array[Node3D] = []
var flames: Array[Node3D] = []
var elapsed := 0.0

func _ready() -> void:
	rng.seed = 713
	light_cavern()
	carve_floor()
	build_cliffs()
	$Camera.position = CAM
	$Camera.look_at(Vector3.ZERO)

func light_cavern() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("101431")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("93afff")
	env.ambient_light_energy = 0.46
	env.fog_enabled = true
	env.fog_light_color = Color("252555")
	env.fog_density = 0.0
	env.fog_height = -7.0
	env.fog_height_density = 0.18
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -38, 0)
	sun.light_energy = 0.84
	sun.light_color = Color("ffdfc9")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42
	sun.shadow_opacity = 0.68
	add_child(sun)

func point(p: Vector3, color: String, power: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.position = p
	light.light_color = Color(color)
	light.light_energy = power
	light.omni_range = reach
	light.omni_attenuation = 0.72
	add_child(light)

func polar(angle: float, radius: float, height: float) -> Vector3:
	return Vector3(cos(angle)*radius, height, sin(angle)*radius)

func diamond(st: SurfaceTool, angle: float, radius: float, length: float, width: float, color: String, y: float) -> void:
	var p := polar(angle, radius, y)
	var a := polar(angle, length, 0)
	var b := polar(angle + PI/2, width, 0)
	st.set_color(Color(color))
	for v in [p-a,p-b,p+a,p-a,p+a,p+b]:
		st.add_vertex(v)

func carve_floor(beacons := true) -> void:
	art.tube(self, Vector3.DOWN*1.04, 9.5, 10.1, 2.0, "242d47", 96)
	art.tube(self, Vector3.DOWN*0.52, 10.14, 10.14, 0.12, "b78a54", 96)
	# Dalles annulaires jointes en un seul maillage.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edges := [0.0, 2.15, 2.48, 3.95, 5.42, 6.89, 8.36, 8.85, 9.45, 10.0]
	var counts := [1, 16, 16, 24, 32, 32, 48, 48, 48]
	for row in counts.size():
		var count: int = counts[row]
		var inner: float = edges[row] + 0.014 if row > 0 else 0
		var outer: float = edges[row+1] - 0.014
		var pieces := maxi(2, 96 / count)
		for tile in count:
			var start := TAU*(tile+0.5*(row%2))/count
			var gap := 0.014 / outer if count > 1 else 0.0
			var color := Color("506583")
			if row in [1, 6]: color = Color("394e6d")
			if row in [0, 8]: color = Color("506581")
			st.set_color(color.darkened(rng.randf_range(0,0.11)))
			for part in pieces:
				var a := start + gap + (TAU/count - 2*gap)*part/pieces
				var b := start + gap + (TAU/count - 2*gap)*(part+1)/pieces
				for v in [polar(a,inner,0),polar(a,outer,0),polar(b,outer,0),polar(a,inner,0),polar(b,outer,0),polar(b,inner,0)]:
					st.add_vertex(v)
	for i in 16:
		var angle := TAU * i / 16
		diamond(st,angle,2.32,0.12,0.07,"ffe297",0.012)
		diamond(st,angle,8.6,0.19,0.35,"ebbd70",0.012)
		diamond(st,angle,8.6,0.095,0.2,"30415f",0.016)
		diamond(st,angle,7.88,0.36 if i%2==0 else 0.21,0.085,"e6bf78",0.012)
		if i%2 == 0:
			diamond(st,angle,1.05,0.98 if i%4==0 else 0.67,0.26,"ddb978",0.012)
			diamond(st,angle,1.05,0.75 if i%4==0 else 0.48,0.16,"395677",0.016)
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	st.set_material(mat)
	art.place(self, st.commit(), Vector3.ZERO, "")
	for radius in [1.32,2.13,2.5,8.36,8.86,9.5]:
		art.hoop(self,Vector3.ZERO,radius,0.049,"dcaf65")
	for radius in [0.62,9.69]:
		art.hoop(self,Vector3.ZERO,radius,0.07,"+83f6ed")
	if not beacons: return
	# Seize balises délimitent la zone praticable.
	for i in 16:
		var a := TAU * i / 16
		var p := polar(a,9.98,0)
		var tall := i%2 == 1
		var h := 0.86 if tall else 0.29
		art.tube(self,p+Vector3.UP*h/2,0.46,0.36,h,"333852",8)
		art.tube(self,p+Vector3.UP*h,0.42,0.42,0.1,"d4a257",8)
		if tall:
			var flame := art.group(self,p+Vector3.UP*(h+0.12))
			art.tube(flame,Vector3.UP*0.15,0.23,0.12,0.4,"+ff993e",7)
			art.tube(flame,Vector3.UP*0.47,0.14,0.0,0.39,"+ffe3a3",7)
			flames.append(flame)
			point(p+Vector3.UP*1.25,"ff8537",2.4,4.4)

func build_cliffs() -> void:
	for i in 76:
		var a := TAU*i/76
		var dist := rng.randf_range(11.4,12.9)
		var p := polar(a,dist,rng.randf_range(-1.9,0.12))
		var radius := minf(dist-9.97,rng.randf_range(0.9,2.0))
		art.tube(self,p-Vector3.UP*4,radius*0.7,radius,8,STONE[i%4],6)
		if i%3 == 0:
			var height := rng.randf_range(1.7,4.2) if p.z < 5 else rng.randf_range(1.0,2.1)
			cluster(p, height, i%2 == 0)
		var outer := polar(a,rng.randf_range(15.7,21),rng.randf_range(-7,1.8))
		art.tube(self,outer-Vector3.UP*5,1.4,2.0,10,"262944",6)
	for i in 75:
		var p := polar(rng.randf()*TAU,rng.randf_range(5.5,14),rng.randf_range(0.15,3.4))
		var dot := art.ball(self,p,Vector3.ONE*rng.randf_range(0.014,0.04),"+ffdc91" if i%2 else "+98fafa")
		motes.append(dot)

func cluster(p: Vector3, size: float, blue: bool) -> void:
	for j in 5:
		var h := size * (1.0 if j==0 else rng.randf_range(0.31,0.78))
		var r := h * 0.19
		var shard := art.facets(self,[[Vector3.ZERO,r*0.74],[Vector3.UP*h*0.72,r],[Vector3.UP*h,0.001]],AZUR if blue else IRIS,5)
		var a := TAU * j / 5
		shard.position = p + polar(a,0.0 if j==0 else size*0.16,-0.1)
		shard.rotation = Vector3(0,-a,-0.12 if j==0 else -rng.randf_range(0.28,0.78))
	if size>2.2:
		point(p+Vector3.UP*size*0.65,"38f9ff" if blue else "ab78ff",1.3,4.6)

func _process(delta: float) -> void:
	elapsed += delta
	var target: Vector3 = $Mage.position * Vector3(0.63,0,0.76)
	$Camera.position = $Camera.position.lerp(CAM + target,1.0-exp(-6*delta))
	for i in flames.size():
		flames[i].scale.y = 1.0 + 0.16*sin(elapsed*13+i) + 0.08*cos(elapsed*21+i)
	for i in motes.size():
		motes[i].position.y += delta*sin(elapsed*1.4+i)*0.45
		motes[i].visible = sin(i+elapsed*2.0)>-0.65
