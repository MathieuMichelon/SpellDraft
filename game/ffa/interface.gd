extends "res://ffa/effects.gd"

const Classes = preload("res://ffa/classes.gd")
const DIM := Color("b8c5de")
const EDGE := Color("455470")
const NAMES := {
	"power":"Cœur du volcan","haste":"Battement vif","area":"Grand prisme","speed":"Pas du vent",
	"hp":"Sève rubis","defense":"Peau de schiste","crit":"Œil du lynx","regen":"Source vive",
	"roll":"Pas fantôme","jump":"Second souffle","magnet":"Attraction","luck":"Trèfle astral",
	"growth":"Mémoire vive","range":"Longue-vue","sustain":"Pacte de sang","reserve":"Double esquive"
}
const PASSIVES := {
	"roche":"Un météore tombe sur la position de la cible la plus proche.",
	"foudre":"Un éclair frappe un ennemi après un bref marquage.",
	"aura":"Une pulsation de feu frappe les ennemis au contact.",
	"mine":"Tes pas laissent des flaques qui piègent tes poursuivants.",
	"lune":"Un orbe tourne autour de toi et frappe au passage.",
	"nova":"Une vague circulaire repousse les ennemis."
}
var buttons := {}
var address := LineEdit.new()
var stats_open := false
var clean_view := false
var pick_time := -10.0
var pick_at := Vector2.ZERO
var pick_tint := MINT
var last_selected := ""
var previous_evolutions := 0
var ascended := ""
var ascended_at := -5.0

func _ready() -> void:
	super()
	add_child(address)
	address.placeholder_text = "Adresse IP de l’hôte"
	address.alignment = HORIZONTAL_ALIGNMENT_CENTER
	address.size = Vector2(220,48)
	address.hide()

func over_button() -> bool:
	for rect in buttons.values():
		if rect.has_point(get_local_mouse_position()): return true
	return false

func button(id: String, rect: Rect2, text: String, active := false, px := 16) -> void:
	buttons[id] = rect
	var hover := rect.has_point(get_local_mouse_position())
	panel(rect,(MINT.lightened(0.25) if hover else MINT) if active else (Color("324663") if hover else Color("1b263e")),MINT if active or hover else EDGE,8)
	if not text.is_empty(): label(rect.get_center()+Vector2(0,px*0.35),text,px,INK if active else IVORY,true)

func _input(event: InputEvent) -> void:
	if game==null: return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:
			for id in buttons:
				if buttons[id].has_point(event.position):
					press(id)
					game.suppress_fire = true
					get_viewport().set_input_as_handled()
					return
		elif event.button_index==MOUSE_BUTTON_RIGHT and not game.overlay: game.roll = true
	if not event is InputEventKey: return
	if event.keycode==KEY_TAB:
		stats_open = event.pressed
		get_viewport().set_input_as_handled()
	if not event.pressed or event.echo: return
	if event.keycode==KEY_I and not address.has_focus():
		game.fx.gentle = not game.fx.gentle
		return
	if event.keycode==KEY_M and not address.has_focus():
		game.audio.toggle()
		return
	if event.keycode==KEY_F11:
		var win := get_window()
		win.mode = Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if game.state.is_empty():
		if event.keycode==KEY_ESCAPE:
			if game.online: press("back")
			else: game.stage = maxi(game.stage-1,0)
		elif not game.online:
			if event.keycode==KEY_ENTER: press(["build","play","join"][game.stage])
			if game.stage==0 and event.keycode>=KEY_1 and event.keycode<=KEY_5:
				press("role"+str(event.keycode-KEY_1))
		return
	if event.keycode==KEY_ESCAPE:
		if not game.state.winners.is_empty(): game.back()
		else: press("pause")
		return
	if game.overlay or not game.state.winners.is_empty(): return
	var p = game.state.players[game.slot]
	if game.state.intermission:
		var idx = event.keycode-KEY_1
		if idx>=0 and idx<p.offer.size(): press("pick/"+p.offer[idx])
		if event.keycode==KEY_ENTER: press("ready")
		return
	match event.keycode:
		KEY_R: game.ultimate = true
		KEY_T:
			if game.practice: game.training((p.class_id+1)%5)
		KEY_H:
			if game.practice: clean_view = not clean_view
		KEY_SPACE: game.jump = true
		KEY_E: game.roll = true
		KEY_C:
			game.overview = not game.overview
			game.camera_snap = true
		KEY_V:
			if p.dead: game.watch_next()

func press(id: String) -> void:
	game.audio.play_cue("ready" if id in ["ready","play"] else "choice",-4.0)
	match id:
		"build": game.stage = 1
		"classes": game.stage = 0
		"preset": game.picks = Classes.preset(game.profession).picks
		"play": game.solo()
		"train": game.training(game.profession)
		"network": game.stage = 2
		"host": game.host()
		"join": game.join_room(address.text.strip_edges())
		"ores": game.ores = not game.ores
		"mobs": game.monsters_on = not game.monsters_on
		"back":
			stats_open = false
			game.back()
		"pause": game.overlay = not game.overlay
		"again":
			game.back()
			game.solo()
		"ready": game.confirm_round()
		"reroll": game.select_card("reroll")
		_:
			if id.begins_with("role"):
				var profession := int(id.right(1))
				if profession!=game.profession: game.picks.clear()
				game.profession = profession
			if id.begins_with("start/"):
				var key := id.get_slice("/",1)
				if key in game.picks: game.picks.erase(key)
				elif game.picks.size()<3:
					game.picks.append(key)
					spark(id,key)
			if id.begins_with("pick/") and not game.state.is_empty() and game.state.intermission:
				var key := id.get_slice("/",1)
				if key not in game.state.players[game.slot].offer: return
				spark(id,key)
				last_selected = card_name(key)
				game.select_card(key)

func spark(id,key) -> void:
	if not buttons.has(id): return
	pick_time = game.elapsed
	pick_at = buttons[id].get_center()
	pick_tint = tint_for(key)

func particles() -> void:
	var t: float = (game.elapsed-pick_time)*1.6
	if t>=1 or t<0: return
	for i in 23:
		var dir = Vector2.from_angle(i*2.4)
		var loc = pick_at+dir*(18+(1-pow(1-t,3))*(64+i%5*15))+Vector2.UP*t*32
		draw_circle(loc,(1-t)*(2+i%4),Color(pick_tint,1-t))
	draw_arc(pick_at,8+t*109,0,TAU,56,Color(pick_tint,1-t),2,true)

func icon(center: Vector2, symbol: String, col: Color, radius: float) -> void:
	# Sceaux tracés à la taille de la carte.
	draw_set_transform(center,0,Vector2.ONE*radius/30)
	draw_circle(Vector2.ZERO,30,Color(col,0.12))
	draw_arc(Vector2.ZERO,29,0,TAU,44,Color(col,0.6),1,true)
	match symbol:
		"comet","crater","eruption":
			draw_circle(Vector2(-6,7),8,col)
			for i in 3:
				var pos = Vector2(-14+6*i,3+6*i)
				draw_line(pos,pos+Vector2(16,-18),col,2.4,true)
		"prism","trident","fan","split":
			for i in [-1,0,1]:
				var dir = Vector2.UP.rotated(i*0.76)
				draw_line(Vector2(0,12),dir*17,col,2.6,true)
				draw_circle(dir*17,3.8,col)
		"sabre","spin","quake","charge":
			for i in 3:
				var a = i*TAU/3
				draw_arc(Vector2.ZERO,16,a,a+1.6,14,col,3,true)
				draw_line(Vector2.from_angle(a)*16,Vector2.from_angle(a+1.3)*5,col,3,true)
		"fort","blizzard","ghost","phoenix","chain":
			for i in 6:
				var d = Vector2.from_angle(i*PI/3)
				draw_line(d*9,d*17,col,2.5,true)
				draw_line(d*16,d.rotated(0.52)*10,col,2,true)
			draw_circle(Vector2.ZERO,6,col)
		"onde","speed","roll","mine","reserve","jump":
			for i in 3:
				var p := Vector2(0,-12+i*9)
				draw_polyline(PackedVector2Array([p+Vector2(-13,6),p+Vector2(0,-1),p+Vector2(13,6)]),col,3,true)
		"poing","power","sustain":
			for i in 4: draw_line(Vector2(i*6-9,-12),Vector2(i*6-9,3),col,4,true)
			draw_polyline(PackedVector2Array([Vector2(-14,1),Vector2(-5,13),Vector2(7,13),Vector2(13,1)]),col,3,true)
		"disque","lune","magnet","area","nova":
			draw_arc(Vector2.ZERO,12,0,TAU,28,col,2.4,true)
			draw_line(Vector2(-17,10),Vector2(17,-10),col,2,true)
			draw_circle(Vector2(12,-7),4,col)
		"egide","defense":
			draw_polyline(PackedVector2Array([Vector2(0,-16),Vector2(13,-10),Vector2(11,7),Vector2(0,17),Vector2(-11,7),Vector2(-13,-10),Vector2(0,-16)]),col,2.5,true)
			draw_line(Vector2(0,-9),Vector2(0,10),col,3,true)
		"hp","regen":
			draw_line(Vector2(-14,0),Vector2(14,0),col,8)
			draw_line(Vector2(0,-14),Vector2(0,14),col,8)
		"aiguille","range","crit":
			draw_line(Vector2(-13,13),Vector2(13,-13),col,4,true)
			draw_arc(Vector2.ZERO,12,-0.4,1.9,18,col,2,true)
			draw_arc(Vector2.ZERO,12,2.8,5,18,col,2,true)
		"foudre","haste":
			draw_colored_polygon(PackedVector2Array([Vector2(7,-20),Vector2(-13,4),Vector2(-2,4),Vector2(-7,20),Vector2(14,-5),Vector2(3,-5)]),col)
		_:
			var points := PackedVector2Array()
			for i in 12: points.append(Vector2.from_angle(i*PI/6)*(18 if i%2==0 else 7))
			draw_colored_polygon(points,col)
	draw_set_transform(Vector2.ZERO)

func menu() -> void:
	var x := size.x*0.5-577
	var y := (size.y-720)/2
	var c = Classes.LIST[game.profession]
	game.dress(0,game.profession)
	address.visible = game.stage==2 and not game.online
	if game.stage!=0:
		loadout_screen(c)
		return
	var shade := Color("0a1022ed")
	var clear := Color("0a102200")
	var limit := size.x*0.46
	draw_rect(Rect2(0,0,limit,size.y),shade)
	draw_polygon(PackedVector2Array([Vector2(limit,0),Vector2(size.x*0.67,0),Vector2(size.x*0.67,size.y),Vector2(limit,size.y)]),PackedColorArray([shade,clear,clear,shade]))
	label(Vector2(x,y+53),"G5    /    LA CARRIÈRE        •        RUNES ET ULTIMES",14,MINT)
	label(Vector2(x,y+124),"SpellDraft",63,IVORY,false,title)
	label(Vector2(x,y+162),"5 rounds de 2 min     •     Dernier en vie, une couronne",18,DIM)
	label(Vector2(x,y+214),"Choisis ta classe",24,GOLD,false,title)
	for i in 5:
		var role = Classes.LIST[i]
		var col := Color(role.color)
		var rect := Rect2(x,y+233+73*i,525,64)
		var selected: bool = i==game.profession
		var focused := rect.has_point(get_local_mouse_position())
		buttons["role"+str(i)] = rect
		panel(rect,Color("162039").lerp(col,0.17 if selected else (0.09 if focused else 0.0)),col if selected or focused else EDGE)
		icon(rect.position+Vector2(37,32),role.spell,col,23)
		label(rect.position+Vector2(78,29),role.name,20,IVORY,false,title)
		label(rect.position+Vector2(78,50),role.role,14,DIM)
		label(rect.position+Vector2(285,39),game.catalog.spells[role.spell].name,17,col)
		label(rect.position+Vector2(434,39),"%d PV" % role.hp,15,DIM)
	button("build",Rect2(x,y+616,525,55),"Choisir mes 3 améliorations    →",true,19)
	var tx := size.x*0.5+278
	var ult = Classes.ULTIMATES[game.profession]
	panel(Rect2(tx-241,y+523,482,176),INK,Color(c.color),14)
	label(Vector2(tx,y+550),c.talent,20,Color(c.color),true,title)
	draw_multiline_string(font,Vector2(tx-222,y+576),c.text,HORIZONTAL_ALIGNMENT_CENTER,444,15,2,IVORY,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)
	label(Vector2(tx,y+630),"R     /     "+ult[0].to_upper(),16,GOLD,true)
	draw_multiline_string(font,Vector2(tx-220,y+655),ult[1],HORIZONTAL_ALIGNMENT_CENTER,440,15,2,IVORY,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)
	if game.status!="": label(Vector2(x,y+698),game.status,15,RED)

func number(value: float) -> String:
	return str(roundi(value)) if is_equal_approx(value,round(value)) else String.num(value,2).replace(".",",")

func preview_build(c) -> String:
	var p = {"level":1}
	game.catalog.setup(p,c.spell)
	p.base_hp = c.hp
	p.class_id = game.profession
	for id in game.picks: game.catalog.acquire(p,id)
	var v = game.catalog.params(p,c.spell)
	var evo = game.catalog.spells[c.spell].evolution
	var bonus = game.catalog.cards[evo.stat].name+(" ✓" if p.ranks.has(evo.stat) else "")
	return "%d PV     •     %s   %d/6     •     %s dégâts   /   %s s     •     Niv. 6 + %s   →   %s" % [c.hp+game.catalog.stat(p,"hp"),game.catalog.spells[c.spell].name,game.catalog.level(p,c.spell),number(v.damage),number(v.interval),bonus,evo.name]

func loadout_screen(c) -> void:
	var x := size.x/2-552
	var y := size.y/2-360
	draw_rect(Rect2(Vector2.ZERO,size),Color("080f22ef"))
	label(Vector2(x,y+55),"SPELLDRAFT     /     "+c.name.to_upper()+"     /     "+game.catalog.spells[c.spell].name.to_upper(),15,Color(c.color))
	label(Vector2(x,y+112),"Prépare ton arsenal",42,IVORY,false,title)
	label(Vector2(x,y+149),"Choisis trois cartes pour toute la partie. Clique de nouveau pour retirer une carte.",17,DIM)
	label(Vector2(x+1040,y+110),"%d / 3" % game.picks.size(),28,GOLD,true,title)
	if not game.online and game.stage==1: button("preset",Rect2(x+810,y+72,156,45),"Suggestion",false)
	for i in 8:
		var loc = Vector2(x+i%4*279,y+176+floori(i/4.0)*172)
		var id = c.pool[i]
		card(id,Rect2(loc,Vector2(266,158)),null,game.picks.find(id)+1)
	if game.online:
		label(Vector2(x+550,y+564),game.status,21,MINT,true)
		button("back",Rect2(x+421,y+608,258,54),"Quitter le salon")
	elif game.stage==2:
		label(Vector2(x,y+561),game.status if game.status!="" else "Réseau privé   •   5 joueurs requis   •   L’hôte choisit les ressources",17,DIM)
		button("build",Rect2(x,y+605,147,48),"Retour")
		button("host",Rect2(x+266,y+605,208,48),"Héberger",true)
		address.position = Vector2(x+617,y+605)
		button("join",Rect2(x+852,y+605,243,48),"Rejoindre")
	else:
		label(Vector2(x+550,y+552),preview_build(c),16,Color(c.color),true)
		button("classes",Rect2(x,y+596,146,52),"←  Classes")
		button("ores",Rect2(x+166,y+596,152,52),"Minerais   "+("OUI" if game.ores else "NON"),false,14)
		button("mobs",Rect2(x+331,y+596,153,52),"Monstres   "+("OUI" if game.monsters_on else "NON"),false,14)
		if game.picks.size()==3:
			button("train",Rect2(x+500,y+596,144,52),"Essai libre",false,16)
			button("play",Rect2(x+660,y+596,219,52),"Jouer avec 4 bots",true,17)
			button("network",Rect2(x+895,y+596,208,52),"Partie en réseau",false,17)
		else:
			label(Vector2(x+840,y+629),"Encore %d carte(s) à choisir" % (3-game.picks.size()),18,GOLD,true)
	particles()


func map_widget(s) -> void:
	var c := Vector2(size.x-110,114)
	panel(Rect2(c-Vector2(92,92),Vector2(184,184)),INK,EDGE,22)
	var border := PackedVector2Array()
	for v in game.terrain.vertices: border.append(c+v*1.72)
	border.append(border[0])
	draw_polyline(border,Color("819bbd"),1.5,true)
	for v in game.terrain.covers: draw_circle(c+v*1.72,3,EDGE)
	if s.time>=s.zone_start: draw_arc(c,s.zone*1.72,0,TAU,90,RED,2,true)
	for i in s.ores.size():
		if s.ores[i]<=0: draw_circle(c+game.terrain.ore[i]*1.72,4 if i==10 else 2.8,GOLD if i==10 else Color("68c6ff"))
	for m in s.mobs:
		if m[1]>0: draw_circle(c+m[0]*1.72,1.9,RED)
	for p in s.players:
		if not p.dead:
			var pt: Vector2 = c+p.pos*1.72
			draw_circle(pt,5,Color(game.COLORS[p.id]))
			if p.id==game.follow: draw_arc(pt,8,0,TAU,24,IVORY,2,true)

func spell_text(p,id: String) -> String:
	var s = game.catalog.spells[id]
	var stat = game.catalog.cards[s.evolution.stat]
	if id in p.evolved: return s.evolution.name+"  ✦"
	return "%s %d/6  +  %s%s" % [s.name,mini(6,game.catalog.level(p,id)),stat.name," ✓" if p.ranks.has(stat.id) else ""]

func spell_info(p,id: String) -> void:
	var spell = game.catalog.spells[id]
	var v = game.catalog.params(p,id)
	var evo = spell.evolution
	panel(Rect2(320,148,375,207),INK,GOLD)
	label(Vector2(338,179),"%s   •   niveau %d" % [spell.name,game.catalog.level(p,id)],19,IVORY,false,title)
	label(Vector2(338,204),"%d dégâts   •   %.2f s" % [roundi(v.damage),v.interval],15,MINT)
	var prefix = "Activé" if v.evo else "Niv. 6 + "+game.catalog.cards[evo.stat].name
	label(Vector2(338,235),evo.name+"   /   "+prefix,16,GOLD)
	draw_multiline_string(font,Vector2(338,261),evo.effect,HORIZONTAL_ALIGNMENT_LEFT,337,14,5,IVORY,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)


const SIGILS := {
	"onde_damage":"Onde de rupture","onde_count":"Trident","poing_damage":"Brise-os","poing_range":"Poing de géant",
	"disque_damage":"Acier vif","disque_bounces":"Jeu de bandes","disque_count":"Pluie de lames",
	"aiguille_haste":"Fil éclair","aiguille_damage":"Perce-cœur","roche_damage":"Bolide","aura_damage":"Feu intérieur",
	"mine_damage":"Braises vives","lune_damage":"Éclipse","nova_damage":"Supernova","foudre_damage":"Fulgurance"
}
const UNITS := {"width":"de largeur","radius":"de rayon","range":"de portée","haste":"de cadence","angle":"d’arc","slow":"de ralentissement","push":"de recul","duration":"de durée"}

func tint_for(id) -> Color:
	if "role" in game.catalog.cards[id]: return Color("ff947a")
	if id in game.catalog.spells: return Color("c2abff")
	return GOLD if "field" in game.catalog.cards[id] else MINT

func card_name(id) -> String:
	return NAMES.get(id,SIGILS.get(id,game.catalog.cards[id].name))

func card(id,rect: Rect2,p,n: int) -> void:
	var start = p==null
	var selected = start and n>0
	var key = ("start/" if start else "pick/")+id
	var can_pick = not start or (not game.online and game.stage==1 and (selected or game.picks.size()<3))
	if can_pick: buttons[key] = rect
	var hover = can_pick and rect.has_point(get_local_mouse_position())
	var entry = game.catalog.cards[id]
	var tint = tint_for(id)
	var symbol = id
	var category = "ATTRIBUT"
	var detail = ""
	var hint = ""
	var rank = 1 if start else p.ranks.get(id,0)+1
	if "role" in entry:
		category = "RUNE DE CLASSE" if entry.role>=0 else "RUNE RARE"
		detail = entry.text
		hint = "Effet permanent   •   Unique"
	elif id in game.catalog.spells:
		category = "SORT AUTO"
		detail = PASSIVES[id]
		hint = "Évolution   •   "+entry.evolution.name
	elif "field" in entry:
		symbol = id.get_slice("_",0)
		var spell = game.catalog.spells[symbol]
		var added = game.picks.filter(func(k): return k.begins_with(symbol+"_")).size()
		var lv = 1+added+int(not selected) if start else game.catalog.level(p,symbol)+1
		category = spell.name.to_upper()+"   /   NIV. "+str(lv)
		detail = "+%s %s %s" % [number(entry.step),entry.unit,UNITS.get(entry.field,"")]
		hint = "Rang %d / %d" % [rank,entry.max_rank]
		var base = spell.damage if entry.field=="damage" else spell.params[entry.field]
		if id=="disque_bounces": base += 1
		var current = base+(rank-1)*entry.step
		detail += "\n%s  →  %s" % [number(current),number(current+entry.step)]
		if not start and symbol not in p.evolved:
			var evo = spell.evolution
			if lv>=6 and evo.stat in p.ranks: hint = "Évolution !   "+evo.name
			else: hint = "Niv. 6 + "+game.catalog.cards[evo.stat].name+"   →   "+evo.name
	else:
		detail = entry.text.get_slice(" Retirer",0)
		category = entry.name.to_upper()
		hint = "Rang %d / %d" % [rank,entry.max_rank]
		if not start and rank==1:
			for slot in p.equipped:
				var evo = game.catalog.spells[slot].evolution
				if evo.stat==id:
					hint = ("Évolution !   " if game.catalog.level(p,slot)>=6 else "Prépare   •   ")+evo.name
					break
	if hint.begins_with("Évolution !"): tint = GOLD
	var at = rect.position
	var bg := Color("151f36").lerp(tint,0.19 if selected else (0.12 if hover else 0.035))
	panel(rect,bg,tint if selected or hover or "role" in entry else EDGE,14)
	if "role" in entry:
		var top = at+Vector2(rect.size.x*0.5,2)
		draw_line(top-Vector2(35,0),top+Vector2(35,0),tint,3,true)
		for j in 9:
			var f = fmod(game.elapsed*0.39+j*0.342,1)
			var pos = at+Vector2(17+fmod(j*71.8,rect.size.x-33),rect.size.y-12-(rect.size.y-25)*f)
			draw_circle(pos,1.8,Color(tint,0.42*sin(PI*f)))
	if selected or hover: panel(rect.grow(-4),Color.TRANSPARENT,Color(tint,0.35),11)
	var center = at+Vector2(37,36) if start else at+Vector2(rect.size.x/2,80)
	if not start or hover or selected:
		var angle = game.elapsed*1.6+n
		draw_arc(center,30 if start else 50,angle,angle+PI*0.7,30,tint,2,true)
		draw_arc(center,30 if start else 50,angle+PI,angle+PI*1.7,30,tint,2,true)
	icon(center,symbol,tint,23 if start else 40)
	if selected or not start:
		var dot = at+Vector2(rect.size.x-25,24)
		draw_circle(dot,13,tint)
		label(dot+Vector2(0,5),str(n),15,INK,true)
	if start:
		label(at+Vector2(75,29),category,12,tint)
		label(at+Vector2(75,54),card_name(id),18,IVORY,false,title)
		draw_multiline_string(font,at+Vector2(19,91),detail,HORIZONTAL_ALIGNMENT_LEFT,230,15,4,IVORY,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)
	else:
		var x = rect.size.x/2
		label(at+Vector2(x,157),category,13,tint,true)
		label(at+Vector2(x,191),card_name(id),23,IVORY,true,title)
		draw_multiline_string(font,at+Vector2(17,226),detail,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x-34,16,4,IVORY,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)
		label(at+Vector2(x,317),hint,14,tint,true)

func crown(point: Vector2) -> void:
	var o = point+Vector2.UP*sin(game.elapsed*2.7)*3
	draw_set_transform(o)
	var points = PackedVector2Array([Vector2(-19,-11),Vector2(-8,-3),Vector2(0,-15),Vector2(8,-3),Vector2(19,-11),Vector2(14,9),Vector2(-14,9)])
	draw_colored_polygon(points,GOLD)
	draw_line(Vector2(-14,13),Vector2(14,13),GOLD,3,true)
	draw_circle(Vector2.ZERO,3,INK)
	for i in 12:
		var t = fmod(game.elapsed*0.55+0.618*i,1.0)
		var d = Vector2.from_angle(i*2.4)
		var pos = d*(18+t*32)
		draw_line(pos,pos+5*d,Color(GOLD,sin(PI*t)),2,true)
	draw_set_transform(Vector2.ZERO)

func draw_cards(s,p) -> void:
	var cx = size.x/2
	var y = size.y/2-360
	if p.evolved.size()>previous_evolutions:
		ascended_at = game.elapsed
		ascended = game.catalog.spells[p.evolved.back()].evolution.name
		previous_evolutions = p.evolved.size()
	var result = s.results.back()
	var victory = game.slot in result.winners
	var names := PackedStringArray()
	for i in result.winners: names.append("J%d" % (i+1))
	draw_rect(Rect2(Vector2.ZERO,size),Color("080f22ee"))
	if victory:
		crown(Vector2(cx-208,y+41))
		crown(Vector2(cx+208,y+41))
	label(Vector2(cx,y+46),"ROUND %d / %d      •      %s" % [s.number,s.rounds,"COURONNE GAGNÉE" if victory else "VICTOIRE DE "+", ".join(names)],16,GOLD,true)
	label(Vector2(cx,y+102),"Affine ton arsenal" if p.choices>0 else "Prêt pour la suite ?",40,IVORY,true,title)
	label(Vector2(cx,y+143),"%s    •    +%d XP    •    Niveau %d    •    %d choix en attente" % [Classes.LIST[p.class_id].name,p.total-p.round_start_xp,p.level,p.choices],18,MINT,true)
	if p.choices>0:
		for i in p.offer.size():
			var offset = (i-p.offer.size()/2.0)*297
			card(p.offer[i],Rect2(cx+offset+7,y+176,283,343),p,i+1)
		if p.rerolls>0: button("reroll",Rect2(cx-112,y+568,224,50),"Relancer   × %d" % p.rerolls)
		if last_selected!="": label(Vector2(cx,y+546),"Acquis   •   "+last_selected,15,GOLD,true)
	else:
		for i in p.equipped.size():
			var id = p.equipped[i]
			var spell = game.catalog.spells[id]
			var x = cx+(i-(p.equipped.size()-1)/2.0)*310
			var col = GOLD if id in p.evolved else MINT
			panel(Rect2(x-147,y+196,294,250),INK,EDGE)
			icon(Vector2(x,y+265),id,col,41)
			label(Vector2(x,y+350),spell.name+"   •   "+str(game.catalog.level(p,id)),21,IVORY,true,title)
			label(Vector2(x,y+382),spell.evolution.name,17,col,true)
			label(Vector2(x,y+413),"Évolution active" if id in p.evolved else "Niv. 6 + "+game.catalog.cards[spell.evolution.stat].name,15,DIM,true)
		label(Vector2(cx,y+503),("Acquis   •   "+last_selected) if last_selected!="" else "Chaque tranche de 100 XP donne un choix. Le reste est conservé.",17,GOLD,true)
		if not p.ready: button("ready",Rect2(cx-153,y+553,306,58),"Prêt pour le round %d   ↵" % (s.number+1),true,18)
		else: label(Vector2(cx,y+590),"En attente des autres joueurs…",18,MINT,true)
	var footer = "Tab   •   Classement     /     Prends ton temps, le combat est suspendu"
	if s.break_time>=0: footer = "%d / 5 prêts     •     Choix automatiques dans %d s     •     Tab pour les scores" % [s.players.filter(func(q): return q.ready).size(),ceili(s.break_time)]
	label(Vector2(cx,y+671),footer,16,DIM,true)
	particles()
	var age = game.elapsed-ascended_at
	if age<2.1:
		var mid = Vector2(cx,y+95)
		var strength = minf(1,2.1-age)
		for j in 36:
			var dir = Vector2.from_angle(j*2.4)
			var pos = mid+dir*Vector2(286,62)*(1-exp(-5*age))*(1+j%4*0.06)
			draw_line(pos,pos+dir*10,Color(GOLD,strength*0.8),2,true)
		panel(Rect2(mid-Vector2(270,38),Vector2(540,74)),Color("2e2640"),GOLD,20)
		label(mid+Vector2(0,9),"Évolution   •   "+ascended,29,GOLD,true,title)

func scoreboard(s) -> void:
	var center := size/2
	var ended: bool = not s.winners.is_empty()
	var heading := "Classement"
	if ended:
		var names := PackedStringArray()
		for i in s.winners: names.append("J%d" % (i+1))
		heading = "Victoire !" if game.slot in s.winners else "Victoire de "+", ".join(names)
		if s.winners.size()>1: heading = "Égalité   •   "+", ".join(names)
	panel(Rect2(center-Vector2(365,225),Vector2(730,450)),INK,GOLD,16)
	label(center-Vector2(0,164),heading,26,GOLD,true,title)
	if ended and game.slot in s.winners: crown(center-Vector2(0,269))
	for j in 5: label(center+Vector2(-246+j*125,-103),["Classe","Couronnes","Niveau","Kills","XP"][j],15,DIM,true)
	var rows = s.players.duplicate()
	rows.sort_custom(func(a,b): return [a.wins,a.kills,a.total]>[b.wins,b.kills,b.total])
	for i in 5:
		var p = rows[i]
		var cells = ["J%d  %s" % [p.id+1,Classes.LIST[p.class_id].name],p.wins,p.level,p.kills,number(p.total)]
		if p.id==game.slot: panel(Rect2(center+Vector2(-341,-84+40*i),Vector2(682,37)),Color(MINT,0.12),Color(MINT,0.4),6)
		for j in 5: label(center+Vector2(-246+j*125,-58+40*i),str(cells[j]),16,Color(game.COLORS[p.id]),true)
	if ended:
		button("back",Rect2(center+Vector2(-187,142),Vector2(180,48)),"Menu")
		if not game.online: button("again",Rect2(center+Vector2(7,142),Vector2(180,48)),"Rejouer",true)
	else: label(center+Vector2(0,170),"Relâche Tab pour revenir",15,DIM,true)

func ability_bar(s,p) -> void:
	var cx = size.x/2
	var y = size.y-102
	var charged = p.energy>=100
	var ult = Classes.ULTIMATES[p.class_id]
	var color = GOLD if charged else Color(Classes.LIST[p.class_id].color)
	var center = Vector2(cx,y)
	var rect = Rect2(cx-150,y-29,300,58)
	panel(rect,INK,color,12)
	if charged:
		var breath = 0.5+0.5*sin(game.elapsed*5)
		panel(rect.grow(3+2*breath),Color(GOLD,0.04),Color(GOLD,0.55*breath),14)
		for j in 12:
			var f = fmod(game.elapsed*0.87+j*0.24,1)
			draw_circle(center+Vector2(fmod(j*87,298)-149,-27-f*25),2.0,Color(GOLD,sin(PI*f)))
	panel(Rect2(cx-138,y-18,36,36),color,INK,7)
	label(center+Vector2(-120,6),"R",19,INK,true)
	label(center+Vector2(-88,-1),ult[0],17,IVORY,false,title)
	label(center+Vector2(108,-1),"PRÊT" if charged else "%d %%" % p.energy,14,color,true)
	bar(center+Vector2(-88,9),220,5,p.energy/100.0,color)
	if rect.has_point(get_local_mouse_position()):
		panel(Rect2(cx-213,y-111,426,73),INK,color)
		draw_multiline_string(font,Vector2(cx-196,y-82),ult[1],HORIZONTAL_ALIGNMENT_CENTER,392,15,2,IVORY,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)
	if s.time-p.ult_time<1.1 and s.time>=0 and p.pos.length()<=s.zone and not (s.time>=s.zone_start-5 and s.time<s.zone_start):
		var name = ult[0].to_upper()
		panel(Rect2(cx-135,74,270,42),INK,GOLD,14)
		label(Vector2(cx,102),name,19,GOLD,true,title)
	var slot = 0
	for rune in game.catalog.data.runes:
		if not p.ranks.has(rune.id): continue
		var point = Vector2(41+(slot%6)*45,344+floori(slot/6.0)*44)
		draw_circle(point,21,INK)
		icon(point,rune.id,Color("ffab8b"),18)
		if point.distance_to(get_local_mouse_position())<=20:
			panel(Rect2(18,415,304,139),INK,GOLD)
			label(Vector2(36,448),rune.name,18,GOLD,false,title)
			draw_multiline_string(font,Vector2(36,477),rune.text,HORIZONTAL_ALIGNMENT_LEFT,267,15,4,IVORY,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)
		slot += 1

func _draw() -> void:
	buttons.clear()
	if game==null: return
	var s = game.state
	if s.is_empty():
		menu()
		return
	var p = s.players[game.slot]
	if game.practice and clean_view and not game.overlay: return
	var cx = size.x/2
	var cy = size.y/2
	if s.intermission and not game.overlay:
		draw_cards(s,p)
		if stats_open:
			buttons.clear()
			scoreboard(s)
		return
	if not s.intermission:
		last_selected = ""
		previous_evolutions = p.evolved.size()
		ascended_at = -5.0
	if not s.winners.is_empty():
		draw_rect(Rect2(Vector2.ZERO,size),Color("090d20a6"))
		scoreboard(s)
		return
	world(s)
	map_widget(s)
	panel(Rect2(18,20,293,117),INK,EDGE)
	label(Vector2(35,51),"%s  •  Niv. %d" % [Classes.LIST[p.class_id].name,p.level],17,IVORY,false,title)
	label(Vector2(249,49),"%d vict." % p.wins,16,GOLD)
	bar(Vector2(35,65),256,10,p.hp/p.max_hp,MINT)
	bar(Vector2(35,82),256,5,p.xp/100.0,GOLD)
	label(Vector2(35,116),"%d / %d PV" % [ceili(p.hp),p.max_hp],15,MINT)
	label(Vector2(188,116),"%d / 100 XP" % p.xp,15,GOLD)
	var left := maxi(0,ceili(s.duration-s.time))
	if game.practice:
		panel(Rect2(cx-228,20,456,46),INK,EDGE)
		label(Vector2(cx,50),"Essai libre     •     T   Changer de classe     •     H   Interface",16,GOLD,true)
	else:
		panel(Rect2(cx-178,20,356,46),INK,EDGE)
		label(Vector2(cx,50),"Round %d / %d     •     %02d:%02d     •     %d en lice" % [s.number,s.rounds,left/60,left%60,s.players.filter(func(q): return not q.dead).size()],18,IVORY,true)
	if p.choices>0 and s.winners.is_empty():
		label(Vector2(30,302),"%d choix après le round" % p.choices if s.number<s.rounds else "Dernier round",16,GOLD)
	if not game.overview and not p.dead and s.time>=s.zone_start and p.pos.length()>s.zone:
		draw_rect(Rect2(Vector2.ZERO,size),Color(1,0.2,0.1,0.12))
		panel(Rect2(cx-159,77,318,38),INK,RED)
		label(Vector2(cx,102),"Hors zone ! Rejoins le centre",18,RED,true)
		var d = -Vector2(p.pos.x,p.pos.y*0.75).normalized()
		var a = Vector2(cx,cy)+d*95
		draw_colored_polygon(PackedVector2Array([a+d*22,a+d.orthogonal()*11,a-d.orthogonal()*11]),GOLD)
	elif not p.dead and s.time>=s.zone_start-5 and s.time<s.zone_start:
		label(Vector2(cx,100),"La zone se resserre dans %d s" % ceili(s.zone_start-s.time),19,RED,true)
	button("pause",Rect2(size.x-254,22,42,38),"Ⅱ")
	if s.ores.size()>10:
		var core = s.ores[10]
		panel(Rect2(size.x-202,214,184,30),INK,EDGE)
		label(Vector2(size.x-110,235),"Filon central   "+("%d s" % ceili(core) if core>0 else "•   prêt"),14,GOLD,true)
		if core>0 and core<=5 and s.time-p.ult_time>=1.1 and p.pos.length()<=s.zone: label(Vector2(cx,102),"Filon central dans %d s" % ceili(core),20,GOLD,true)
	for i in 3:
		var y = 148+42*i
		if i>=p.equipped.size():
			panel(Rect2(18,y,211,37),Color("10162b9c"),Color("7385a390"),7)
			label(Vector2(30,y+24),"+   Sort automatique %d" % i,14,DIM)
			continue
		var id = p.equipped[i]
		panel(Rect2(18,y,293,37),INK,EDGE,7)
		label(Vector2(30,y+24),spell_text(p,id),14,GOLD if id in p.evolved else IVORY)
		label(Vector2(286,y+24),"%.1f" % p.cd[id] if p.cd[id]>0 else "✓",14,MINT,true)
		if Rect2(18,y,293,37).has_point(get_local_mouse_position()) and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			spell_info(p,id)
	if s.countdown>0:
		label(Vector2(cx,cy-101),str(ceili(s.countdown)),60,IVORY,true,title)
		label(Vector2(cx,cy+105),"Dernier en vie   •   Une seule chance",19,GOLD,true)
	elif p.dead:
		panel(Rect2(cx-204,size.y-117,408,52),INK,EDGE)
		label(Vector2(cx,size.y-84),"Éliminé   •   V pour changer de caméra",18,GOLD,true)
	if not p.dead:
		ability_bar(s,p)
		var y = size.y-56
		panel(Rect2(cx-452,y-9,904,50),INK,EDGE)
		var keys = [["ZQSD","Bouger"],["Maj","Marcher"],["Espace","Saut"],["E","Roulade"],["Clic","Tirer"],["F","Extraire"],["C","Carte"],["Tab","Scores"]]
		var x = cx-432
		for k in keys:
			label(Vector2(x,y+20),k[0],14,MINT)
			x += font.get_string_size(k[0],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+7
			label(Vector2(x,y+20),k[1],14,IVORY)
			if k[0]=="E":
				bar(Vector2(x,y+25),53,3,1-p.charge/1.15,GOLD)
				if p.ranks.has("reserve"): bar(Vector2(x,y+30),53,2,1-p.spare,MINT)
			x += font.get_string_size(k[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+41
	if stats_open: scoreboard(s)
	if game.overlay:
		buttons.clear()
		draw_rect(Rect2(Vector2.ZERO,size),Color("080f25a9"))
		panel(Rect2(cx-279,cy-165,558,330),INK,GOLD)
		label(Vector2(cx,cy-105),"Partie en cours" if game.online else "Pause",31,IVORY,true,title)
		label(Vector2(cx,cy-56),"Vise à la souris et maintiens le clic gauche pour tirer.",17,DIM,true)
		label(Vector2(cx,cy-24),"E ou clic droit pour rouler. Maintiens F près d’un filon.",17,DIM,true)
		label(Vector2(cx,cy+8),"R pour l’ultime. F11 plein écran. M son "+("coupé" if game.audio.muted else "activé"),17,DIM,true)
		label(Vector2(cx,cy+39),"I   •   Effets "+("atténués" if game.fx.gentle else "complets")+("   /   Quitter ferme le salon si tu héberges." if game.online else ""),15,GOLD,true)
		button("back",Rect2(cx-205,cy+75,193,51),"Retour au menu" if game.practice else "Quitter la partie")
		button("pause",Rect2(cx+12,cy+75,193,51),"Reprendre",true)
