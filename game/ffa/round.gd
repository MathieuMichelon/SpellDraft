extends RefCounted
# Logique de manche à exécuter côté hôte. Les indices vont de 0 à 4.
var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://SpellDraft_V21.json"))
var rule: Dictionary = config.match_rules
var roster: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var clock := 0.0
var winners: Array = []
var ended := false
var resources := {}

func start(match_seed:int) -> void:
    rng.seed = match_seed
    clock = 0
    ended = false
    winners.clear()
    roster.clear()
    resources.clear()
    var free := [0,1,2,3,4]
    for i in range(5):
        var slot = free.pop_at(rng.randi_range(0, free.size()-1))
        roster.append(dict_for(slot))
    if rule.ore_enabled:
        for i in range(10): resources["ore:"+str(i)] = 0.0
        resources["core:0"] = float(rule.core_first_s)
    if rule.mobs_enabled:
        for i in range(30): resources["mob:"+str(i)] = 0.0

func dict_for(slot:int) -> Dictionary:
    return {"slot":slot, "lives":int(rule.lives), "dead":false, "respawn_at":0.0,
        "safe_until":0.0, "level":1, "xp":0.0, "total":0.0, "choices":0,
        "kills":0, "growth":0}

func grant(id:int, amount:float) -> void:
    if ended or id < 0 or id >= roster.size(): return
    var p := roster[id]
    if p.lives == 0: return
    # Arrondir en centièmes avant le cumul pour départager les égalités sans dérive.
    var value:float = round(amount * (100.0 + 10.0 * p.growth)) / 100.0
    p.total = round((p.total + value) * 100.0) / 100.0
    if p.level >= config.level_cap: return
    p.xp = round((p.xp + value) * 100.0) / 100.0
    while p.xp >= rule.level_xp and p.level < config.level_cap:
        p.xp -= rule.level_xp
        p.level += 1
        p.choices += 1
    if p.level == config.level_cap: p.xp = 0

# Appeler après validation spatiale et temporelle de l'action par l'hôte.
func harvest(id:int, key:String, deferred_credit := false) -> bool:
    if ended or roster[id].dead or not resources.has(key) or clock < resources[key]: return false
    var kind := key.get_slice(":",0)
    resources[key] = clock + (rule.core_respawn_s if kind == "core" else rule.farm_respawn_s)
    if kind != "mob": roster[id].safe_until = clock
    if not deferred_credit: grant(id,rule[kind+"_xp"])
    return true

# Un lot de morts par pas de simulation : dictionnaire victime -> auteur, -1 pour le décor ou un monstre.
func deaths(batch:Dictionary) -> void:
    if ended: return
    var valid := []
    for id in batch:
        if not roster[id].dead and clock >= roster[id].safe_until: valid.append(id)
    for id in valid:
        var k:int = batch[id]
        if k >= 0 and k < roster.size() and k != id and not roster[k].dead:
            roster[k].kills += 1
            grant(k,rule.kill_xp)
    for id in valid:
        var p := roster[id]
        p.lives -= 1
        p.dead = true
        p.respawn_at = clock + rule.respawn_s if p.lives > 0 else -1
    var remaining := []
    for i in range(5):
        if roster[i].lives > 0: remaining.append(i)
    if remaining.size() <= 1:
        ended = true
        winners = remaining if not remaining.is_empty() else valid.duplicate()

func tick(dt:float, blocked:Array = [], check_time := true) -> Array:
    var returned := []
    if ended: return returned
    clock += dt
    if check_time and clock >= rule.finish_s:
        var best := [-1,-1,-1]
        for i in range(5):
            var p := roster[i]
            var score := [p.lives,p.kills,p.total]
            if score > best:
                best = score
                winners = [i]
            elif score == best: winners.append(i)
        ended = true
        return returned
    var free := [0,1,2,3,4]
    for index in blocked: free.erase(index)
    for i in range(5):
        var p := roster[i]
        if p.dead and p.lives > 0 and clock >= p.respawn_at and not free.is_empty():
            p.slot = free.pop_at(rng.randi_range(0,free.size()-1))
            p.dead = false
            p.safe_until = clock + rule.shield_s
            returned.append(i)
    return returned
