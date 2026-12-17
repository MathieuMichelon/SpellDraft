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
	check(v.count==3 and v.damage==20 and is_equal_approx(v.width,3.2) and not v.evo,"Faille 6")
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
	check(p.hp==180 and d.params(p,"poing").damage==20,"Colosse")
	for i in 3: d.acquire(p,"hp")
	check(p.hp==240 and d.params(p,"poing").damage==26,"Recalcul sans cumul")
	d.acquire(p,"roche")
	for i in 3: d.acquire(p,"roche_count")
	for i in 2: d.acquire(p,"roche_damage")
	d.acquire(p,"power")
	v = d.params(p,"roche")
	check(v.evo and v.count==4 and roundi(v.damage)==32 and roundi(v.damage*0.4)==13,"Éruption")
	for i in 2:
		d.acquire(p,"haste")
		d.acquire(p,"roche_haste")
	v = d.params(p,"roche")
	check(is_equal_approx(v.interval,4.0/1.4) and is_equal_approx(v.delay,0.95),"Cadence et annonce")
	for i in 60:
		p = {"level":1,"choices":0,"dead":false}
		d.setup(p,d.mains[i%4])
		for j in range(2,31):
			p.level = j
			p.choices = 1
			d.deal(p)
			var unique := {}
			for id in p.offer: unique[id] = true
			assert(unique.size()==3+d.stat(p,"luck"))
			assert(j<=18 or not p.offer.has("growth"))
			assert(j!=2 or p.offer.any(func(id):return d.spells.has(id)))
			assert(d.submit(p,p.token,d.pick(p.offer)))
			assert(p.equipped.size()<=3)
	check(true,"60 builds jusqu’au niveau 30")

func exercise() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	game = load("res://ffa/quarry.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await shot("accueil")
	builds()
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
	await shot("cartes")
	check(p.choices==1 and p.offer.size()==3,"Draft réel")
	game.select_card(p.offer[0])
	check(p.choices==0,"Choix validé")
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
	sim.combat.hurt(p,999,1)
	sim.controls[0].shoot = false
	sim.tick(1.0/60)
	check(p.dead and p.lives==2 and sim.model.roster[1].kills==1,"Une vie perdue")
	sim.tick(0.01)
	sim.model.clock += 4
	sim.tick(0.01)
	check(not p.dead and p.safe_until>sim.now and p.level>=2 and p.hp==p.max_hp,"Retour protégé")
	sim.controls[0].shoot = true
	sim.tick(1.0/60)
	check(p.safe_until<=sim.now,"Fin du bouclier au tir volontaire")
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
	sim.model.clock = 600
	sim.tick(1.0/60)
	game.state = sim.snapshot()
	await process_frame
	await shot("resultat")
	check(sim.model.winners==[0],"Départage par XP")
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
			for i in 36005:
				if sim.model.ended: break
				sim.tick(1.0/60)
				if i%120==0: await physics_frame
			print("Résultat ",mode," ",sim.now," ",sim.model.winners," ",sim.model.roster.map(func(t):return [t.level,t.lives,t.kills]))
			check(sim.model.ended and not sim.model.winners.is_empty(),"Fin de manche")
	game.back()
	quit(1 if failed else 0)
