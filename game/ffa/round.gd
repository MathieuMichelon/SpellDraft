extends RefCounted

var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://SpellDraft_V4.json"))
var rule: Dictionary = config.match_rules
var roster: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var clock := 0.0
var winners := []
var ended := false
var resources := {}
var number := 0
var results := []
var round_over := false

func start(match_seed: int) -> void:
	rng.seed = match_seed
	number = 0
	results.clear()
	winners.clear()
	ended = false
	roster.clear()
	for i in 5:
		roster.append({"id":i,"level":1,"xp":0.0,"total":0.0,"choices":0,"kills":0,
			"growth":0,"wins":0,"spectated":0.0,"pvp":0.0,"duel":0})
	begin_round()

func begin_round() -> void:
	number += 1
	clock = 0
	round_over = false
	var free := [0,1,2,3,4]
	for p in roster:
		p.slot = free.pop_at(rng.randi_range(0,free.size()-1))
		p.dead = false
		p.safe_until = 0.0
		p.ready = false
		p.round_kills = 0
		p.round_start_xp = p.total
		p.spectator = -1.0
	resources.clear()
	if rule.ore_enabled:
		for i in 10: resources["ore:"+str(i)] = 0.0
		resources["core:0"] = float(rule.core_first_s)
	if rule.mobs_enabled:
		for i in 30: resources["mob:"+str(i)] = 0.0

func grant(id: int, amount: float) -> void:
	if ended or round_over or id<0 or id>=roster.size(): return
	var p := roster[id]
	if p.dead: return
	var value: float = round(amount*(100.0+10.0*p.growth))/100.0
	p.total = round((p.total+value)*100.0)/100.0
	if p.level>=config.level_cap: return
	p.xp = round((p.xp+value)*100.0)/100.0
	while p.xp>=rule.level_xp and p.level<config.level_cap:
		p.xp -= rule.level_xp
		p.level += 1
		p.choices += 1
	if p.level==config.level_cap: p.xp = 0

func harvest(id: int, key: String, deferred_credit := false) -> bool:
	if ended or round_over or roster[id].dead or not resources.has(key) or clock<resources[key]: return false
	var kind := key.get_slice(":",0)
	resources[key] = clock+(rule.core_respawn_s if kind=="core" else rule.farm_respawn_s)
	if not deferred_credit: grant(id,rule[kind+"_xp"])
	return true

func deaths(batch: Dictionary) -> void:
	if round_over: return
	for id in batch:
		var k: int = batch[id]
		if not roster[id].dead and k>=0 and k<5 and k!=id and not roster[k].dead:
			var p := roster[k]
			p.kills += 1
			p.round_kills += 1
			var before = p.total
			grant(k,rule.kill_xp)
			p.pvp += p.total-before
	for id in batch:
		roster[id].dead = true
		roster[id].spectator = clock

func zone() -> float:
	var t := clampf((clock-rule.zone_start)/(rule.zone_end-rule.zone_start),0,1)
	return lerpf(48.0,1.0,t)

func best(players: Array, overall: bool) -> Array:
	var highest := []
	var leaders := []
	for p in players:
		var score = [p.wins,p.kills,p.total] if overall else [p.hp,p.round_kills,p.total-p.round_start_xp]
		if highest.is_empty() or score>highest:
			highest = score
			leaders = [p.id]
		elif score==highest: leaders.append(p.id)
	return leaders

func finish_if_needed(batch: Dictionary) -> void:
	if round_over: return
	var alive = roster.filter(func(p): return not p.dead)
	if alive.size()>1 and clock<rule.finish_s: return
	var leaders = batch.keys() if alive.is_empty() else best(alive,false)
	for i in leaders: roster[i].wins += 1
	for p in roster:
		if p.dead: p.spectated += clock-p.spectator
	results.append({"winners":leaders,"duration":clock})
	round_over = true
	if number>=rule.rounds:
		ended = true
		winners = best(roster,true)
