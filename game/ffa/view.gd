extends "res://arena.gd"

const Classes = preload("res://ffa/classes.gd")
var fx = preload("res://ffa/spell_fx.gd").new()
var audio = preload("res://ffa/sounds.gd").new()
var preview_since := 0.0
var recorded_victory := false
var previous_roll := false
var previous_y := 0.0
var previous_energy := 0.0
var boundary: Node3D
var outfits := []
const Mage = preload("res://mage.gd")
const COLORS := ["59f7e1","ff8064","ffcb59","b899ff","88bdff"]
var terrain
var bodies := []
var monsters := []
var deposits := []
var pillars := []
var bubbles := []
var preview: Node3D
var follow := 0
var overview := false
var camera_snap := true

static func xyz(v: Vector2, height := 0.0) -> Vector3:
	return Vector3(v.x,height,v.y)

func build(map) -> void:
	terrain = map
	add_child(audio)
	fx.audio = audio
	add_child(fx)
	rng.seed = 713
	light_cavern()
	carve_floor(false)
	paving()
	for p in map.covers:
		var col = art.group(self,xyz(p))
		pillars.append(col)
		art.tube(col,Vector3.UP*1.72,2.2,2.07,3.44,"384664",10)
		for y in [0.2,2.9,3.43]:
			art.tube(col,Vector3.UP*y,2.22,2.21,0.12,"d0a765",10)
		art.tube(col,Vector3.UP*3.49,1.96,1.96,0.04,"394675",10)
		art.hoop(col,Vector3.UP*3.53,1.56,0.074,"+92eae9")
		art.facets(col,[[Vector3.UP*3.5,0.62],[Vector3.UP*3.8,0.45],[Vector3.UP*4.25,0.001]],IRIS,6)
	for i in 5:
		var start := xyz(map.spawns[i])
		art.hoop(self,start,2.15,0.082,"c79858")
		art.hoop(self,start,1.98,0.036,"+"+COLORS[i])
		var mage := Mage.new()
		mage.collision_mask = 1
		mage.collision_layer = 0
		mage.floor_snap_length = 0.15
		var collider := CollisionShape3D.new()
		var shape := CapsuleShape3D.new()
		shape.radius = 0.38
		shape.height = 1.76
		collider.shape = shape
		collider.position.y = 0.88
		mage.add_child(collider)
		add_child(mage)
		mage.set_physics_process(false)
		mage.set_process_unhandled_input(false)
		mage.terrain = map
		mage.visible = i==0
		mage.marker.get_child(1).material_override = art.paint("+"+COLORS[i])
		if i>0:
			# Les bordures de la cape et du chapeau reprennent la couleur du plan.
			for obj in mage.torso.find_children("*","MeshInstance3D",true,false):
				if obj.material_override in [mage.art.paint("e7ac49"),mage.art.paint("f0ac48"),mage.art.paint("f45c31")]:
					obj.material_override = art.paint("+"+COLORS[i])
		var bubble = art.ball(mage,Vector3.UP*1.1,Vector3.ONE*1.31,"+74f1ff58")
		bubble.visible = false
		bubbles.append(bubble)
		bodies.append(mage)
		outfits.append(-1)
	for i in 11:
		var loc := xyz(map.ore[i])
		var pile = art.group(self,loc)
		deposits.append(pile)
		var gold := i==10
		art.hoop(pile,Vector3.UP*0.06,1.15,0.05,"+ffde7f" if gold else "+64fafa")
		for n in 5:
			var h = 1.7 if n==0 else rng.randf_range(0.6,1.25)
			var crystal = art.facets(pile,[[Vector3.ZERO,0.27],[Vector3.UP*h*0.62,0.31],[Vector3.UP*h,0.002]],["ffc94f","fff6b8","f39536"] if gold else AZUR,5)
			crystal.position = polar(n*TAU/5,0.0 if n==0 else 0.43,0.0)
			crystal.rotation = Vector3(0,-n*TAU/5,-0.09 if n==0 else -0.5)
		pile.visible = false
	for i in 30:
		var m = art.group(self,Vector3.ZERO)
		monsters.append(m)
		art.tube(m,Vector3.UP*0.03,0.48,0.48,0.025,"+151b3677",10)
		var head = art.group(m,Vector3.UP*0.56)
		art.ball(head,Vector3.ZERO,Vector3(0.45,0.41,0.39),"693353")
		for side in [-1,1]:
			art.ball(head,Vector3(0.16*side,0.04,0.36),Vector3(0.085,0.064,0.05),"+ffb43e")
			art.tube(head,Vector3(0.26*side,0.36,0),0.17,0.001,0.54,"ff623f",5).rotation.z = -side*0.38
			art.ball(head,Vector3(0.44*side,-0.09,0),Vector3.ONE*0.15,"cc5652")
		m.visible = false
	preview = art.group(self,Vector3.ZERO)
	for i in 9:
		var anchor = art.group(preview,Vector3(-3+i*0.93,0.0,-2.8-rng.randf()*1.7))
		var h = rng.randf_range(1.7,4.4)
		art.tube(anchor,Vector3.UP*(h*0.22),0.94,0.85,h*0.44,"323456",6)
		art.facets(anchor,[[Vector3.UP*h*0.36,0.54],[Vector3.UP*h*0.8,0.65],[Vector3.UP*h*1.3,0.01]],IRIS if i%2 else AZUR,5).rotation.z = rng.randf_range(-0.4,0.4)
	for i in 80:
		var dot = art.ball(preview,Vector3(rng.randf_range(-3,4),rng.randf_range(0.1,4.0),rng.randf_range(-3,1)),Vector3.ONE*rng.randf_range(0.008,0.027),"+fff4ac")
		motes.append(dot)
	build_storm()
	menu_view()

func paving() -> void:
	art.tube(self,Vector3.DOWN*0.34,48,48,0.48,"222c46",5).rotation.y = PI
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var a: Vector2 = terrain.vertices[i]
		var b: Vector2 = terrain.vertices[(i+1)%5]
		var n: Vector2 = terrain.normals[i]
		for row in range(4,24):
			var count = row if row%2==0 else row+1
			var inner = (row+0.009)/24.0
			var outer = (row+0.991)/24.0
			for j in count:
				var u = a.lerp(b,(j+0.007)/count)
				var v = a.lerp(b,(j+0.993)/count)
				var base := Color("425678")
				if row in [6,14,21,23]: base = Color("334565")
				st.set_color(base.darkened(rng.randf_range(0,0.11)))
				for corner in [u*inner,u*outer,v*outer,u*inner,v*outer,v*inner]:
					st.add_vertex(xyz(corner,-0.012))
		for scale_factor in [0.25,0.625,0.875,0.96,1.0]:
			var width = 0.065 if scale_factor<1 else 0.15
			st.set_color(Color("c19057") if scale_factor<1 else Color("69f8ed"))
			var u = a*scale_factor
			var v = b*scale_factor
			for corner in [u-n*width,u,v,u-n*width,v,v-n*width]:
				st.add_vertex(xyz(corner,0.005))
		for j in 35:
			var at := a.lerp(b,j/35.0)
			var height := rng.randf_range(0.1,1.1)
			var outside = xyz(at+n*1.36)
			art.tube(self,outside+Vector3.UP*(height-3),1.6,1.34,6,STONE[j%4],6)
			if j%3==0:
				cluster(outside+Vector3.UP*height,rng.randf_range(1.1,3.6),j%2==0)
			if j%7==3:
				var beacon = xyz(at+n*0.25)
				art.tube(self,beacon+Vector3.UP*0.59,0.55,0.44,1.2,"303653",8)
				art.tube(self,beacon+Vector3.UP*1.24,0.52,0.52,0.16,"d89f51",8)
				flames.append(art.tube(self,beacon+Vector3.UP*1.66,0.32,0,0.8,"+ffb445",7))
				point(beacon+Vector3.UP*1.6,"ff9c40",2,4.5)
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	st.set_material(mat)
	art.place(self,st.commit(),Vector3.ZERO,"")

func build_storm() -> void:
	boundary = art.group(self,Vector3.ZERO)
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 3.0
	mesh.cap_top = false
	mesh.cap_bottom = false
	mesh.radial_segments = 200
	var wall = art.place(boundary,mesh,Vector3.UP*1.5,"")
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader := Shader.new()
	shader.code = """shader_type spatial;
	render_mode unshaded, cull_disabled, depth_draw_never;
	void fragment(){
		float glow = pow(UV.y, 3.0);
		float stripe = pow(max(0.0,cos(UV.y*26.0 + TIME*3.0 + sin(UV.x*125.66)*0.7)), 12.0);
		ALBEDO = mix(vec3(0.87,0.07,0.23),vec3(1.,0.64,0.24),glow);
		ALPHA = glow * 0.62 + stripe*UV.y*0.41;
	}"""
	var material := ShaderMaterial.new()
	material.shader = shader
	wall.material_override = material
	boundary.visible = false

func dress(i: int, role: int) -> void:
	if outfits[i]==role: return
	outfits[i] = role
	if i==0: preview_since = elapsed
	var mage = bodies[i]
	var tint = Classes.LIST[role].color
	var hat = mage.torso.get_node("Chapeau")
	hat.visible = role==0 or role==4
	mage.staff.visible = role==0
	hat.scale = Vector3.ONE*(0.78 if role==4 else 1.0)
	for arm in mage.arms:
		var old = arm.get_node_or_null("Arme")
		if old:
			arm.remove_child(old)
			old.queue_free()
	var weapon = art.group(mage.arms[0],Vector3(-0.11,-0.22,0.24))
	weapon.name = "Arme"
	var suit = mage.torso.get_node_or_null("Tenue")
	if suit:
		mage.torso.remove_child(suit)
		suit.queue_free()
	suit = art.group(mage.torso,Vector3.ZERO)
	suit.name = "Tenue"
	var coat = ["4936ae","a33638","402060","295080","246a50"][role]
	art.tube(suit,Vector3.UP*0.69,0.455,0.285,0.723,coat)
	if role==0: return
	art.tube(suit,Vector3.UP*1.04,0.46,0.445,0.145,tint)
	if role==4:
		var bow = art.group(weapon,Vector3.ZERO)
		for signum in [-1,1]:
			var bow_arm = art.tube(bow,Vector3(0.115,signum*0.32,0),0.045,0.035,0.72,"c07e3c",7)
			bow_arm.rotation.z = -signum*0.35
		art.tube(bow,Vector3(0.24,0,0),0.009,0.009,1.31,"+"+tint)
		art.ball(suit,Vector3(0.21,1.8,0.27),Vector3(0.075,0.26,0.075),tint).rotation.z = -0.55
	elif role==2:
		art.ball(suit,Vector3(0,1.38,-0.085),Vector3(0.45,0.52,0.412),coat)
		art.tube(suit,Vector3.UP*1.14,0.435,0.42,0.16,"312044")
		art.tube(suit,Vector3.UP*1.53,0.442,0.385,0.08,tint)
		for side in [-1,1]:
			var blade = weapon if side<0 else art.group(mage.arms[1],Vector3(0.11,-0.22,0.24))
			blade.name = "Arme"
			art.tube(blade,Vector3(side*0.07,0.16,0.02),0.1,0,0.86,"+"+tint,4).rotation.z = -side*0.55
	else:
		art.ball(suit,Vector3.UP*1.48,Vector3(0.43,0.37,0.4),coat)
		art.tube(suit,Vector3.UP*1.4,0.45,0.44,0.095,"ffc95a")
		for side in [-1,1]:
			art.ball(suit,Vector3(side*0.435,0.96,0),Vector3(0.23,0.18,0.245),coat)
			art.tube(suit,Vector3(side*0.43,0.92,0),0.232,0.233,0.064,"eba955",8)
			art.tube(suit,Vector3(side*0.4,1.69,0),0.134,0,0.46,tint,6).rotation.z = -side*0.62
		if role==3:
			for ring in [[0.452,0.30,"e2a249"],[0.39,0.37,coat],[0.20,0.428,tint]]:
				art.tube(weapon,Vector3(0.11,0.04,ring[1]-0.24),ring[0],ring[0],0.09,ring[2],8).rotation.x = PI/2
		else:
			var sword = art.group(weapon,Vector3.ZERO)
			sword.rotation.z = 0.4
			art.tube(sword,Vector3.UP*0.13,0.23,0.205,0.09,"ffad4c",7)
			art.facets(sword,[[Vector3.UP*0.16,0.102],[Vector3.UP*0.98,0.113],[Vector3.UP*1.22,0.001]],["ffa85c","fff0bb","ff8253"],4)

func menu_view() -> void:
	fx.reset()
	$Camera.h_offset = 0.0
	$Camera.v_offset = 0.0
	recorded_victory = false
	boundary.visible = false
	preview.visible = true
	for item in bodies+monsters+deposits+bubbles: item.visible = false
	for col in pillars: col.visible = true
	bodies[0].visible = true
	bodies[0].reset()
	bodies[0].pivot.rotation.y = -0.22
	bodies[0].animate_body(0,0)
	$Camera.position = Vector3(-1.68,3.8,6.6)
	$Camera.look_at(Vector3(-1.68,1.15,0))
	$Camera.fov = 34
	overview = false
	camera_snap = true

func render_world(state: Dictionary, delta: float, remote: bool) -> void:
	elapsed += delta
	for i in flames.size(): flames[i].scale.y = 1+0.17*sin(elapsed*13+i)
	if state.is_empty():
		for i in motes.size(): motes[i].position.y += delta*sin(elapsed*1.4+i)*0.45
		if outfits[0]>=0: bodies[0].pose(outfits[0],elapsed,fmod(elapsed-preview_since,5.5),12.0,2.0,false)
		bodies[0].torso.position.y = -0.86+sin(elapsed*2.7)*0.045
		bodies[0].pivot.rotation.y = -0.36+0.13*sin(elapsed*1.7)
		return
	preview.visible = false
	fx.paint(state,state.players[follow].pos,self.slot,overview,delta)
	var local = state.players[self.slot]
	if local.roll>0 and not previous_roll: audio.play_cue("roll")
	if local.y>0.08 and previous_y<=0.08: audio.play_cue("jump",-4.0)
	if local.energy>=100 and previous_energy<100: audio.play_cue("ready")
	previous_energy = local.energy
	previous_y = local.y
	previous_roll = local.roll>0
	if not state.winners.is_empty() and not recorded_victory:
		audio.play_cue("victory" if self.slot in state.winners else "fall")
		recorded_victory = true
	boundary.visible = state.time>=state.zone_start and not state.intermission
	boundary.scale = Vector3(state.zone,1,state.zone)
	for i in 5:
		var mage = bodies[i]
		var p = state.players[i]
		dress(i,p.class_id)
		mage.visible = not p.dead
		bubbles[i].visible = p.ambush>state.time and not p.dead
		if remote and not p.dead:
			var to := xyz(p.pos,p.y)
			var difference: float = mage.position.distance_to(to)
			mage.position = to if difference>3 else mage.position.lerp(to,1-exp(-27*delta))
			mage.facing = xyz(p.face)
			mage.roll_left = p.roll
			mage.time += delta
			mage.animate_body(delta,minf(6.35,difference*17))
		if not p.dead: mage.pose(p.class_id,state.time,state.time-p.strike,state.time-p.ult_time,state.time-fx.last_hit[i],p.progress>0)
	for i in deposits.size():
		deposits[i].visible = i<state.ores.size() and state.ores[i]<=0
	for i in monsters.size():
		var m = monsters[i]
		m.visible = i<state.mobs.size() and state.mobs[i][1]>0
		if not m.visible: continue
		var loc = xyz(state.mobs[i][0])
		var shift = loc-m.position
		if shift.length()>0.03: m.rotation.y = atan2(shift.x,shift.z)
		m.position = loc if shift.length()>2 else m.position.lerp(loc,1-exp(-30*delta))
		var head = m.get_child(1)
		var wind = clampf((state.mobs[i][2]-state.time)/0.45,0,1)
		var hit = maxf(0,1-(state.time-fx.last_hit[5+i])/0.25)
		head.position.y = 0.54+absf(sin(elapsed*6+i))*0.16+hit*0.24
		head.rotation.z = sin(elapsed*6+i)*0.14+hit*0.44
		head.scale = Vector3(1+wind*0.23,1-wind*0.38-hit*0.23,1+wind*0.23)
	var focus = xyz(state.players[follow].pos)
	var target = Vector3(0,178,13) if overview else CAM+focus
	$Camera.h_offset = fx.punch*sin(elapsed*81) if not overview and not fx.gentle else 0
	$Camera.v_offset = fx.punch*cos(elapsed*68) if not overview and not fx.gentle else 0
	$Camera.fov = 36
	$Camera.position = target if camera_snap else $Camera.position.lerp(target,1-exp(-8*delta))
	$Camera.look_at($Camera.position-(target if overview else CAM))
	camera_snap = false
	for col in pillars:
		var rel = col.position-focus
		var occluded = not overview and absf(rel.x)<2.7 and rel.z>0 and rel.z<5.7
		col.scale.y = lerpf(col.scale.y,0.15 if occluded else 1.0,1.0-exp(-15*delta))
