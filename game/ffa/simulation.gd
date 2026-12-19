extends RefCounted

const Round = preload("res://ffa/round.gd")
const Draft = preload("res://ffa/draft.gd")
const Terrain = preload("res://ffa/terrain.gd")
const Combat = preload("res://ffa/combat.gd")
const Classes = preload("res://ffa/classes.gd")
var networked := false
var practice := false
const TARGETS = [Vector2(0,2),Vector2(-2.2,0),Vector2(0,-2.8),Vector2(2.4,0),Vector2(4.5,-4.7)]
var break_left := 0.0
var zone_tick := 0.0
var model = Round.new()
var rule = model.rule
var terrain = Terrain.new(model.config.arena)
var draft
var combat
var bodies: Array
var mobs := []
var orbs := []
var controls := []
var bots := []
var countdown: float
var ore_keys := []
var now := 0.0
var finished := false
var report_path := "user://derniere_manche.json"

func _init(nodes: Array, loadouts: Array, robots: Array, ores: bool, monsters: bool, match_seed: int, online := false) -> void:
	networked = online
	bodies = nodes
	bots = robots
	rule.ore_enabled = ores
	rule.mobs_enabled = monsters
	model.start(match_seed)
	draft = Draft.new(model.config,match_seed+17)
	countdown = rule.countdown_s
	for i in 5:
		var p = model.roster[i]
		Classes.apply(draft,p,loadouts[i])
		bodies[i].terrain = terrain
		controls.append(neutral())
		revive(p)
	if ores:
		for i in 10: ore_keys.append("ore:"+str(i))
		ore_keys.append("core:0")
	if monsters:
		for i in 30:
			var center = terrain.camps[i/3]
			var home = center+Vector2.UP.rotated(TAU*(i%3)/3.0)*1.15
			mobs.append({"id":i+5,"home":home,"camp":center,"pos":home,"prev":home,"y":0.0,"roll":0.0,"hp":rule.mob_hp,
				"dead":false,"safe_until":0.0,"slows":[],"lock":{},"wounded":-10,"wind":0.0,"ready":0.0,"target":-1})
	combat = Combat.new(model,draft,terrain,mobs)

static func neutral() -> Dictionary:
	return {"move":Vector2.ZERO,"aim":Vector2.UP,"shoot":false,"walk":false,"mine":false,"jump":false,"roll":false,"ultimate":false}

func revive(p) -> void:
	var body = bodies[p.id]
	body.reset()
	p.pos = terrain.spawns[p.slot]
	p.prev = p.pos
	p.face = p.pos.direction_to(Vector2.ZERO)
	p.y = 0.0
	p.roll = 0.0
	p.charge = 0.0
	p.spare = 0
	p.max_hp = p.base_hp+draft.stat(p,"hp")
	p.hp = p.max_hp
	p.slows = []
	p.lock = {}
	p.wounded = -10.0
	p.leech = 0.0
	p.mining = -1
	p.progress = 0.0
	p.orbit = 0.0
	p.storm = 0
	p.combo = 0
	p.ambush = 0.0
	p.procs.clear()
	p.strike = -10.0
	p.ult_time = -10.0
	p.shield = 0.0
	p.energy = 60.0
	p.killer = -1
	body.position = Vector3(p.pos.x,0,p.pos.y)
	body.facing = Vector3(p.face.x,0,p.face.y)
	body.visible = true
	body.pivot.rotation.y = atan2(p.face.x,p.face.y)
	for spell in p.equipped:
		p.cd[spell] = 0.0 if spell==p.equipped[0] or spell=="lune" else draft.params(p,spell).interval

func choose(i: int, token: int, id: String) -> bool:
	if not model.round_over or model.ended or i<0 or i>=5: return false
	var p = model.roster[i]
	if p.ready or not draft.submit(p,token,id): return false
	p.max_hp = p.base_hp+draft.stat(p,"hp")
	return true

func grant(i: int, amount: float) -> void:
	var p = model.roster[i]
	var before = p.total
	model.grant(i,amount)
	combat.flash(p.pos,"xp",p.total-before,1)

func consume(i: int, key: String, pos: Vector2) -> void:
	if model.harvest(i,key,true):
		orbs.append({"id":i,"pos":pos,"amount":rule[key.get_slice(":",0)+"_xp"],"until":now+4.0})

func collect() -> void:
	for orb in orbs.duplicate():
		var p = model.roster[orb.id]
		if p.hp<=0 or orb.until<=now or p.pos.distance_to(orb.pos)<=3.0+draft.stat(p,"magnet"):
			grant(p.id,orb.amount)
			orbs.erase(orb)

func ore_at(pos: Vector2) -> int:
	for i in ore_keys.size():
		if model.resources[ore_keys[i]]<=now and pos.distance_to(terrain.ore[i])<=2.1: return i
	return -1

func extract(p,delta: float) -> void:
	var index = ore_at(p.pos) if controls[p.id].mine and p.hp>0 and p.wounded<now else -1
	if index!=p.mining or index==-1: p.progress = 0.0
	p.mining = index
	if index==-1: return
	p.progress += delta/(rule.core_channel_s if index==10 else rule.ore_channel_s)
	if p.progress>=0.999999:
		consume(p.id,ore_keys[index],terrain.ore[index])
		p.mining = -1
		p.progress = 0.0

func slow(t) -> float:
	var amount := 0.0
	if not t.slows.is_empty():
		t.slows = t.slows.filter(func(s): return s[1]>now)
		for s in t.slows: amount = maxf(s[0],amount)
	return 1.0-amount/100.0

func move_monster(m,delta: float) -> void:
	m.prev = m.pos
	if m.dead:
		if model.resources["mob:"+str(m.id-5)]>now: return
		m.hp = rule.mob_hp
		m.pos = m.home
		m.prev = m.home
		m.dead = false
		m.slows.clear()
		m.lock.clear()
		m.target = -1
		m.wind = 0.0
	if m.wind>0:
		if now>=m.wind:
			for p in model.roster:
				if combat.valid(m,p) and p.y<=0.65 and p.pos.distance_to(m.pos)<=1.6:
					combat.hurt(p,roundi(rule.mob_hit*combat.armor(p)),-1)
			m.wind = 0.0
			combat.flash(m.pos,"strike",1.6,0.2)
		return
	var prey = null
	var distance := INF
	for p in model.roster:
		if not combat.valid(m,p) or p.pos.distance_to(m.camp)>rule.mob_leash: continue
		var d = m.pos.distance_to(p.pos)
		if d<distance and (d<=rule.mob_aggro or p.id==m.target):
			prey = p
			distance = d
	m.target = -1 if prey==null else prey.id
	if prey!=null and distance<=1.6:
		if now>=m.ready:
			m.wind = now+0.45
			m.ready = now+1.5
		return
	var goal = m.home if prey==null else prey.pos
	if m.pos!=goal:
		var stride = minf(rule.mob_speed*delta*slow(m),m.pos.distance_to(goal))
		m.pos = terrain.clamp_point(m.pos+terrain.steer(m.pos,goal)*stride)
		if prey==null and m.pos.distance_to(goal)<0.04:
			m.pos = m.home
			m.hp = rule.mob_hp

func think(p) -> Dictionary:
	var cmd := neutral()
	var foes = combat.nearby(p,180,true)
	var goal = Vector2.ZERO if foes.is_empty() else foes.front().pos
	var weapon = p.equipped[0]
	var params = draft.params(p,weapon)
	var reach = params.range
	var near = combat.nearby(p,maxf(14.0,minf(reach,21)))
	var hunt = now>52 or (p.level>=6 and now>30) or not foes.is_empty() and p.pos.distance_to(goal)<11
	if not hunt:
		var best = 80.0
		for i in ore_keys.size():
			var d = p.pos.distance_to(terrain.ore[i])
			if model.resources[ore_keys[i]]<=now and d<best:
				best = d
				goal = terrain.ore[i]
				cmd.mine = d<=1.8
		if not near.is_empty() and p.pos.distance_to(near[0].pos)<minf(best,9):
			goal = near[0].pos
	var target = null
	if not near.is_empty(): target = near[0]
	if hunt and not foes.is_empty() and p.pos.distance_to(foes[0].pos)<maxf(13,reach): target = foes[0]
	cmd.move = terrain.steer(p.pos,goal)
	if target!=null:
		var dist = p.pos.distance_to(target.pos)
		var aim = p.pos.direction_to(target.pos)
		if dist<reach:
			# Anticiper brièvement la trajectoire, sans connaître la prochaine commande.
			var delay = params.get("windup",dist/maxf(1,params.get("speed",1)))
			var lead = (target.pos-target.prev).limit_length(0.13)*60*minf(delay,0.55)
			cmd.aim = p.pos.direction_to(target.pos+lead).rotated(sin(now*2+p.id)*0.033)
			cmd.shoot = true
			cmd.ultimate = target.id<5 and dist<([16,4,16,6,9][p.class_id])
			if dist<minf(9,reach*0.82):
				cmd.move = aim.orthogonal()*signf(sin(now+p.id))
			if reach>6 and dist<5.5 and target.id<5:
				cmd.move = -aim
				if weapon=="aiguille" and p.charge<=0 and p.ambush<=now:
					cmd.roll = true
			if weapon=="aiguille" and (cmd.roll or p.roll>0): cmd.shoot = false
		if dist<3.0 and model.rng.randf()<0.008: cmd.jump = true
		if reach<=6 and target.id<5 and dist>reach and dist<7.0 and p.charge<=0:
			cmd.move = aim
			cmd.roll = true
		elif dist>7 and model.rng.randf()<0.004: cmd.roll = true
	if cmd.mine: cmd.move = Vector2.ZERO
	if p.pos.length()>maxf(0.7,model.zone()-1.8):
		cmd.mine = false
		cmd.move = terrain.steer(p.pos,Vector2.ZERO)
	return cmd

func move_player(p, delta: float) -> void:
	if bots[p.id]: controls[p.id] = think(p)
	var cmd = controls[p.id]
	var body = bodies[p.id]
	if cmd.shoot or (cmd.mine and ore_at(p.pos)>=0): p.safe_until = now
	body.position = Vector3(p.pos.x,p.y,p.pos.y)
	body.pace = (1.0+draft.stat(p,"speed")/100)*slow(p)
	body.agility = 1.0+draft.stat(p,"roll")/100
	body.reserve = p.ranks.has("reserve")
	body.double_jump = p.ranks.has("jump")
	if cmd.jump: body.jump_buffer = 0.14
	if cmd.roll: body.roll_buffer = 0.12
	cmd.jump = false
	cmd.roll = false
	var before = p.roll
	var altitude = p.y
	var direction = Vector3(cmd.move.x,0,cmd.move.y)
	body.step(delta,direction,cmd.walk)
	p.prev = p.pos
	p.pos = Vector2(body.position.x,body.position.z)
	p.y = body.position.y
	if p.ranks.has("crater") and altitude>0 and p.y<=0.001 and p.procs.get("jump",false):
		combat.blast(p,p.pos,16,4)
		p.procs.jump = false
	if p.y>0.5: p.procs.jump = true
	p.roll = body.roll_left
	p.charge = body.cooldown
	p.spare = body.extra_charge
	p.face = Vector2(body.facing.x,body.facing.z)
	if cmd.shoot and p.roll<=0:
		p.face = cmd.aim
		body.pivot.rotation.y = atan2(p.face.x,p.face.y)
	if p.safe_until<=now: combat.roll_effects(p,before)
	if now-p.wounded>=3:
		p.hp = minf(p.max_hp,p.hp+delta*draft.stat(p,"regen"))

func settle(delta: float) -> void:
	var batch := {}
	for m in mobs:
		if not m.dead and m.hp<=0:
			m.dead = true
			consume(m.killer,"mob:"+str(m.id-5),m.pos)
	for p in model.roster:
		if p.dead: continue
		extract(p,delta)
		if p.hp<=0:
			batch[p.id] = p.killer
			combat.flash(p.pos,"fall",p.id,0.85)
			controls[p.id] = neutral()
			p.mining = -1
			p.progress = 0.0
			p.slows.clear()
			p.lock.clear()
			bodies[p.id].visible = false

	collect()
	if not batch.is_empty():
		for source in batch.values():
			if source>=0:
				var killer = model.roster[source]
				var value = rule.kill_xp*(1.0+0.1*killer.growth)
				combat.flash(killer.pos,"xp",value,1)
		model.deaths(batch)
		combat.hazards = combat.hazards.filter(func(h): return not batch.has(h.owner))
		combat.satellites = combat.satellites.filter(func(s): return not batch.has(s[0]))
	if batch.size()>0 or now>=rule.finish_s:
		# Encaisser aussi les orbes en transit du survivant avant le départage.
		if now>=rule.finish_s or model.roster.filter(func(p): return not p.dead).size()<=1:
			for orb in orbs: grant(orb.id,orb.amount)
			orbs.clear()
			model.finish_if_needed(batch)
			if model.round_over: finish_round()

func auto_pick(p) -> void:
	while p.choices>0:
		var pick = draft.pick(p.offer)
		for id in p.offer:
			if id in draft.spells: pick = id
		if not choose(p.id,p.token,pick): return
	p.ready = true

func finish_round() -> void:
	combat.hazards.clear()
	combat.events.clear()
	combat.satellites.clear()
	if model.ended:
		finished = true
		report()
		return
	break_left = rule.draft_s if networked else -1
	for p in model.roster:
		if p.choices>0: draft.deal(p)
		if bots[p.id]: auto_pick(p)

func confirm(i: int, number: int) -> void:
	if not model.round_over or model.ended or number!=model.number: return
	if model.roster[i].choices==0: model.roster[i].ready = true

func next_round() -> void:
	model.begin_round()
	now = 0.0
	countdown = rule.countdown_s
	zone_tick = 0.0
	break_left = 0.0
	for p in model.roster:
		controls[p.id] = neutral()
		revive(p)
	for m in mobs:
		m.dead = true
		move_monster(m,0.0)
		m.ready = 0.0
		m.wounded = -10.0
		m.wind = 0.0
		m.target = -1
	combat.begin(0.0)

func make_training_room() -> void:
	practice = true
	countdown = 0
	rule.finish_s = 99999999.0
	rule.zone_start = 100000000.0
	rule.zone_end = rule.zone_start+1.0
	for p in model.roster:
		p.energy = 100.0
		p.pos = TARGETS[p.id]
		p.prev = p.pos
		body_at_target(p)
		if p.id>0:
			p.max_hp = 240.0
			p.hp = p.max_hp

func body_at_target(p) -> void:
	var body = bodies[p.id]
	body.position = Vector3(p.pos.x,0,p.pos.y)
	p.face = Vector2.UP if p.id==0 else p.pos.direction_to(TARGETS[0])
	body.facing = Vector3(p.face.x,0,p.face.y)
	body.pivot.rotation.y = atan2(p.face.x,p.face.y)

func tick(delta: float) -> void:
	if model.ended: return
	if model.round_over:
		if networked: break_left = maxf(0,break_left-delta)
		for p in model.roster:
			if not p.ready and (bots[p.id] or (networked and break_left==0)): auto_pick(p)
		if model.roster.all(func(p): return p.ready): next_round()
		return
	if countdown>0:
		countdown = maxf(0,countdown-delta)
		return
	model.clock = minf(rule.finish_s,model.clock+delta)
	now = model.clock
	combat.begin(delta)
	for p in model.roster:
		if not p.dead: move_player(p,delta)
	for m in mobs: move_monster(m,delta)
	for p in model.roster:
		if practice and p.id>0: continue
		if not p.dead:
			var cmd = controls[p.id]
			if practice: p.energy = clampf((now-p.ult_time)*100/2.5,0,100)
			combat.charge(p,cmd.ultimate,cmd.get("ult_aim",cmd.aim))
			cmd.erase("ult_aim")
			cmd.ultimate = false
			combat.tick_spells(p,cmd.shoot,cmd.aim)
	combat.advance()
	if practice:
		for q in model.roster.slice(1):
			if q.hp<=0 or (now-q.wounded>=3 and (q.hp<q.max_hp or q.pos!=TARGETS[q.id])):
				if q.hp<=0: combat.flash(q.pos,"fall",q.id,0.85)
				q.hp = q.max_hp
				q.pos = TARGETS[q.id]
				q.prev = q.pos
				q.lock.clear()
				body_at_target(q)
		return
	if now>=rule.zone_start and now>=zone_tick:
		zone_tick = now+0.5
		for p in model.roster:
			if not p.dead and p.hp>0 and p.pos.length()>model.zone():
				combat.hurt(p,roundi(5+22*pow(now/rule.finish_s,4)),-1)
	settle(delta)

func report() -> void:
	var rows := []
	for p in model.roster:
		rows.append({"mage":p.id+1,"classe":Classes.LIST[p.class_id].name,"bot":bots[p.id],"kills":p.kills,
			"xp":p.total,"level":p.level,"wins":p.wins,"spectator_s":p.spectated,"pvp_share":p.pvp/maxf(p.total,1),
			"first_duel_level":p.duel,"upgrades":p.ranks,"spells":p.equipped})
	var file = FileAccess.open(report_path,FileAccess.WRITE)
	if file: file.store_string(JSON.stringify({"rounds":model.results,"winners":model.winners,"ore":rule.ore_enabled,"mobs":rule.mobs_enabled,"players":rows},"  "))

func snapshot() -> Dictionary:
	var monsters := []
	for m in mobs: monsters.append([m.pos,m.hp,m.wind if not m.dead else 0.0])
	var ores := []
	for key in ore_keys: ores.append(maxf(0,model.resources[key]-now))
	return {"number":model.number,"duration":rule.finish_s,"break_time":break_left,"rounds":rule.rounds,
		"zone":model.zone(),"zone_start":rule.zone_start,"intermission":model.round_over and not model.ended,
		"results":model.results,"players":model.roster,"mobs":monsters,"ores":ores,"orbs":orbs,"time":now,"countdown":countdown,
		"hazards":combat.visuals(),"events":combat.events,"moons":combat.satellites,"winners":model.winners,"bots":bots}
