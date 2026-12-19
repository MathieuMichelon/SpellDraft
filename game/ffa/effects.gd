extends Control

const MINT := Color("76f2e7")
const IVORY := Color("fff3db")
const GOLD := Color("f6cd81")
const RED := Color("ff765a")
const INK := Color("0d1226ed")
var title := SystemFont.new()
var font := SystemFont.new()
var game
var camera: Camera3D
var vp: Rect2

func _ready() -> void:
	game = get_node("../..")
	camera = game.get_node("Camera")
	title.font_names = PackedStringArray(["Georgia","Cambria"])
	title.font_weight = 700
	font.font_names = PackedStringArray(["Segoe UI","Arial"])
	font.font_weight = 600
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func label(at: Vector2, value: String, px := 16, color := IVORY, center := false, face: Font = font) -> void:
	if center: at.x -= face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*0.5
	draw_string(face,at.round(),value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func panel(rect: Rect2, fill: Color, edge: Color, radius := 10) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	style.border_color = edge
	style.set_border_width_all(1)
	draw_style_box(style,rect)

func bar(pos: Vector2, w: float, h: float, ratio: float, color: Color) -> void:
	draw_rect(Rect2(pos-Vector2.ONE,Vector2(w+2,h+2)),Color("11172b"))
	draw_rect(Rect2(pos,Vector2(w,h)),Color("343d57"))
	draw_rect(Rect2(pos,Vector2(w*clampf(ratio,0,1),h)),color)

func project(v: Vector2, y := 0.02) -> Vector2:
	var p := Vector3(v.x,y,v.y)
	return camera.unproject_position(p) if not camera.is_position_behind(p) else Vector2(-5000,-5000)

func ring(center: Vector2, r: float, color: Color, amount := 0.0, teeth := false, angle := 0.0, spread := TAU) -> void:
	if r<0.015 or not vp.has_point(project(center)): return
	var edge := PackedVector2Array()
	var fill := PackedVector2Array()
	var n := 52 if teeth else 36
	if spread<TAU:
		edge.append(project(center))
		fill.append(project(center))
	for j in n+1:
		var dir := Vector2.from_angle(angle+spread*(float(j)/n-0.5))
		edge.append(project(center+dir*(r+0.12 if teeth and j%2==1 else r)))
		if amount>0.015: fill.append(project(center+dir*r*amount))
	if spread<TAU: edge.append(project(center))
	if fill.size()>3 and r*amount>0.025:
		fill.resize(fill.size()-int(spread>=TAU))
		draw_colored_polygon(fill,Color(color,0.22))
	draw_polyline(edge,color,2.2,true)

func draw_hazard(h: Array) -> void:
	var col := MINT if h[0]==game.slot else RED
	var loc: Vector2 = h[2]
	var dir: Vector2 = h[3]
	var r: float = h[4]
	var t: float = h[5]
	var at := project(loc)
	var own = h[0]==game.slot
	var evolved = own and h[1] in game.state.players[game.slot].evolved
	if own:
		col = Color({"roche":"ffba71","foudre":"95c8ff","mine":"ba9cff","egide":"83c7ff","aura":"ffbd58","nova":"95e2ff","poing":"ffb978","aiguille":"dda3ff"}.get(h[1],"76f2e7"))
	if evolved: col = col.lerp(GOLD,0.45)
	if h[1]=="aiguille":
		var end := project(loc+dir*h[6])
		var seg := project(loc+dir.orthogonal()*r)
		if at.x==-5000: at = project(loc+dir*maxf(0,(game.state.players[game.follow].pos-loc).dot(dir)-7))
		if end.x==-5000: end = project(loc+dir*minf(h[6],(game.state.players[game.follow].pos-loc).dot(dir)+7))
		if at.x==-5000 or end.x==-5000: return
		draw_line(at,end,Color(col,0.20),clampf(at.distance_to(seg)*2,6,56),true)
		draw_line(at,end,col,1.3+3*t,true)
		var feet := project(game.state.players[game.follow].pos)
		if h[0]!=game.slot and Geometry2D.get_closest_point_to_segment(feet,at,end).distance_to(feet)<50 and not Rect2(Vector2.ZERO,size).has_point(at):
			label(feet+Vector2(0,-155),"RAYON !",19,RED,true)
		return
	if not vp.has_point(at): return
	match h[1]:
		"onde":
			var line := PackedVector2Array()
			for i in 17:
				var p := loc+dir.orthogonal()*r*(float(i)/8-1)
				line.append(project(p,0.56 if i%2 else 0.05))
			draw_polyline(line,Color(col,0.34),9,true)
			draw_polyline(line,col,3,true)
			if evolved:
				for k in range(1,17,2): draw_circle(line[k],3,GOLD)
			draw_line(line[0],line[-1],IVORY,2,true)
		"disque":
			var q := project(loc,1.1)
			draw_line(project(loc-dir*1.25,1.1),q,col,4,true)
			draw_circle(q,maxf(4,q.distance_to(project(loc+Vector2.RIGHT*r,1.1))),Color(col,0.9))
			draw_circle(q,4,IVORY)
			for k in 3:
				var a = game.elapsed*11+k*TAU/3
				draw_arc(q,11,a,a+1.25,8,GOLD if evolved else col,2,true)
		"egide":
			ring(loc,r,col,t)
			for k in 8:
				var pos = project(loc+Vector2.from_angle(k*TAU/8+t*0.32)*r)
				draw_line(pos,pos-Vector2(0,24*t),Color(col,0.72),5,true)
		"poing": ring(loc,r,col,t,false,dir.angle(),deg_to_rad(h[6]))
		"wave": ring(loc,minf(h[7],r),col,0,true)
		"mine": ring(loc,r,col,t,true)
		"roche","foudre":
			ring(loc,r,col,t)
			if h[1]=="roche":
				var ember = at-Vector2(32,185)*(1-t*t)
				draw_line(ember-Vector2(12,65),ember,Color(col,0.35),12,true)
				draw_circle(ember,10,col)
				draw_circle(ember,6,IVORY)
			draw_circle(at,3,col)
			draw_line(at-Vector2(0,8),at+Vector2(0,8),col,2)
			draw_line(at-Vector2(8,0),at+Vector2(8,0),col,2)
		_: ring(loc,r,col,t,h[1]=="nova")

func world(state: Dictionary) -> void:
	vp = Rect2(Vector2.ZERO,size).grow(360)
	if game.overview and state.time>=state.zone_start:
		ring(Vector2.ZERO,state.zone,RED)
	for h in state.hazards: draw_hazard(h)
	for s in state.moons:
		var q = project(s[1],1.1)
		var r = maxf(4,q.distance_to(project(s[1]+Vector2.RIGHT*s[2],1.1)))
		var glow = Color("c3a2ff") if s[0]==game.slot else RED
		draw_circle(q,r*1.6,Color(glow,0.2))
		draw_circle(q,r,Color(glow,0.84))
		draw_arc(q,r*1.26,state.time*6,state.time*6+PI,18,IVORY,1.4,true)
		draw_circle(q,r*0.45,IVORY)
	for m in state.mobs:
		if m[1]<=0: continue
		var point := project(m[0],1.32)
		if not vp.has_point(point): continue
		if m[2]>0: ring(m[0],1.6,RED,clampf(1-(m[2]-state.time)/0.45,0,1),true)
		if not game.overview: bar(point-Vector2(18,0),36,4,m[1]/game.catalog.data.match_rules.mob_hp,RED)
	for orb in state.orbs:
		if orb.id==game.slot:
			var spot := project(orb.pos,0.58+0.15*sin(5*state.time))
			draw_circle(spot,10,Color(GOLD,0.38))
			draw_circle(spot,5,GOLD)
	if not game.overview:
		for i in state.ores.size():
			var ore: Vector2 = game.terrain.ore[i]
			var loc := project(ore,2.15)
			if not vp.has_point(loc): continue
			var ready: bool = state.ores[i]<=0
			var near: bool = state.players[game.slot].pos.distance_to(ore)<=2.1
			var value = ("F  •  EXTRAIRE" if near else ("100 XP" if i==10 else "50 XP")) if ready else "%d s" % ceili(state.ores[i])
			if not ready: loc = project(ore,0.3)+Vector2(0,38)
			var w := 122 if near and ready else 68
			panel(Rect2(loc.x-w/2,loc.y-17,w,25),INK,Color("4a5368"),6)
			label(loc,value,13,GOLD if i==10 else MINT,true)
	for p in state.players:
		if p.dead: continue
		var point := project(p.pos,2.63)
		if not vp.has_point(point): continue
		var col := Color(game.COLORS[p.id])
		if game.overview:
			draw_circle(point,10,INK)
			label(point+Vector2(0,5),str(p.id+1),14,col,true)
			continue
		if p.id==game.slot:
			var aim: Vector2 = game.aim_vector()
			var arrow := PackedVector2Array()
			for v in [aim.rotated(-0.2)*0.98,aim*1.3,aim.rotated(0.2)*0.98]:
				arrow.append(project(p.pos+v))
			draw_colored_polygon(arrow,IVORY)
		else:
			panel(Rect2(point.x-50,point.y-23,100,22),INK,Color(col,0.65),6)
			label(point-Vector2(0,7),game.Classes.LIST[p.class_id].name+" "+str(p.id+1),13,col,true)
		bar(point-Vector2(31,0),62,5,p.hp/p.max_hp,col)
		if p.progress>0: bar(point+Vector2(-31,9),62,4,p.progress,GOLD)
		if p.ambush>state.time:
			label(point-Vector2(0,30),"Critique %.1f" % (p.ambush-state.time),16,GOLD,true)
	if game.overview: return
	for e in state.events:
		var t: float = (e.until-state.time)/e.duration
		var pos := project(e.pos)
		if not vp.has_point(pos): continue
		match e.kind:
			"damage","crit","xp","evolution","talent":
				var txt = str(e.value)
				if e.kind=="xp": txt = "+%s XP" % str(snappedf(e.value,0.1))
				var col = GOLD if e.kind in ["crit","xp"] else (MINT if e.kind in ["evolution","talent"] else IVORY)
				var loc = pos-Vector2(0,128-60*t if e.kind!="xp" else 168-40*t)
				label(loc+Vector2(1,2),txt,20,Color(INK,t),true)
				label(loc,txt,20,Color(col,minf(1,2*t)),true)
			"beam": draw_line(project(e.pos,1.1),project(e.value,1.1),Color(IVORY,t),9*t,true)
			_:
				if e.kind=="foudre":
					var bolt = PackedVector2Array([pos])
					for i in range(1,10):
						bolt.append(pos+Vector2(sin(i*47+t*18)*17,-i*35))
					draw_polyline(bolt,Color("9478ef",t),13*t,true)
					draw_polyline(bolt,Color(IVORY,t),4*t,true)
				if e.kind in ["roche","egide","poing","aura","nova"]:
					for i in 12:
						var d = Vector2.from_angle(i*2.4)
						var q = pos+d*(1-t)*(42+i%5*11)
						draw_line(q,q+d*12*t,Color(GOLD,t),3,true)
				ring(e.pos,e.value,Color(GOLD,t),t)
