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

func world(state: Dictionary) -> void:
	vp = Rect2(Vector2.ZERO,size).grow(360)
	if game.overview and state.time>=state.zone_start:
		ring(Vector2.ZERO,state.zone,RED)
	for h in state.hazards:
		if h[1]=="aiguille" and h[0]!=game.slot:
			var pos = state.players[game.follow].pos
			if pos.distance_to(h[2])>9 and Geometry2D.get_closest_point_to_segment(pos,h[2],h[2]+h[3]*h[6]).distance_to(pos)<1.1:
				label(project(pos)+Vector2(0,-155),"RAYON !",19,RED,true)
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
		if p.shield>0: bar(point-Vector2(31,6),62,4,p.shield/35,Color("79bbff"))
		if p.progress>0: bar(point+Vector2(-31,9),62,4,p.progress,GOLD)
		if p.ambush>state.time:
			label(point-Vector2(0,30),"Critique %.1f" % (p.ambush-state.time),16,GOLD,true)
	if game.overview: return
	var rows := {}
	for e in state.events:
		var t: float = (e.until-state.time)/e.duration
		var pos := project(e.pos)
		if not vp.has_point(pos): continue
		match e.kind:
			"damage","crit","xp","evolution","talent":
				var txt = str(e.value)
				if e.kind=="crit": txt += " !"
				if e.kind=="xp": txt = "+%s XP" % str(int(e.value))
				var col = GOLD if e.kind in ["crit","xp"] else (MINT if e.kind in ["evolution","talent"] else IVORY)
				var cell = Vector2i((pos/56).floor())
				var row = rows.get(cell,0)
				rows[cell] = row+1
				var side = -1 if int(e.pos.x*5)%2==0 else 1
				var loc = pos+Vector2(side*(45+18*(1-t)),-128+60*t-row*22)
				if e.kind=="xp": loc = pos-Vector2(0,178-40*t+row*24)
				label(loc+Vector2(1,2),txt,20,Color(INK,t),true)
				label(loc,txt,20,Color(col,minf(1,2*t)),true)
