extends RefCounted

# Les trois premiers choix de chaque liste constituent la suggestion de départ.
const LIST := [
	{"name":"Arcaniste","role":"Mage classique","spell":"onde","hp":120,"color":"72eedb",
	"talent":"Résonance","text":"Chaque troisième Faille libère deux fronts supplémentaires.",
	"pool":["comet","roche","onde_count","prism","foudre","area","onde_damage","power"]},
	{"name":"Guerrier","role":"Corps à corps","spell":"poing","hp":135,"color":"ff9367",
	"talent":"Soif de bataille","text":"Chaque coup de Gantelet réussi rend 5 PV, une fois par frappe.",
	"pool":["sabre","nova","poing_range","spin","aura","hp","poing_damage","speed"]},
	{"name":"Assassin","role":"Embuscade","spell":"aiguille","hp":100,"color":"d5a2ff",
	"talent":"Sortie de l’ombre","text":"Après une roulade, ton prochain Rayon lancé sous 2 s est critique.",
	"pool":["trident","mine","aiguille_haste","ghost","foudre","roll","aiguille_damage","range"]},
	{"name":"Bastion","role":"Tank","spell":"egide","hp":160,"color":"8ebdff",
	"talent":"Mur vivant","text":"Tu subis 10 % de dégâts en moins. Égide repousse tout autour de toi.",
	"pool":["quake","aura","egide_range","fort","lune","defense","egide_damage","hp"]},
	{"name":"Rôdeur","role":"Tir à distance","spell":"disque","hp":115,"color":"b8ed83",
	"talent":"Tir de traverse","text":"Chaque Palet rebondit une fois de plus et gagne 30 % de dégâts après rebond.",
	"pool":["split","lune","disque_count","fan","mine","crit","disque_bounces","range"]}
]

const ULTIMATES := [
	["Cataclysme","Cinq météores frappent en croix sur ta cible la plus proche. Deux impacts possibles."],
	["Danse du feu","Trois grands balayages autour de toi en avançant. Approche-toi avant de frapper."],
	["Étoile noire","Deux éventails de rayons perforants décalés. Oriente le premier à la souris."],
	["Dôme polaire","Réduit les dégâts des attaques de 65 % pendant 4 s et émet trois vagues de glace."],
	["Ouragan","Trois spirales de huit palets rebondissants partent dans toutes les directions."]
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
