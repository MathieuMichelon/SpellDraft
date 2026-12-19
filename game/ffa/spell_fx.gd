extends Node3D

# Les effets partagent deux surfaces dynamiques, sans créer de nœud par étincelle.
const Classes = preload("res://ffa/classes.gd")
const WHITE = Color("fffddd")
const GOLD = Color("ffbe4a")
const ICE = Color("70dcff")
const VIOLET = Color("bb85ff")
const FIRE = Color("ff703a")
const MINT = Color("47ffd8")
const EYE := Vector3(0,0.71,0.70)
var solid := ImmediateMesh.new()
var glow := ImmediateMesh.new()
var inked := false
var lit := false
var t := 0.0
var eye := Vector2.ZERO
var reach := 22.0
var mine := 0
var compact := false
var clock := -1.0
var last_round := -1
var punch := 0.0
var gentle := false
var flicker := 0.0
var nearby_light := OmniLight3D.new()
var last_hit := []
var last_hp := []
var dead_at := {}
var audio

func _ready() -> void:
	for mesh in [solid,glow]:
		var surface := MeshInstance3D.new()
		surface.mesh = mesh
		surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		if mesh==glow: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.render_priority = 3 if mesh==glow else 2
		surface.material_override = m
		add_child(surface)
	add_child(nearby_light)
	nearby_light.omni_range = 6.5
	nearby_light.light_energy = 0.0
	reset()

func reset() -> void:
	solid.clear_surfaces()
	glow.clear_surfaces()
	punch = 0
	flicker = 0
	nearby_light.light_energy = 0
	clock = -1.0
	last_round = -1
	last_hit.resize(35)
	last_hit.fill(-5.0)
	last_hp.resize(35)
	last_hp.fill(0.0)
	dead_at.clear()

func at(v: Vector2, height := 0.08) -> Vector3:
	return Vector3(v.x,height,v.y)

func radial(angle, r, y := 0.0) -> Vector3:
	return Vector3(cos(angle)*r,y,sin(angle)*r)

func tri(a: Vector3,b: Vector3,c: Vector3,col: Color) -> void:
	if not inked:
		solid.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		inked = true
	solid.surface_set_color(col)
	solid.surface_add_vertex(a)
	solid.surface_add_vertex(b)
	solid.surface_add_vertex(c)

func quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,col: Color) -> void:
	tri(a,b,c,col)
	tri(a,c,d,col)

func line(a: Vector3,b: Vector3,width: float,col: Color) -> void:
	var side = (b-a).cross(EYE).normalized()*width*0.5
	quad(a-side,b-side,b+side,a+side,col)

func arc(o: Vector3,r: float,width: float,col: Color,start := 0.0,sweep := TAU,tilt := 0.0) -> void:
	var n = maxi(4,ceili(9*absf(sweep)))
	var dir := radial(start,1).rotated(Vector3.RIGHT,tilt)
	for i in range(1,n+1):
		var next = radial(start+i*sweep/n,1).rotated(Vector3.RIGHT,tilt)
		quad(o+dir*r,o+dir*(r+width),o+next*(r+width),o+next*r,col)
		dir = next

func gem(o: Vector3,r: float,h: float,col: Color,angle: float) -> void:
	for i in 5:
		var a = o+radial(angle+i*TAU/5,r)
		var b = o+radial(angle+(i+1)*TAU/5,r)
		tri(a,b,o+Vector3.UP*h,col.lightened(0.42) if i%2 else col)
		tri(a,b,o-Vector3.UP*h*0.72,col.darkened(0.25))

func star(o: Vector3,r: float,col: Color) -> void:
	var side = Vector3.RIGHT*r
	var up = Vector3(0,0.7,-0.7)*r
	for s in [-1,1]:
		tri(o-side*0.14,o+side*0.14,o+up*s,col)
		tri(o-up*0.13,o+up*0.13,o+side*s,col)

func halo(o: Vector3,r: float,col: Color,strength: float) -> void:
	if not lit:
		glow.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		lit = true
	if gentle: strength *= 0.22
	var prev = Vector3.RIGHT*r
	for i in range(1,17):
		var a = TAU*i/16
		var next = Vector3(cos(a),0.7*sin(a),-0.7*sin(a))*r
		glow.surface_set_color(Color(col,strength))
		glow.surface_add_vertex(o)
		glow.surface_set_color(Color(col,0))
		glow.surface_add_vertex(o+prev)
		glow.surface_add_vertex(o+next)
		prev = next

func bolt(a: Vector3,b: Vector3,col: Color,width: float) -> void:
	var start = a
	var side = (b-a).cross(EYE).normalized()
	for i in range(1,11):
		var dst = a.lerp(b,0.1*i)+side*(sin(i*25.8+floor(t*24)*4.3)*sin(PI*i*0.1)*0.43)
		line(start,dst,width*3.4,Color(col,0.41))
		line(start,dst,width,WHITE)
		start = dst

func seal(o: Vector3,r: float,col: Color,ratio: float) -> void:
	arc(o,r,0.046,col)
	arc(o,r*0.9,0.08,WHITE,-PI/2,TAU*ratio)
	arc(o,0,r,Color(col,0.13))
	for i in 6:
		var a = i*PI/3+t*0.72
		var u = radial(a,1)
		var v = radial(a+PI/2,0.125)
		quad(o+u*r*0.69,o+u*r-v,o+u*(r+0.19),o+u*r+v,col)
		arc(o,r+0.095,0.026,col,a+0.16,0.64)

func burst(o: Vector3,age: float,col: Color,r: float,n: int) -> void:
	var fraction = 1.0-age
	if fraction<=0: return
	for i in n:
		var a = i*2.4+o.x
		var d = radial(a,1.0)
		var speed = r*(0.6+(i%7)*0.085)
		var pos = o+d*(1-fraction*fraction)*speed
		pos.y += maxf(0,(0.48+i%4*0.24)*r*age*3.0-2.9*r*age*age)
		if i%4==0: gem(pos,fraction*0.105,fraction*0.18,col,t*8)
		elif i%4==1: star(pos,fraction*0.23,WHITE)
		else: line(pos,pos+d*fraction*0.35,0.067*fraction,col)

func slash(o: Vector3,angle: float,radius: float,sweep: float,age: float,col: Color) -> void:
	var power = sin(PI*age)
	var span = minf(1,age*2.7)*sweep
	var start = angle-sweep/2+age*(sweep-span)
	for i in 24:
		var f = i/24.0
		var a = start+span*f
		var d = radial(a,1,cos(a)*0.14)
		var b = radial(a+span/24,1,cos(a+span/24)*0.14)
		var r = radius*(0.76+0.27*power)
		var w = (0.03+0.3*sin(PI*f))*power
		quad(o+d*r,o+b*r,o+b*r*(1-w),o+d*r*(1-w),Color(col,0.35+0.62*f))
		quad(o+d*r,o+b*r,o+b*(r+0.081),o+d*(r+0.081),Color(WHITE,power))
		if i%3==0: star(o+d*r,0.15*power,WHITE)

func field(h: Array) -> void:
	var id = h[1]
	var o = at(h[2])
	var v = at(h[3],0)
	var u = v.cross(Vector3.UP)
	var r = h[4]
	var ratio = h[5]
	var extra = h[8]
	var c = Color({"onde":"29f8cf","poing":"ffa149","roche":"ff8543","egide":"67d9ff","aiguille":"d782ff","mine":"b089ff","aura":"ffbc42","disque":"bcff60","nova":"78d3ff","wave":"65e7ff","foudre":"abafff"}.get(id,"7effff"))
	if id=="onde" and get_parent().state.players[h[0]].class_id==1: c = FIRE
	if extra and id!="aiguille": c = c.lerp(GOLD,0.3)
	var tell = c if h[0]==mine else Color("ff5249")
	match id:
		"onde":
			var count = maxi(7,int(6*r))
			for j in count:
				var x = 2.0*j/(count-1)-1
				var p = o+u*x*r-v*x*x*0.2
				var height = 0.65+0.17*sin(t*24+j*3)
				var tip = p+Vector3.UP*height+v*0.15
				tri(p+u*0.21,p-u*0.21,tip,c)
				tri(p+u*0.06,p-u*0.16,tip,WHITE)
				tri(p+u*0.2,p-u*0.2,p-v*(1.15+height),Color(c,0.43))
				halo(p,0.85,c,0.24)
			line(o-u*r,o+u*r,0.09,tell)
		"disque":
			o.y = 1.1
			var spin = t*15
			halo(o,r*2.5,c,0.51)
			arc(o,r*0.85,0.085,WHITE,0,TAU,0.24)
			for k in 4:
				var a = spin+PI*k/2
				tri(o+radial(a,r*0.54),o+radial(a+1.6,r*0.76),o+radial(a+1.3,r*1.52),c)
			gem(o,r*0.6,r*0.7,tell,spin)
			tri(o+u*r,o-u*r,o-v*1.94,Color(c,0.47))
			line(o-v*1.72,o,0.06,WHITE)
		"aiguille":
			o.y = 1.1
			var end = o+v*h[6]
			quad(o-u*r,o+u*r,end+u*r,end-u*r,Color(tell,0.15))
			line(o,end,0.026+ratio*0.045,tell)
			halo(o,0.84*ratio,c,0.37)
			for i in 4:
				var pt = o.lerp(end,fmod(t*1.5+0.25*i,1))
				line(pt,pt+v*0.45,0.05,WHITE)
		"roche","foudre":
			seal(o,r,tell,ratio)
			if id=="roche":
				var p = o+Vector3(-1.6,6.9,-1.7)*(1-ratio*ratio)
				var stone = 0.21*r+ratio*0.14
				gem(p,stone,stone*1.25,FIRE,t*6)
				halo(p,stone*2.2,GOLD,0.74)
				for k in 7:
					var d = radial(k*TAU/7+t*4,stone)
					tri(p+d,p+radial(k*TAU/7+t*4+0.9,stone),p+Vector3(-0.49,1.6+sin(t*19+k)*0.65,-0.4),GOLD if k%2 else FIRE)
			else:
				star(o+Vector3.UP*0.12,0.55+ratio,GOLD)
				if ratio>0.63: bolt(o+Vector3.UP*1.7,o,c,0.04)
		"wave":
			var wave = minf(h[7],r)
			arc(o,wave,0.12,tell)
			arc(o,wave*0.9,0.04,WHITE)
			for i in 32:
				var p = o+radial(i*TAU/32,wave)
				gem(p,0.075,0.21+0.17*sin(i*7+t*14),c,i+t*4)
		"poing":
			arc(o,r,0.06,tell,h[3].angle()-deg_to_rad(h[6])/2,deg_to_rad(h[6]))
		"mine":
			arc(o,0,r,Color(tell,0.29))
			arc(o,r,0.046,tell)
			for i in 4: arc(o,r*0.75,0.12,c,t*3+i*PI/2,0.8)
			gem(o+Vector3.UP*0.15,0.16,0.23,WHITE,t*3)
		_:
			arc(o,r,0.043,tell)
			arc(o,r*ratio,0.09,Color(tell,0.56))

func impact(e) -> void:
	var age: float = clampf(1-(e.until-t)/e.duration,0,1)
	var life = 1-age
	var o = at(e.pos,0.12)
	var fresh = e.until-e.duration>clock+0.00001
	var dist = eye.distance_to(e.pos)
	if dist>reach and e.kind not in ["arc","beam"]: return
	var cue = ""
	match e.kind:
		"crit","damage","guard":
			var hard = e.kind=="crit"
			var c = GOLD if hard else (ICE if e.kind=="guard" else FIRE)
			o.y = 0.94
			burst(o,age,c,1.35 if hard else 0.75,16 if hard else 8)
			star(o,life*life*(1.38 if hard else 0.69),WHITE)
			halo(o,1.24,c,life*life)
			cue = "crit" if hard else "hit"
		"beam","arc":
			var end = at(e.value,1.1)
			o.y = 1.1
			if e.kind=="arc":
				bolt(o,end,ICE,0.095*life)
			else:
				line(o,end,0.62*life,Color(VIOLET,0.38))
				line(o,end,0.19*life,WHITE)
				for k in 6:
					star(o.lerp(end,k/6.0),0.44*life,VIOLET)
			cue = "ray"
		"xp":
			burst(o,age,GOLD,0.86,7)
			cue = "xp"
		"ghost":
			var shade := Color("8545d6",0.76*minf(1,life*3))
			var dir = at(e.value,0)
			var side = dir.cross(Vector3.UP)
			o.y += 0.17*sin(age*PI)
			for i in 12:
				var a = i*PI/6
				var x = radial(a,1)
				var y = radial(a+PI/6,1)
				var top = o+Vector3.UP
				quad(o+x*0.52,o+y*0.52,top+y*0.28,top+x*0.28,shade)
			o.y += 1.16
			gem(o,0.48,0.62,shade,1.8)
			for signum in [-1,1]:
				star(o+dir*0.4+side*0.13*signum,0.12,WHITE)
				line(o+side*0.4*signum-Vector3.UP*0.42,o+side*0.64*signum+dir*0.74,0.078,VIOLET)
			halo(o,1.38,VIOLET,0.58*life)
		"fall":
			burst(o,age,VIOLET,3.8,36)
			arc(o,age*3.1,0.14,Color(GOLD,life))
			for i in 8:
				var p = o+radial(i*TAU/8+t*4,life*0.8,age*(4+i*0.48))
				star(p,life*0.54,WHITE)
				halo(p,0.68,VIOLET,life)
			cue = "fall"
		"poing","talent","mine": return
		_:
			var r = float(e.value)
			var c = ICE if e.kind in ["foudre","egide"] else FIRE
			if e.kind=="foudre":
				bolt(o+Vector3.UP*9,o,ICE,0.19*life)
				bolt(o+Vector3.UP*5+Vector3.RIGHT,o,VIOLET,0.08*life)
			if e.kind=="egide":
				for i in 12:
					var d = radial(i*TAU/12,r*0.88)
					gem(o+d,0.26,1.22*sin(PI*age),ICE,i*3.0)
			if e.kind=="roche":
				for i in 7:
					var b = o+radial(i*TAU/7,0.55*r)
					line(b,b+radial(i*TAU/7,0.42*r),life*0.125,GOLD)
			arc(o,r*sqrt(age),0.21*life,Color(c,life))
			halo(o,r,c,life)
			burst(o,age,c,r,22 if e.kind!="strike" else 7)
			cue = "shock" if e.kind in ["roche","egide","foudre"] else "hit"
	if fresh and not compact and dist<14:
		if cue!="": audio.play_cue(cue,-dist*1.6)
		if cue in ["shock","crit","fall"] and dist<8:
			punch = maxf(punch,0.075 if cue!="fall" else 0.13)
			light(o,ICE if e.kind in ["foudre","egide"] else GOLD,3.8)

func light(o,col,energy) -> void:
	if gentle: return
	nearby_light.position = o+Vector3.UP*1.6
	nearby_light.light_color = col
	flicker = energy

func fighter(p) -> void:
	var role = p.class_id
	var col = Color(Classes.LIST[role].color)
	var o = at(p.pos,p.y+0.95)
	var a = p.face.angle()
	var swing = t-p.strike
	var u = t-p.ult_time
	var self_view = p.id==mine
	if p.strike>clock and p.strike>=0 and not compact:
		if self_view: light(o,col,1.9)
		audio.play_cue(["cast","slash","charge","bass","arrow"][role],-eye.distance_to(p.pos)*1.5)
	if p.ult_time>clock and p.ult_time>=0 and not compact:
		audio.play_cue("ultimate",-eye.distance_to(p.pos))
		if self_view:
			punch = 0.13
			light(o,col,4.0)
	if swing>=0 and swing<0.44:
		var hand = o+radial(a,0.8,0.29)
		if role==1:
			var spread = 1.95
			var radius = 2.85
			if self_view:
				var params = get_parent().catalog.params(p,"poing")
				spread = deg_to_rad(params.angle)
				radius = params.range
			slash(o,a,radius,spread,swing/0.44,FIRE)
		elif role==2:
			for side in [-1,1]:
				var d = radial(a+PI/2*side,0.54)
				line(hand+d,hand+d*0.52+radial(a,0.64),0.08,VIOLET)
		else:
			halo(hand,1.32,col,0.73*(1-swing/0.44))
			star(hand,(0.44-swing)*1.76,WHITE)
	if p.roll>0:
		for side in [-1,1]:
			var q = o+radial(a+side*PI/2,0.37,-0.43)
			line(q,q-radial(a,1.41),0.086,col)
	if p.shield>0 or (role==3 and u<4):
		var r = 1.42 if u>=4 or role!=3 else 2.14
		for i in 3:
			arc(o,r,0.046,Color(ICE,0.82),i*2.1+t,3.9,i*1.04+t*0.5)
		for j in 12:
			var v = radial(j*TAU/12+t,r)
			var w = radial((j+1)*TAU/12+t,r)
			var y = Vector3.UP*0.54
			quad(o+v-y,o+w-y,o+w+y,o+v+y,Color(ICE,0.13))
	if u<1.46:
		var q = at(p.pos)
		var strength = 1-u/1.46
		arc(q,2.1,0.064,Color(col,strength))
		for k in 10:
			var theta = u*4+k*TAU/10
			var center = q+radial(theta,1.91,(u*(3.25+k%3)))
			star(center,0.31*strength,WHITE)
			halo(center,0.53,col,strength)
		if role==1:
			slash(o,t*11,4.36,5.78,fmod(u,0.42)/0.42,FIRE)
			for i in 12:
				var pos = o+radial(i*TAU/12+u*5,3.8,-0.6)
				var h = 0.68+0.41*cos(14*t+i)
				tri(pos,pos+radial(i*TAU/12+u*5,0.49),pos+radial(i*TAU/12+u*5-PI/2,0.4,h),Color(FIRE,strength))
		else:
			for i in 3: arc(o,1.49+u*0.35,0.085,Color(col,strength),i*TAU/3+t*7,1.36,-0.46)
	if p.progress>0:
		var pt = o+radial(a,0.7)
		star(pt,0.21+0.12*sin(t*24),ICE)
		halo(pt,0.81,ICE,0.59)

func track(index, hp) -> void:
	if last_hp[index]>hp:
		last_hit[index] = t
		if hp<=0: dead_at[index] = t
	last_hp[index] = hp

func paint(s,focus: Vector2,slot: int,overview: bool,dt: float) -> void:
	if last_round!=s.number or t>s.time: reset()
	mine = slot
	t = s.time
	last_round = s.number
	eye = focus
	compact = overview
	reach = 100.0 if compact else 22.0
	punch = maxf(0,punch-dt*0.62)
	flicker = maxf(0,flicker-dt*14)
	nearby_light.light_energy = flicker
	solid.clear_surfaces()
	glow.clear_surfaces()
	for i in s.mobs.size(): track(5+i,s.mobs[i][1])
	for p in s.players:
		track(p.id,p.hp)
		if not p.dead and p.pos.distance_to(eye)<reach: fighter(p)
	for h in s.hazards:
		if h[1]=="aiguille" or h[2].distance_to(eye)<reach: field(h)
	for moon in s.moons:
		if moon[1].distance_to(eye)>reach: continue
		var o = at(moon[1],1.1)
		var c = VIOLET if moon[0]==mine else FIRE
		halo(o,moon[2]*2.6,c,0.84)
		gem(o,moon[2]*0.91,moon[2],c,t*9)
		arc(o,moon[2],0.045,WHITE,t*6,4.38,0.8)
	for e in s.events: impact(e)
	for i in dead_at.keys():
		var age = t-dead_at[i]
		if age>0.6: dead_at.erase(i)
		elif i>=5 and i-5<s.mobs.size():
			var pos = s.mobs[i-5][0]
			if pos.distance_to(eye)<reach: burst(at(pos),age/0.6,FIRE,1.61,12)
	if inked: solid.surface_end()
	if lit: glow.surface_end()
	inked = false
	lit = false
	clock = t
