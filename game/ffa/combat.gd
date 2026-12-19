extends RefCounted

var model
var draft
var terrain
var targets := []
var hazards := []
var events := []
var satellites := []
var dt := 0.0
var now := 0.0

func _init(round_model, catalog, map, mobs) -> void:
	model = round_model
	draft = catalog
	terrain = map
	targets = model.roster + mobs

func begin(delta: float) -> void:
	dt = delta
	now = model.clock
	satellites.clear()
	events = events.filter(func(e): return e.until>now)

func flash(at: Vector2, kind: String, value, duration := 0.6) -> void:
	events.append({"pos":at,"kind":kind,"value":value,"until":now+duration,"duration":duration})

func nearby(p, reach: float, players_only := false) -> Array:
	var pool: Array = model.roster if players_only else targets
	var result := pool.filter(func(t): return t.id!=p.id and not t.dead and t.safe_until<=now and p.pos.distance_squared_to(t.pos)<=reach*reach)
	result.sort_custom(func(a,b):
		var x = p.pos.distance_squared_to(a.pos)
		var y = p.pos.distance_squared_to(b.pos)
		return a.id<b.id if x==y else x<y)
	return result

func spawn(p, id: String, at: Vector2, dir: Vector2, v: Dictionary, hits: Dictionary, wait: float, radius: float) -> Dictionary:
	var h := {"owner":p.id,"kind":id,"pos":at,"dir":dir,"params":v,"hits":hits,"wait":wait,
		"age":0.0,"r":radius,"scale":1.0,"traveled":0.0,"back":false,"bounced":false,"phase":{}}
	hazards.append(h)
	return h

func puddle(p, v) -> void:
	spawn(p,"mine",p.pos,Vector2.ZERO,v,{},v.arm,v.radius)

# Les runes et les ultimes utilisent les mêmes collisions et délais que les sorts.
func gain(p, amount: float) -> void:
	p.energy = minf(100,p.energy+amount*(1.6 if p.ranks.has("charge") else 1.0))

func charge(p, activating: bool, aim: Vector2) -> void:
	gain(p,dt*4.5)
	if p.ranks.has("fort") and now>=p.procs.get("fort",0.0):
		p.shield = 35.0
		p.procs.fort = now+9.0
	if not activating or p.energy<100 or p.dead or p.hp<=0: return
	p.ult_time = now
	p.energy = 0.0
	var factor = (1.0+draft.stat(p,"power")/100.0)*(1.25 if p.ranks.has("charge") else 1.0)
	var area = 1.0+draft.stat(p,"area")/100.0
	match p.class_id:
		0:
			var foes = nearby(p,19.0)
			var target = foes.front().pos if not foes.is_empty() else p.pos+aim*6
			var shared := {}
			for i in 5:
				var pos = target if i==0 else target+Vector2.from_angle(PI*i/2)*3.2
				var v = {"damage":32*factor,"evo":false}
				var h = spawn(p,"roche",pos,aim,v,{} if i==0 else shared,0.65+0.105*i,3.35*area)
				h.supernova = true
		1:
			for i in 3:
				var v = {"damage":23*factor,"angle":360,"evo":false}
				var h = spawn(p,"poing",p.pos,aim,v,{},0.23+i*0.42,4.35*area)
				h.supernova = true
		2:
			for i in 2:
				var hits := {}
				for j in 7:
					var v = {"damage":33*factor,"pierce":999,"windup":0.4+i*0.4,"width":1.45*area,"range":21.0,"evo":false}
					ray(p,p.pos,aim.rotated((j-3.25+0.5*i)*0.245),v,hits,false,true)
		3:
			for i in 3:
				var v = {"damage":17*factor,"speed":10.0,"slow":40,"evo":false,"push":0.3}
				var h = spawn(p,"nova",p.pos,aim,v,{},0.25+1.12*i,6.0*area)
				h.supernova = true
		4:
			for i in 3:
				var hits := {}
				for j in 8:
					var v = {"speed":17.0,"damage":19*factor,"evo":false}
					var h = spawn(p,"disque",p.pos,aim.rotated((j+i/3.0)*PI/4),v,hits,0.3*i,0.46*area)
					h.left = 2
					h.limit = 21.0
					h.supernova = true

func ray(p, at: Vector2, dir: Vector2, v, hits, critical: bool, powered: bool) -> void:
	var h := spawn(p,"aiguille",at,dir,v,hits,v.windup,v.width/2)
	h.ambush = critical
	h.supernova = powered
	h.length = terrain.trace(at,dir,v.range).distance

func blast(p, at: Vector2, damage: float, radius: float) -> void:
	var v = {"damage":damage,"speed":10.0,"evo":false}
	var h = spawn(p,"wave",at,Vector2.ZERO,v,{},0,radius)
	h.speed = v.speed

func on_impact(h,p,t) -> void:
	if p.ranks.has("blizzard"):
		t.slows.append([30,now+1.0])
	if p.ranks.has("chain") and p.procs.get("chain",0.0)<=now:
		var nearest = null
		var distance = 6.0
		for other in targets:
			if t.id==other.id or not valid(p,other): continue
			var d = other.pos.distance_to(t.pos)
			if d<distance:
				nearest = other
				distance = d
		if nearest!=null:
			p.procs.chain = now+0.7
			flash(t.pos,"arc",nearest.pos,0.28)
			hurt(nearest,roundi(14*armor(nearest)),p.id)
	if h.kind=="disque" and p.ranks.has("split") and not h.get("fragment",false) and not h.get("supernova",false):
		var hit_ids = {t.id:now}
		for i in 5:
			var shard := spawn(p,"disque",t.pos,h.dir.rotated(i*TAU/5),h.params,hit_ids,0,h.r*0.7)
			shard.scale = 0.5
			shard.fragment = true
			shard.left = 0
			shard.limit = 6.5

func cast(p, id: String, dir: Vector2) -> bool:
	var v = draft.params(p,id)
	var hits := {}
	var phase := {}
	if id==p.equipped[0]: p.strike = now
	if id=="onde" and p.ranks.has("comet"):
		var group = nearby(p,16)
		if not group.is_empty(): spawn(p,"roche",group.front().pos,dir,{"damage":12,"evo":false},{},0.68,1.9)
	if id=="poing" and p.ranks.has("sabre"):
		var slash = spawn(p,"onde",p.pos,dir,{"speed":14.0,"damage":v.damage*0.6,"evo":false},{},0,1.55)
		slash.limit = 10.0
	match id:
		"onde","disque":
			if id=="onde" and p.get("class_id",-1)==0:
				p.combo = (p.combo+1)%3
				if p.combo==0:
					v.count += 2
					flash(p.pos,"talent","Résonance",0.7)
			for i in int(v.count):
				var angle := deg_to_rad((i-(v.count-1)*0.5)*(24 if id=="onde" else 15))
				var h := spawn(p,id,p.pos,dir.rotated(angle),v,hits,0,v.get("radius",v.get("width",0)*0.5))
				h.phase = phase
				h.left = v.get("bounces",0)
				h.limit = v.range
		"aiguille":
			var ambush = p.get("ambush",0.0)>now
			if ambush: p.ambush = 0.0
			ray(p,p.pos,dir,v,hits,ambush,false)
			if p.ranks.has("trident"):
				for side in [-1,1]: ray(p,p.pos,dir.rotated(side*0.24),v,hits,ambush,false)
		"poing","egide","nova","aura":
			spawn(p,id,p.pos,dir,v,hits,v.windup,v.get("range",v.get("radius",0)))
		"mine":
			if p.y>0.04: return false
			puddle(p,v)
		"roche","foudre":
			var storm: bool = id=="foudre" and v.evo
			var global_hit: bool = storm and p.storm%3==2
			var enemies := nearby(p,200 if global_hit else v.range,global_hit)
			if enemies.is_empty():
				if not storm or nearby(p,200,true).is_empty(): return false
			if storm: p.storm += 1
			if id=="roche":
				var axis: Vector2 = p.pos.direction_to(enemies[0].pos).orthogonal()
				for i in int(v.count):
					var at: Vector2 = enemies[0].pos+axis*[0.0,3.5,-3.5,7.0][i]
					var h := spawn(p,id,at,dir,v,hits,v.delay,v.radius)
					h.phase = phase
			else:
				for t in enemies.slice(0,5 if global_hit else int(v.targets)):
					spawn(p,id,t.pos,dir,v,hits,1.3 if global_hit else v.delay,v.radius)
	p.cd[id] = maxf(v.interval,1.3 if id=="foudre" and v.evo and p.storm%3==0 else 0)
	return true

func roll_effects(p, before: float) -> void:
	if before>0 and p.roll==0 and p.get("class_id",-1)==2:
		if p.ranks.has("ghost"):
			var foes = nearby(p,16.0)
			if not foes.is_empty():
				var v = draft.params(p,"aiguille")
				var look = p.pos.direction_to(foes[0].pos)
				flash(p.pos,"ghost",look,v.windup+0.18)
				ray(p,p.pos,look,v,{},false,true)
		p.ambush = now+2
		flash(p.pos,"talent","Embuscade",0.55)
	if "mine" in p.evolved:
		if (before==0 and p.roll>0) or (before>0.17 and p.roll<=0.17) or (before>0 and p.roll==0):
			puddle(p,draft.params(p,"mine"))
	if before>0 and p.roll==0 and "nova" in p.evolved:
		var v = draft.params(p,"nova")
		v.push = 0.0
		var h := spawn(p,"nova",p.pos,Vector2.ZERO,v,{},0.45,3)
		h.scale = 0.5

func valid(p,t) -> bool:
	return p.id!=t.id and not t.dead and t.hp>0 and t.safe_until<=now

func low_roll(t) -> bool:
	return t.roll>0.051 and t.roll<0.289

func chest(t) -> bool:
	return t.y<=1.1 and not low_roll(t)

func contact(p,t) -> bool:
	return p.y<=t.y+(0.8 if low_roll(t) else 1.8) and t.y<=p.y+(0.8 if low_roll(p) else 1.8)

func hurt(t, amount: int, owner: int, crit := false) -> void:
	if t.id<5 and owner>=0:
		if t.duel==0: t.duel = t.level
		var source = model.roster[owner]
		if source.duel==0: source.duel = source.level
	if t.hp<=0: return
	if owner>=0:
		var caster = model.roster[owner]
		if now>=caster.procs.get("energy",0.0):
			gain(caster,7.0 if t.id<5 else 4.0)
			caster.procs.energy = now+0.18
	if t.id<5 and t.shield>0:
		var block = mini(amount,int(t.shield))
		t.shield -= block
		amount -= block
		flash(t.pos,"guard",block,0.3)
	t.hp = maxf(0,t.hp-amount)
	if t.id<5 and t.hp<=0 and t.ranks.has("phoenix") and not t.procs.has("phoenix"):
		t.procs.phoenix = true
		t.hp = 30
		blast(t,t.pos,26,5)
		flash(t.pos,"talent","Phénix",0.85)
	if t.hp<=0 and owner>=0:
		var killer = model.roster[owner]
		if killer.ranks.has("eruption"):
			spawn(killer,"roche",t.pos,Vector2.ZERO,{"damage":24,"evo":false},{},0.4,3.0)
	t.wounded = now
	if t.hp<=0: t.killer = owner
	if amount>0: flash(t.pos,"crit" if crit else "damage",amount)

func armor(t) -> float:
	if t.id>=5: return 1.0
	var tank = t.get("class_id",-1)==3
	var dome = tank and now-t.ult_time<4
	return (1.0-draft.stat(t,"defense")/100.0)*(0.9 if tank else 1.0)*(0.35 if dome else 1.0)

func hit(h,p,t) -> void:
	if h.hits.has(t.id) or not valid(p,t): return
	if h.back and now-h.outward.get(t.id,-1.0)<0.55: return
	var v = h.params
	if h.kind in ["mine","lune"]:
		var key = str(p.id)+h.kind
		if t.lock.get(key,0)>now: return
		t.lock[key] = now+(0.8 if h.kind=="mine" else 0.6)
	h.hits[t.id] = now
	var crit: bool = h.get("ambush",false) or (h.bounced and v.evo) or model.rng.randf()*100 < draft.stat(p,"crit")
	var raw: float = v.damage
	if h.kind=="disque" and h.bounced and p.get("class_id",-1)==4: raw *= 1.3
	if h.kind=="poing" and p.get("class_id",-1)==1 and h.hits.size()==1 and p.hp>0 and p.hp<p.max_hp:
		var healed = minf(5,p.max_hp-p.hp)
		p.hp += healed
		flash(p.pos,"talent","+%d PV" % ceili(healed),0.45)

	hurt(t,roundi(raw*h.scale*(1.75 if crit else 1.0)*armor(t)),p.id,crit)
	on_impact(h,p,t)
	if v.get("slow",0)>0:
		t.slows.append([v.slow,now+(0.7 if h.kind in ["mine","egide"] else 0.6)])
	if v.get("push",0)>0:
		t.pos = terrain.clamp_point(t.pos+h.pos.direction_to(t.pos)*v.push)
	if t.id<5 and p.hp>0 and p.leech<=now and draft.stat(p,"sustain")>0:
		p.hp = minf(p.max_hp,p.hp+draft.stat(p,"sustain"))
		p.leech = now+1.0

func satellite(p) -> void:
	var v = draft.params(p,"lune")
	p.orbit = fmod(p.orbit+TAU*dt/v.interval,TAU)
	var hits := {}
	for band in (2 if v.evo else 1):
		for i in int(v.count):
			var angle: float = i*TAU/v.count + (p.orbit if band==0 else -p.orbit)
			var pos: Vector2 = p.pos+Vector2.from_angle(angle)*(v.orbit if band==0 else 4.0)
			satellites.append([p.id,pos,v.radius])
			var h := {"kind":"lune","hits":hits,"params":v,"back":false,"bounced":false,"scale":1.0 if band==0 else 0.5}
			for t in targets:
				if valid(p,t) and chest(t) and t.pos.distance_to(pos)<=v.radius+0.38:
					hit(h,p,t)

func tick_spells(p, shoot: bool, aim: Vector2) -> void:
	for id in p.equipped:
		p.cd[id] = maxf(0,p.cd[id]-dt)
		if p.safe_until>now or p.cd[id]>0: continue
		if id=="lune": satellite(p)
		elif id!=p.equipped[0] or shoot: cast(p,id,aim)

# Distance de la cible au segment balayé pendant ce pas, dans le référentiel du tir.
func project(h,p) -> bool:
	var v = h.params
	var disc: bool = h.kind=="disque"
	var length := minf(v.speed*dt,h.limit-h.traveled)
	var contact_wall = terrain.trace(h.pos,h.dir,length,h.r if disc else 0)
	length = contact_wall.distance
	var end: Vector2 = h.pos+h.dir*length
	var first = null
	var near := INF
	for t in targets:
		if not valid(p,t): continue
		var a: Vector2 = t.prev-h.pos
		var b: Vector2 = t.pos-end
		if disc:
			if not chest(t): continue
			var delta := b-a
			var k := clampf(-a.dot(delta)/maxf(0.00001,delta.length_squared()),0,1)
			if (a+delta*k).length()<=h.r+0.38 and k<near:
				near = k
				first = t
		elif t.y<=0.65 and a.dot(h.dir)>=-0.18 and b.dot(h.dir)<=0.18 and absf(b.cross(h.dir))<=h.r:
			if terrain.trace(h.pos,h.pos.direction_to(t.pos),h.pos.distance_to(t.pos)).normal==Vector2.ZERO:
				hit(h,p,t)
	h.pos = end
	h.traveled += length
	if first!=null:
		hit(h,p,first)
		return false
	if contact_wall.normal!=Vector2.ZERO or h.traveled>=h.limit-0.001:
		if disc and h.left>0 and h.traveled<h.limit and contact_wall.normal!=Vector2.ZERO:
			h.dir = h.dir.bounce(contact_wall.normal)
			h.pos += h.dir*0.005
			h.bounced = true
			h.left -= 1
		elif not disc and v.evo and not h.back:
			h.back = true
			h.outward = h.hits
			h.hits = h.phase
			h.scale = 0.5
			h.limit = h.traveled
			h.traveled = 0.0
			h.dir = -h.dir
		else: return false
	return true

func resolve(h,p) -> bool:
	h.age += dt
	var v = h.params
	if h.kind in ["onde","disque"]:
		if h.age<h.wait: return true
		return project(h,p)
	if h.kind in ["poing","egide","aura","nova"]: h.pos = p.pos
	if h.age<h.wait: return true
	if h.kind=="aiguille":
		var pierce: int = int(v.pierce)+1
		var along := func(t): return (t.pos-h.pos).dot(h.dir)
		var ordered := targets.duplicate()
		ordered.sort_custom(func(a,b): return along.call(a)<along.call(b))
		for t in ordered:
			if valid(p,t) and chest(t) and along.call(t)>=0 and along.call(t)<=h.length and absf((t.pos-h.pos).cross(h.dir))<=h.r+0.38:
				hit(h,p,t)
				pierce -= 1
				if pierce==0: break
		flash(h.pos,"beam",h.pos+h.dir*h.length,0.2)
		return false
	if h.kind=="nova":
		h.kind = "wave"
		h.speed = v.speed
		h.age = 0.0
		h.wait = 0.0
		return true
	for t in targets:
		if not valid(p,t): continue
		var dist: float = t.pos.distance_to(h.pos)
		if h.kind=="wave":
			var before: float = t.prev.distance_to(h.pos)-maxf(0,h.age-dt)*h.speed
			if t.y<=0.65 and before>=-0.16 and dist<=minf(h.r,h.age*h.speed)+0.16:
				hit(h,p,t)
			continue
		if dist>h.r: continue
		match h.kind:
			"mine":
				if t.y>0.65: continue
			"poing","egide","aura":
				if not contact(p,t): continue
				if h.kind=="poing" and v.angle<360 and absf(h.dir.angle_to(t.pos-h.pos))>deg_to_rad(v.angle/2): continue
		hit(h,p,t)
	if h.kind=="mine": return h.age < v.duration+v.arm
	if h.kind=="wave": return h.age*h.speed<h.r
	flash(h.pos,h.kind,h.r,0.28)
	if h.kind=="egide" and p.ranks.has("quake"): blast(p,p.pos,v.damage*0.5,6.0)
	if h.kind=="roche" and v.evo:
		var wave := spawn(p,"wave",h.pos,h.dir,v,h.phase,0,5)
		wave.speed = 6.0
		wave.scale = 0.4
	return false

func advance() -> void:
	var pending := hazards
	hazards = []
	for h in pending:
		if resolve(h,model.roster[h.owner]): hazards.append(h)

func visuals() -> Array:
	var out := []
	for h in hazards:
		if h.kind=="disque" and h.age<h.wait: continue
		var charged = h.back or h.bounced or h.get("supernova",false) or h.get("ambush",false) or h.params.evo
		out.append([h.owner,h.kind,h.pos,h.dir,h.r,clampf(h.age/maxf(h.wait,0.01),0,1),
			h.get("length",h.params.get("angle",0)),h.age*h.get("speed",0),charged])
	return out
