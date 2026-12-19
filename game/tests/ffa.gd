extends SceneTree

var game
var failed := false
var capture := false

func _initialize() -> void:
	call_deferred("exercise")

func check(value: bool, test: String) -> void:
	if not value:
		push_error(test)
		failed = true
	else: print("OK  ",test)

func shot(file: String) -> void:
	if not capture: return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/"+file+".png"))

func builds() -> void:
	var d = game.catalog
	var p = {"level":1,"choices":29,"dead":false}
	d.setup(p,"onde")
	for id in ["onde_count","onde_count","onde_damage","onde_damage","onde_width"]: d.acquire(p,id)
	var v = d.params(p,"onde")
	check(v.count==3 and v.damage==23 and is_equal_approx(v.width,3.2) and not v.evo,"Faille 6")
	d.deal(p)
	var token = p.token
	check("area" in p.offer and d.submit(p,token,"reroll") and "area" in p.offer and not d.submit(p,token,"area"),"Offre garantie et jeton unique")
	d.acquire(p,"area")
	v = d.params(p,"onde")
	check(v.evo and is_equal_approx(v.width,3.456),"Ressac")
	d.setup(p,"poing")
	for i in 3: d.acquire(p,"hp")
	for i in 4: d.acquire(p,"poing_haste")
	d.acquire(p,"poing_range")
	check(p.hp==180 and d.params(p,"poing").damage==23,"Colosse")
	for i in 3: d.acquire(p,"hp")
	check(p.hp==240 and d.params(p,"poing").damage==29,"Recalcul sans cumul")
	d.acquire(p,"roche")
	for i in 3: d.acquire(p,"roche_count")
	for i in 2: d.acquire(p,"roche_damage")
	d.acquire(p,"power")
	v = d.params(p,"roche")
	check(v.evo and v.count==4 and roundi(v.damage)==37 and roundi(v.damage*0.4)==15,"Éruption")
	for i in 2:
		d.acquire(p,"haste")
		d.acquire(p,"roche_haste")
	v = d.params(p,"roche")
	check(is_equal_approx(v.interval,3.55/1.4) and is_equal_approx(v.delay,0.95),"Cadence et annonce")
	for i in 60:
		p = {"level":1,"choices":0,"dead":false}
		game.Classes.apply(d,p,game.Classes.preset(i%5))
		for j in range(2,31):
			p.level = j
			p.choices = 1
			d.deal(p)
			var unique := {}
			for id in p.offer: unique[id] = true
			assert(unique.size()==3+d.stat(p,"luck"))
			for id in p.offer:
				if "role" in d.cards[id]: assert(id not in p.ranks and int(d.cards[id].role) in [-1,p.class_id])
			assert(j<=18 or not p.offer.has("growth"))
			assert(j!=2 or p.offer.any(func(id):return d.spells.has(id)))
			assert(d.submit(p,p.token,d.pick(p.offer)))
			assert(p.equipped.size()<=3)
	check(true,"60 builds jusqu’au niveau 30")

func exercise() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	game = load("res://ffa/quarry.tscn").instantiate()
	root.add_child(game)
	game.ui.set_process_input(false)
	await process_frame
	await shot("accueil")
	builds()
	for role in 5:
		var list = game.Classes.LIST[role].pool
		for a in 6:
			for b in range(a+1,7):
				for c in range(b+1,8):
					var choices = [list[a],list[b],list[c]]
					assert(game.Classes.valid(role,choices))
					var sample = {"level":1}
					game.Classes.apply(game.catalog,sample,{"class_id":role,"picks":choices})
					assert(sample.equipped.size()<=3)
					game.catalog.deal(sample)
					var rare = sample.offer.filter(func(id):return "role" in game.catalog.cards[id])
					if rare.size()!=1 or rare.front() in choices or int(game.catalog.cards[rare.front()].role) not in [-1,role]:
						check(false,"Rune absente ou invalide au premier niveau, offre "+str(sample.offer))
						quit(1)
						return
	check(not game.Classes.valid(0,["area","area","power"]) and not game.Classes.valid(4,["hp","power","crit"]),"280 départs et rejet des doublons ou cartes étrangères")
	for role in 5:
		game.ui.press("role"+str(role))
		game.ui.press("build")
		game.ui.press("preset")
		await process_frame
		if role==4: await shot("rodeur")
		game.ui.press("classes")
	game.ui.press("role3")
	await process_frame
	await shot("bastion")
	game.ui.press("role0")
	game.ui.press("build")
	game.ui.press("play")
	check(game.state.is_empty(),"Trois cartes obligatoires")
	await process_frame
	for key in game.Classes.preset(0).picks:
		game.ui.press("start/"+key)
		check(key in game.picks,"Sélection de "+key)
		await process_frame
	check(game.picks.size()==3,"Sélection de trois cartes par l’interface")
	if failed:
		quit(1)
		return
	for i in 45: await process_frame
	await shot("arsenal")
	game.ui.press("play")
	game.set_physics_process(false)
	var sim = game.sim
	sim.bots.fill(false)
	var p = sim.model.roster[0]
	await physics_frame
	sim.countdown = 0
	sim.tick(1.0/60)
	game.state = sim.snapshot()
	await process_frame
	await shot("depart")
	game.overview = true
	game.camera_snap = true
	await process_frame
	await shot("plan")
	game.overview = false
	game.camera_snap = true
	p.pos = sim.terrain.ore[0]
	sim.controls[0].mine = true
	for i in 74:
		await physics_frame
		sim.tick(1.0/60)
	check(p.xp==50 and sim.model.resources["ore:0"]>sim.now,"Extraction et collecte")
	sim.grant(0,50)
	sim.tick(1.0/60)
	game.state = sim.snapshot()
	await process_frame
	check(p.choices==1 and p.offer.is_empty() and not sim.choose(0,p.token,"hp"),"Aucun draft en combat")
	p.pos = sim.terrain.camps[0]+Vector2(0,3.6)
	sim.controls[0].mine = false
	sim.controls[0].shoot = true
	sim.controls[0].aim = Vector2.UP
	game.camera_snap = true
	for i in 135:
		await physics_frame
		sim.tick(1.0/60)
		game.state = sim.snapshot()
		if i==10: await shot("combat")
	check(sim.mobs.slice(0,3).any(func(m):return m.hp<24),"Dégâts aux monstres")
	sim.grant(0,100)
	sim.combat.hurt(p,999,1)
	sim.controls[0].shoot = false
	sim.tick(1.0/60)
	check(p.dead and sim.model.roster[1].kills==1,"Élimination")
	sim.model.clock += 5
	sim.tick(0.01)
	check(p.dead,"Pas de retour avant le prochain round")
	for i in [2,3,4]: sim.combat.hurt(sim.model.roster[i],999,-1)
	sim.tick(0.01)
	game.state = sim.snapshot()
	await process_frame
	await shot("cartes")
	if capture: check(game.ui.buttons.has("pick/"+p.offer[0]),"Carte cliquable")
	check(game.state.intermission and p.choices>=2 and p.offer.size()==3 and sim.model.roster[1].wins==1,"Entracte, couronne et cartes d’un éliminé")
	game.confirm_round()
	check(not p.ready,"Impossible de valider avant de choisir")
	var level = p.level
	var xp = p.xp
	while p.choices>0 and not p.offer.is_empty():
		var before = p.choices
		game.ui.press("pick/"+p.offer[0])
		await process_frame
		if p.choices>=before:
			check(false,"Carte bloquée")
			break
	check(p.picked==level-1,"Tous les niveaux dépensés")
	game.state = sim.snapshot()
	await process_frame
	await shot("pret")
	for i in range(1,5): sim.auto_pick(sim.model.roster[i])
	sim.tick(60.0)
	check(sim.model.round_over,"Pas de limite de temps en solo")
	game.confirm_round()
	sim.tick(0.01)
	check(sim.model.number==2 and not p.dead and p.hp==p.max_hp and p.xp==xp and p.level==level and sim.model.resources["ore:0"]==0,"Retour, ressources et progression")
	sim.countdown = 0
	sim.model.clock = 90
	sim.tick(0.01)
	game.state = sim.snapshot()
	game.camera_snap = true
	await process_frame
	await shot("zone")
	game.overview = true
	game.camera_snap = true
	await process_frame
	await shot("frontiere")
	check(p.hp<p.max_hp and sim.model.zone()<20,"Dégâts de zone")
	game.back()
	game.solo()
	sim = game.sim
	sim.report_path = "user://test_ffa_timeout.json"
	sim.bots.fill(false)
	sim.countdown = 0
	for i in 2:
		sim.model.roster[i].pos = sim.terrain.ore[0]
		sim.controls[i].mine = true
	for i in 74:
		await physics_frame
		sim.tick(1.0/60)
	check(sim.model.roster[0].xp==50 and sim.model.roster[1].xp==0,"Concurrence sur le même minerai")
	var player = sim.model.roster[0]
	sim.consume(0,"mob:0",Vector2.ZERO)
	sim.collect()
	check(player.xp==50 and sim.orbs.size()==1,"Orbe réservé à distance")
	sim.now += 4.1
	sim.collect()
	sim.collect()
	check(player.xp==75 and sim.orbs.is_empty(),"Expiration sans double gain")
	sim.networked = true
	for n in 5:
		sim.countdown = 0
		for q in sim.model.roster: q.hp = 80
		player.hp = 100
		sim.grant(0,100)
		sim.model.clock = 120
		sim.tick(1.0/60)
		if n<4:
			sim.tick(45.1)
			check(player.picked==n+1,"Validation automatique en réseau")
	game.state = sim.snapshot()
	await process_frame
	await shot("resultat")
	check(sim.model.winners==[0] and player.wins==5,"Cinq rounds au chrono")
	for mode in 3:
		game.back()
		game.ores = mode!=2
		game.monsters_on = mode!=1
		game.solo()
		sim = game.sim
		sim.report_path = "user://test_ffa_%d.json" % mode
		sim.bots[0] = true
		sim.countdown = 0
		check(sim.mobs.size()==(0 if mode==1 else 30) and sim.ore_keys.size()==(0 if mode==2 else 11),"Sources "+str(mode))
		if "--long" in OS.get_cmdline_user_args():
			for i in 38000:
				if sim.model.ended: break
				sim.tick(1.0/60)
				if i%120==0: await physics_frame
			print("Résultat ",mode," ",sim.now," ",sim.model.winners," ",sim.model.roster.map(func(t):return [t.level,t.wins,t.kills]))
			check(sim.model.ended and sim.model.results.size()==5 and not sim.model.winners.is_empty(),"Fin de manche")
	game.back()
	quit(1 if failed else 0)
