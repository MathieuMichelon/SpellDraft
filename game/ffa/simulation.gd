extends RefCounted

const Round = preload("res://ffa/round.gd")
const Draft = preload("res://ffa/draft.gd")
const Terrain = preload("res://ffa/terrain.gd")
const Combat = preload("res://ffa/combat.gd")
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

func _init(nodes: Array, mains: Array, robots: Array, ores: bool, monsters: bool, match_seed: int) -> void:
	bodies = nodes
	bots = robots
	rule.ore_enabled = ores
	rule.mobs_enabled = monsters
	model.start(match_seed)
	draft = Draft.new(model.config,match_seed+17)
	countdown = rule.countdown_s
	for i in 5:
		var p = model.roster[i]
		p.merge({"id":i,"first_choice":-1.0,"duel":0,"pvp":0.0,"spectator":-1.0,"early":0,"returned":-100.0})
		draft.setup(p,mains[i])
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
	return {"move":Vector2.ZERO,"aim":Vector2.UP,"shoot":false,"walk":false,"mine":false,"jump":false,"roll":false}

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
	p.max_hp = model.config.starting_hp+draft.stat(p,"hp")
	p.hp = p.max_hp
	p.slows = []
	p.lock = {}
	p.wounded = -10.0
	p.leech = 0.0
	p.mining = -1
	p.progress = 0.0
	p.orbit = 0.0
	p.storm = 0
	p.killer = -1
	body.position = Vector3(p.pos.x,0,p.pos.y)
	body.facing = Vector3(p.face.x,0,p.face.y)
	body.visible = true
	body.pivot.rotation.y = atan2(p.face.x,p.face.y)
	if now>0:
		p.returned = now
		for spell in p.equipped: p.cd[spell] = 0.0 if spell=="lune" else draft.params(p,spell).interval

func choose(i: int, token: int, id: String) -> bool:
	if model.ended or i<0 or i>=5: return false
	var p = model.roster[i]
	var before = p.evolved.size()
	if not draft.submit(p,token,id): return false
	p.max_hp = model.config.starting_hp+draft.stat(p,"hp")
	if p.evolved.size()>before:
		combat.flash(p.pos,"evolution",draft.spells[p.evolved.back()].evolution.name,1.8)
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
	if not p.offer.is_empty():
		var pick = draft.pick(p.offer)
		for id in p.offer:
			if id in draft.spells: pick = id
		choose(p.id,p.token,pick)
	var foes = combat.nearby(p,180,true)
	var goal = Vector2.ZERO if foes.is_empty() else foes.front().pos
	var near = combat.nearby(p,14.0)
	var hunt = now>95 or p.level>=6 or not foes.is_empty() and p.pos.distance_to(goal)<11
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
	if hunt and not foes.is_empty() and p.pos.distance_to(foes[0].pos)<13: target = foes[0]
	cmd.move = terrain.steer(p.pos,goal)
	if target!=null:
		var dist = p.pos.distance_to(target.pos)
		var aim = p.pos.direction_to(target.pos)
		var reach = draft.params(p,p.equipped[0]).range
		if dist<reach:
			cmd.aim = aim.rotated(sin(now*2+p.id)*0.065)
			cmd.shoot = true
			if dist<minf(6,reach*0.82):
				cmd.move = aim.orthogonal()*signf(sin(now+p.id))
			if dist<3 and reach>6: cmd.move = -aim
		if dist<3.0 and model.rng.randf()<0.008: cmd.jump = true
		if dist>7 and model.rng.randf()<0.004: cmd.roll = true
	if cmd.mine: cmd.move = Vector2.ZERO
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
	var direction = Vector3(cmd.move.x,0,cmd.move.y)
	body.step(delta,direction,cmd.walk)
	p.prev = p.pos
	p.pos = Vector2(body.position.x,body.position.z)
	p.y = body.position.y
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
			controls[p.id] = neutral()
			p.mining = -1
			p.progress = 0.0
			p.slows.clear()
			p.lock.clear()
			bodies[p.id].visible = false
			if now-p.returned<=10: p.early += 1
			if p.lives==1: p.spectator = now
	collect()
	if not batch.is_empty():
		for source in batch.values():
			if source>=0:
				var killer = model.roster[source]
				var value = rule.kill_xp*(1.0+0.1*killer.growth)
				killer.pvp += value
				combat.flash(killer.pos,"xp",value,1)
		model.deaths(batch)
		combat.hazards = combat.hazards.filter(func(h): return not batch.has(h.owner))
		combat.satellites = combat.satellites.filter(func(s): return not batch.has(s[0]))
	for p in model.roster:
		if p.choices>0 and p.offer.is_empty():
			if p.first_choice<0: p.first_choice = now
			draft.deal(p)

func tick(delta: float) -> void:
	if model.ended: return
	if countdown>0:
		countdown = maxf(0,countdown-delta)
		return
	var blocked := []
	for p in model.roster:
		if p.dead: continue
		for i in 5:
			if p.pos.distance_to(terrain.spawns[i])<1.6: blocked.append(i)
	var returned = model.tick(delta,blocked,false)
	now = model.clock
	combat.begin(delta)
	for i in returned: revive(model.roster[i])
	for p in model.roster:
		if not p.dead: move_player(p,delta)
	for m in mobs: move_monster(m,delta)
	for p in model.roster:
		if not p.dead:
			combat.tick_spells(p,controls[p.id].shoot,controls[p.id].aim)
	combat.advance()
	settle(delta)
	if now>=rule.finish_s and not model.ended: model.tick(0)
	if model.ended and not finished:
		finished = true
		report()

func report() -> void:
	var rows := []
	for p in model.roster:
		rows.append({"mage":p.id+1,"bot":bots[p.id],"kills":p.kills,"xp":p.total,"level":p.level,
			"first_choice_s":p.first_choice,"first_duel_level":p.duel,"pvp_share":p.pvp/maxf(p.total,1),
			"spectator_s":maxf(0,now-p.spectator) if p.spectator>=0 else 0,"early_deaths":p.early})
	var file = FileAccess.open(report_path,FileAccess.WRITE)
	if file: file.store_string(JSON.stringify({"duration":now,"ore":rule.ore_enabled,"mobs":rule.mobs_enabled,"players":rows},"  "))

func snapshot() -> Dictionary:
	var monsters := []
	for m in mobs: monsters.append([m.pos,m.hp,m.wind if not m.dead else 0.0])
	var ores := []
	for key in ore_keys: ores.append(maxf(0,model.resources[key]-now))
	return {"players":model.roster,"mobs":monsters,"ores":ores,"orbs":orbs,"time":now,"countdown":countdown,
		"hazards":combat.visuals(),"events":combat.events,"moons":combat.satellites,"winners":model.winners,"bots":bots}
