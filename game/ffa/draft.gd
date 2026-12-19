extends RefCounted

var data: Dictionary
var spells := {}
var cards := {}
var mains := []
var rng := RandomNumberGenerator.new()
var serial := 0

func _init(catalog: Dictionary, match_seed: int) -> void:
	data = catalog
	rng.seed = match_seed
	for rune in data.runes: cards[rune.id] = rune
	for stat in data.stats:
		cards[stat.id] = stat
	for spell in data.spells:
		spells[spell.id] = spell
		if spell.slot == "main":
			mains.append(spell.id)
		else:
			cards[spell.id] = spell
		for def in spell.cards:
			cards[def.id] = def

func setup(p, main: String) -> void:
	p.ranks = {}
	p.equipped = [main]
	p.offer = []
	p.token = 0
	p.rerolls = int(data.rerolls)
	p.queue = []
	p.promised = []
	p.picked = 0
	p.hp = data.starting_hp
	p.cd = {}
	p.cd[main] = 0.0
	p.storm = 0
	p.evolved = []
	p.strike = -10.0
	p.ult_time = -10.0
	p.energy = 60.0
	p.shield = 0.0
	p.procs = {}

func stat(p, id: String) -> float:
	return p.ranks.get(id,0)*cards[id].step

func level(p, id: String) -> int:
	var n := 1
	for card in spells[id].cards:
		n += p.ranks.get(card.id,0)
	return n

func params(p, id: String) -> Dictionary:
	var s = spells[id]
	var v: Dictionary = s.params.duplicate()
	v.damage = s.damage
	for card in s.cards:
		v[card.field] += card.step*p.ranks.get(card.id,0)
	v.evo = level(p,id) >= s.evolution.level and stat(p,s.evolution.stat)>0
	for key in ["radius","width"]:
		if key in v:
			v[key] *= 1+stat(p,"area")/100
	if id=="egide": v.range *= 1+stat(p,"area")/100
	if id=="disque" and p.get("class_id",-1)==4: v.bounces += 1
	if id=="onde" and p.ranks.has("prism"):
		v.count += 2
		v.width *= 1.3
	if id=="poing" and p.ranks.has("spin"):
		v.angle = 360
		v.range += 1
	if id=="disque" and p.ranks.has("fan"):
		v.bounces += 1
		v.count += 2
	if "range" in v:
		v.range *= 1+stat(p,"range")/100
	if v.evo:
		match id:
			"poing": v.damage += (p.get("base_hp",120)-120+stat(p,"hp"))*0.1
			"egide":
				v.damage += 2*p.ranks.get("defense",0)
				v.slow = 25
			"aura": v.damage += floor(stat(p,"defense")/5.0)
			"aiguille":
				v.range = 72.0
				v.windup = 1.0
				v.pierce = 999
	v.damage *= 1+stat(p,"power")/100
	v.interval = maxf(s.interval_s/(1+(v.haste+stat(p,"haste"))/100),v.get("windup",v.get("delay",0)))
	return v

func acquire(p, id: String) -> void:
	if spells.has(id):
		p.equipped.append(id)
		p.cd[id] = params(p,id).interval
	else:
		p.ranks[id] = p.ranks.get(id,0)+1
		if id == "hp": p.hp += cards.hp.step
		if id == "growth": p.growth = p.ranks[id]
	for spell in p.equipped:
		var prereq = spells[spell].evolution.stat
		if level(p,spell)>=5 and not p.promised.has(spell) and not p.ranks.has(prereq):
			p.queue.append(prereq)
			p.promised.append(spell)
		if params(p,spell).evo and not p.evolved.has(spell):
			p.evolved.append(spell)
			if spell=="foudre": p.storm = 0

func pick(pool: Array) -> String:
	return pool[rng.randi_range(0,pool.size()-1)]

func deal(p) -> void:
	var local := []
	var general := []
	var fresh := []
	for id in p.equipped:
		for card in spells[id].cards:
			if p.ranks.get(card.id,0)<card.max_rank: local.append(card.id)
	for card in data.stats:
		if p.ranks.get(card.id,0)>=card.max_rank or (card.id=="growth" and p.level>18): continue
		if card.requires_any.is_empty() or card.requires_any.any(func(id): return id in p.equipped):
			general.append(card.id)
	if p.equipped.size()<=data.auto_slots:
		for id in spells:
			if spells[id].slot=="auto" and id not in p.equipped: fresh.append(id)
	while not p.queue.is_empty() and not p.queue[0] in general:
		p.queue.pop_front()
	var offer := []
	if not local.is_empty():
		offer.append(pick(local))
		local.erase(offer.back())
	if not general.is_empty():
		offer.append(pick(general) if p.queue.is_empty() else p.queue.front())
		general.erase(offer.back())
	if not fresh.is_empty() and (p.picked==0 or rng.randf()<0.5):
		offer.append(pick(fresh))
		fresh.erase(offer.back())
	elif not (local+general).is_empty():
		offer.append(pick(local+general))
		local.erase(offer.back())
		general.erase(offer.back())
	# Une rune accessible dès le premier niveau, puis un choix sur deux.
	if p.picked%2==0 and p.has("class_id"):
		var rare := []
		for rune in data.runes:
			if int(rune.role) in [-1,p.class_id] and not p.ranks.has(rune.id): rare.append(rune.id)
		if not rare.is_empty():
			if offer.size()>=3 and stat(p,"luck")==0:
				if p.queue.is_empty(): offer.remove_at(1)
				else: offer.remove_at(0)
			offer.append(pick(rare))
	var remaining = local+general+fresh
	while offer.size()<3+int(stat(p,"luck")) and not remaining.is_empty():
		offer.append(remaining.pop_at(rng.randi_range(0,remaining.size()-1)))
	for i in range(offer.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var temp = offer[i]
		offer[i] = offer[j]
		offer[j] = temp
	serial += 1
	p.token = serial
	p.offer = offer

func submit(p, token: int, id: String) -> bool:
	if p.choices<=0 or p.token!=token or p.offer.is_empty(): return false
	if id=="reroll" and p.rerolls>0:
		p.rerolls -= 1
		deal(p)
		return true
	if not id in p.offer: return false
	if not p.queue.is_empty(): p.queue.pop_front()
	acquire(p,id)
	p.choices -= 1
	p.picked += 1
	p.offer = []
	if p.choices>0: deal(p)
	return true
