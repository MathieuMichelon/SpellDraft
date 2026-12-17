extends "res://ffa/effects.gd"

const DIM := Color("aebfd8")
const EDGE := Color("495873")
const DESCRIPTIONS := ["Vague au ras du sol","Arc au corps à corps","Disque à ricochets","Tir en ligne droite"]
var buttons := {}
var address := LineEdit.new()
var network := false
var visible_token := -1
var stats_open := false

func _ready() -> void:
	super()
	add_child(address)
	address.placeholder_text = "Adresse IP de l’hôte"
	address.alignment = HORIZONTAL_ALIGNMENT_CENTER
	address.size = Vector2(225,45)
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
	if event.keycode==KEY_F11:
		var win := get_window()
		win.mode = Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if game.state.is_empty():
		if event.keycode==KEY_ESCAPE: game.back()
		elif not game.online:
			if event.keycode==KEY_ENTER: press("join" if network else "play")
			if not address.has_focus() and event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:
				game.weapon = event.keycode-KEY_1
		return
	if event.keycode==KEY_ESCAPE:
		if not game.state.winners.is_empty(): game.back()
		else: press("pause")
		return
	if game.overlay or not game.state.winners.is_empty(): return
	var p = game.state.players[game.slot]
	match event.keycode:
		KEY_SPACE: game.jump = true
		KEY_E: game.roll = true
		KEY_C:
			game.overview = not game.overview
			game.camera_snap = true
		KEY_V:
			if p.lives==0: game.watch_next()
		KEY_T: game.folded = not game.folded
		KEY_1,KEY_2,KEY_3,KEY_4:
			var index = event.keycode-KEY_1
			if not p.dead and not game.folded and p.offer.size()>index: game.select_card(p.offer[index])

func press(id: String) -> void:
	match id:
		"play": game.solo()
		"network":
			network = not network
			address.visible = network
			game.status = ""
		"host": game.host()
		"join": game.join_room(address.text.strip_edges())
		"ores": game.ores = not game.ores
		"mobs": game.monsters_on = not game.monsters_on
		"back":
			address.hide()
			network = false
			stats_open = false
			game.back()
		"pause": game.overlay = not game.overlay
		"again":
			game.back()
			game.solo()
		"fold": game.folded = not game.folded
		"reroll": game.select_card("reroll")
		_:
			if id.begins_with("spell"): game.weapon = int(id.right(1))
			if id.begins_with("pick/"): game.select_card(id.get_slice("/",1))

func glyph(pos: Vector2, id: int, color: Color) -> void:
	draw_circle(pos,22,Color("111c33"))
	match id:
		0:
			for i in 3:
				var p = pos+Vector2(0,-10+i*7)
				draw_polyline(PackedVector2Array([p+Vector2(-12,5),p+Vector2(0,-2),p+Vector2(12,5)]),color,2.4,true)
		1:
			for i in 4: draw_line(pos+Vector2(i*5-8,-10),pos+Vector2(i*5-8,3),color,3,true)
			draw_polyline(PackedVector2Array([pos+Vector2(-11,1),pos+Vector2(-5,10),pos+Vector2(6,10),pos+Vector2(11,1)]),color,3,true)
		2:
			draw_arc(pos,11,0,TAU,24,color,3,true)
			draw_line(pos+Vector2(-15,8),pos+Vector2(15,-8),color,2,true)
		3:
			for i in [-1,0,1]:
				var p = pos+Vector2.ONE*4*i
				draw_line(p-Vector2(9,-9),p+Vector2(9,-9),color,3 if i==0 else 1,true)

func menu() -> void:
	var x := size.x*0.5-577
	var y := (size.y-720)/2
	var shade := Color("0a1022e8")
	var clear := Color("0a102200")
	var limit := size.x*0.45
	draw_rect(Rect2(0,0,limit,size.y),shade)
	draw_polygon(PackedVector2Array([Vector2(limit,0),Vector2(size.x*0.7,0),Vector2(size.x*0.7,size.y),Vector2(limit,size.y)]),PackedColorArray([shade,clear,clear,shade]))
	label(Vector2(x,y+76),"G5     /     LA CARRIÈRE                         FFA   •   5 MAGES",15,MINT)
	label(Vector2(x,y+155),"SpellDraft",70,IVORY,false,title)
	label(Vector2(x,y+192),"Trois vies par mage. Le dernier en lice gagne.",20,DIM)
	label(Vector2(x,y+251),"Choisis ton attaque",25,GOLD,false,title)
	for i in 4:
		var rect = Rect2(x+(i%2)*265,y+273+floori(i/2.0)*91,252,79)
		var selected: bool = game.weapon==i
		if not game.online: buttons["spell"+str(i)] = rect
		var focus = rect.has_point(get_local_mouse_position()) and not game.online
		panel(rect,Color("1a4152") if selected else (Color("293654") if focus else INK),MINT if selected else (GOLD if focus else EDGE))
		glyph(rect.position+Vector2(37,39),i,MINT if selected else GOLD)
		label(rect.position+Vector2(73,33),game.catalog.data.spells[i].name,21,IVORY,false,title)
		label(rect.position+Vector2(73,58),DESCRIPTIONS[i],15,MINT if selected else DIM)
	var spell = game.catalog.data.spells[game.weapon]
	label(Vector2(x,y+472),"%d dégâts     •     %s s entre deux tirs     •     %s m de portée" % [spell.damage,str(spell.interval_s),str(spell.params.range)],16,IVORY)
	address.visible = network and not game.online
	if game.online:
		label(Vector2(x,y+530),game.status,19,MINT)
		button("back",Rect2(x,y+566,270,48),"Quitter le salon")
	else:
		button("ores",Rect2(x,y+495,158,37),"Minerais   "+("OUI" if game.ores else "NON"),false,14)
		button("mobs",Rect2(x+169,y+495,158,37),"Monstres   "+("OUI" if game.monsters_on else "NON"),false,14)
		if network:
			button("host",Rect2(x,y+553,140,45),"Héberger",true)
			address.position = Vector2(x+152,y+553)
			button("join",Rect2(x+389,y+553,128,45),"Rejoindre")
			button("network",Rect2(x,y+612,140,38),"Retour")
			label(Vector2(x+156,y+637),game.status if game.status!="" else "Réseau privé   •   5 joueurs requis",15,DIM)
		else:
			button("play",Rect2(x,y+560,293,59),"Jouer avec 4 bots",true,20)
			button("network",Rect2(x+307,y+560,210,59),"Partie en réseau",false,18)
			label(Vector2(x,y+656),game.status if game.status!="" else "Clic gauche maintenu pour tirer    •    F11 pour le plein écran",15,DIM)

func map_widget(s) -> void:
	var c := Vector2(size.x-110,114)
	panel(Rect2(c-Vector2(92,92),Vector2(184,184)),INK,EDGE,22)
	var border := PackedVector2Array()
	for v in game.terrain.vertices: border.append(c+v*1.72)
	border.append(border[0])
	draw_polyline(border,Color("819bbd"),1.5,true)
	for v in game.terrain.covers: draw_circle(c+v*1.72,3,EDGE)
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

func draw_cards(p) -> void:
	if visible_token!=p.token:
		visible_token = p.token
		game.folded = false
	var cx := size.x/2
	if game.folded:
		button("fold",Rect2(cx-125,size.y-135,250,42),"T   •   %d choix en attente" % p.choices,true)
		return
	var y := size.y-209
	var start = cx-p.offer.size()*144
	panel(Rect2(start,y-50,288*p.offer.size()-8,46),INK,EDGE)
	label(Vector2(start+16,y-20),"Niveau %d   /   Choisis une carte" % p.level,18,GOLD)
	button("fold",Rect2(start+p.offer.size()*288-158,y-44,140,34),"Réduire   T",false,14)
	if p.rerolls>0: button("reroll",Rect2(start+p.offer.size()*288-317,y-44,150,34),"Relancer   × %d" % p.rerolls,false,14)
	for i in p.offer.size():
		var id = p.offer[i]
		var card = game.catalog.cards[id]
		var rect = Rect2(start+i*288,y,280,139)
		var at = rect.position
		buttons["pick/"+id] = rect
		var tint := MINT
		var category := "STATISTIQUE"
		var detail: String
		if id in game.catalog.spells:
			category = "NOUVEAU SORT AUTO"
			detail = ["Vise le plus proche ennemi.","Frappe les ennemis proches.","Brûle les ennemis au contact.","Laisse des pièges au sol.","Un orbe tourne autour de toi.","Repousse par une onde basse."][game.catalog.data.spells.find(card)-4]
			tint = Color("c7abff")
		elif "field" in card:
			var spell = id.get_slice("_",0)
			category = game.catalog.spells[spell].name.to_upper()+"   •   NIV. "+str(game.catalog.level(p,spell)+1)
			detail = "+%s %s   •   rang %d/%d" % [str(card.step),card.unit,p.ranks.get(id,0)+1,card.max_rank]
			tint = GOLD
		else:
			detail = card.text
			for spell in p.equipped:
				var evo = game.catalog.spells[spell].evolution
				if evo.stat==id and id not in p.ranks: category = "POUR "+evo.name.to_upper()
		panel(rect,Color("25364d") if rect.has_point(get_local_mouse_position()) else INK,tint)
		label(at+Vector2(16,25),"%d    %s" % [i+1,category],13,tint)
		label(at+Vector2(16,55),card.name,21,IVORY,false,title)
		draw_multiline_string(font,at+Vector2(16,80),detail,HORIZONTAL_ALIGNMENT_LEFT,248,14,4,DIM,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)

func scoreboard(s) -> void:
	var center := size/2
	var ended: bool = not s.winners.is_empty()
	var heading := "Classement"
	if ended:
		var names := PackedStringArray()
		for i in s.winners: names.append("Mage %d" % (i+1))
		heading = "Victoire !" if game.slot in s.winners else "Victoire de "+", ".join(names)
		if s.winners.size()>1: heading = "Égalité   •   "+", ".join(names)
	panel(Rect2(center-Vector2(365,225),Vector2(730,450)),INK,GOLD,16)
	label(center-Vector2(0,164),heading,26,GOLD,true,title)
	for j in 5: label(center+Vector2(-246+j*125,-103),["Mage","Vies","Niveau","Kills","XP"][j],15,DIM,true)
	var rows = s.players.duplicate()
	rows.sort_custom(func(a,b): return [a.lives,a.kills,a.total]>[b.lives,b.kills,b.total])
	for i in 5:
		var p = rows[i]
		var cells = ["J%d  %s" % [p.id+1,"(toi)" if p.id==game.slot else ("bot" if s.bots[p.id] else "")],p.lives,p.level,p.kills,snappedf(p.total,0.1)]
		for j in 5: label(center+Vector2(-246+j*125,-58+40*i),str(cells[j]),18,Color(game.COLORS[p.id]),true)
	if ended:
		button("back",Rect2(center+Vector2(-187,142),Vector2(180,48)),"Menu")
		if not game.online: button("again",Rect2(center+Vector2(7,142),Vector2(180,48)),"Rejouer",true)
	else: label(center+Vector2(0,170),"Relâche Tab pour revenir",15,DIM,true)

func _draw() -> void:
	buttons.clear()
	if game==null: return
	var s = game.state
	if s.is_empty():
		menu()
		return
	var p = s.players[game.slot]
	var cx = size.x/2
	var cy = size.y/2
	world(s)
	map_widget(s)
	panel(Rect2(18,20,293,117),INK,EDGE)
	label(Vector2(35,51),"Mage %d   •   Niv. %d" % [p.id+1,p.level],20,IVORY,false,title)
	label(Vector2(230,49),"%d vies" % p.lives,16,GOLD)
	bar(Vector2(35,65),256,10,p.hp/p.max_hp,MINT)
	bar(Vector2(35,82),256,5,p.xp/100.0,GOLD)
	label(Vector2(35,116),"%d / %d PV" % [ceili(p.hp),p.max_hp],15,MINT)
	label(Vector2(188,116),"%d / 100 XP" % p.xp,15,GOLD)
	var left := maxi(0,ceili(600-s.time))
	panel(Rect2(cx-140,20,280,46),INK,EDGE)
	label(Vector2(cx,50),"%02d:%02d     •     %d en lice     •     %d kills" % [left/60,left%60,s.players.filter(func(q): return q.lives>0).size(),p.kills],17,IVORY,true)
	button("pause",Rect2(size.x-254,22,42,38),"Ⅱ")
	if s.ores.size()>10:
		var core = s.ores[10]
		panel(Rect2(size.x-202,214,184,30),INK,EDGE)
		label(Vector2(size.x-110,235),"Filon central   "+("%d s" % ceili(core) if core>0 else "•   prêt"),14,GOLD,true)
		if core>0 and core<=5: label(Vector2(cx,102),"Filon central dans %d s" % ceili(core),20,GOLD,true)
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
	if not s.winners.is_empty():
		scoreboard(s)
		return
	if s.countdown>0:
		label(Vector2(cx,cy-101),str(ceili(s.countdown)),60,IVORY,true,title)
		label(Vector2(cx,cy+105),"Dernier mage en vie   •   3 vies chacun",19,GOLD,true)
	elif p.dead:
		panel(Rect2(cx-204,size.y-117,408,52),INK,EDGE)
		label(Vector2(cx,size.y-84),"Retour dans %.1f s" % maxf(0,p.respawn_at-s.time) if p.lives>0 else "Spectateur   •   V pour changer de mage",18,GOLD,true)
	elif not p.offer.is_empty() and not game.overlay:
		draw_cards(p)
	if not p.dead:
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
		draw_rect(Rect2(Vector2.ZERO,size),Color("080f25a9"))
		panel(Rect2(cx-279,cy-165,558,330),INK,GOLD)
		label(Vector2(cx,cy-105),"Partie en cours" if game.online else "Pause",31,IVORY,true,title)
		label(Vector2(cx,cy-56),"Vise à la souris et maintiens le clic gauche pour tirer.",17,DIM,true)
		label(Vector2(cx,cy-24),"E ou clic droit pour rouler. Maintiens F près d’un filon.",17,DIM,true)
		label(Vector2(cx,cy+8),"T réduit les cartes. F11 active le plein écran.",17,DIM,true)
		if game.online: label(Vector2(cx,cy+42),"Quitter en tant qu’hôte ferme la partie.",15,GOLD,true)
		button("back",Rect2(cx-205,cy+75,193,51),"Quitter la manche")
		button("pause",Rect2(cx+12,cy+75,193,51),"Reprendre",true)
