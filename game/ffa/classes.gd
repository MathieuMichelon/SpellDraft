extends RefCounted

# Les trois premiers choix de chaque liste constituent la suggestion de départ.
const LIST := [
	{"name":"Arcaniste","role":"Mage classique","spell":"onde","hp":120,"color":"72eedb",
	"talent":"Résonance","text":"Chaque troisième Faille libère deux fronts supplémentaires.",
	"pool":["onde_count","roche","area","onde_damage","foudre","power","haste","jump"]},
	{"name":"Guerrier","role":"Corps à corps","spell":"poing","hp":135,"color":"ff9367",
	"talent":"Soif de bataille","text":"Chaque coup de Gantelet réussi rend 5 PV, une fois par frappe.",
	"pool":["poing_range","nova","hp","poing_damage","aura","speed","defense","reserve"]},
	{"name":"Assassin","role":"Embuscade","spell":"aiguille","hp":100,"color":"d5a2ff",
	"talent":"Sortie de l’ombre","text":"Après une roulade, ton prochain Rayon lancé sous 2 s est critique.",
	"pool":["aiguille_haste","mine","roll","aiguille_damage","foudre","range","speed","reserve"]},
	{"name":"Bastion","role":"Tank","spell":"egide","hp":160,"color":"8ebdff",
	"talent":"Mur vivant","text":"Tu subis 10 % de dégâts en moins. Égide repousse tout autour de toi.",
	"pool":["egide_range","aura","defense","egide_damage","lune","hp","regen","magnet"]},
	{"name":"Rôdeur","role":"Tir à distance","spell":"disque","hp":115,"color":"b8ed83",
	"talent":"Tir de traverse","text":"Chaque Palet rebondit une fois de plus et gagne 30 % de dégâts après rebond.",
	"pool":["disque_count","lune","crit","disque_bounces","mine","range","speed","haste"]}
]

static func valid(index: int, picks: Array) -> bool:
	if index<0 or index>=LIST.size() or picks.size()!=3: return false
	var seen := {}
	for id in picks:
		if not id is String or id not in LIST[index].pool or seen.has(id): return false
		seen[id] = true
	return true

static func preset(index: int) -> Dictionary:
	return {"class_id":index,"picks":LIST[index].pool.slice(0,3)}

static func apply(draft, p, loadout) -> void:
	p.class_id = loadout.class_id
	var c = LIST[p.class_id]
	draft.setup(p,c.spell)
	p.base_hp = c.hp
	p.starting = loadout.picks.duplicate()
	for id in p.starting: draft.acquire(p,id)
	p.hp = p.base_hp+draft.stat(p,"hp")
