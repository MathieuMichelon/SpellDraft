extends SceneTree

const Round = preload("res://ffa/round.gd")
const Draft = preload("res://ffa/draft.gd")
const Terrain = preload("res://ffa/terrain.gd")
const Combat = preload("res://ffa/combat.gd")
var model = Round.new()
var draft = Draft.new(model.config,41)
var map = Terrain.new(model.config.arena)
var combat
var a
var b
var failures := 0

func expect(ok: bool, msg: String) -> void:
	if not ok:
		push_error(msg)
		failures += 1
	else: print("OK  ",msg)

func prepare(id: String, pos: Vector2) -> void:
	model.start(41)
	for i in 5:
		var p = model.roster[i]
		draft.setup(p,id if i==0 and id in draft.mains else "onde")
		p.merge({"id":i,"pos":Vector2.ZERO,"prev":Vector2.ZERO,"roll":0.0,"y":0.0,"lock":{},"slows":[],
			"wounded":-10,"leech":0,"max_hp":120,"duel":0,"orbit":0.0})
		p.dead = i>1
	a = model.roster[0]
	b = model.roster[1]
	b.pos = pos
	b.prev = pos
	if not id in draft.mains: draft.acquire(a,id)
	combat = Combat.new(model,draft,map,[])

func advance(n: int) -> void:
	for i in n:
		model.clock += 1.0/60
		combat.begin(1.0/60)
		combat.advance()

func _init() -> void:
	prepare("onde",Vector2(4,0))
	for id in ["area","onde_count","onde_count","onde_width","onde_damage","onde_damage"]: draft.acquire(a,id)
	combat.cast(a,"onde",Vector2.RIGHT)
	advance(150)
	expect(b.hp==90,"Faille : une touche par phase, retour à 50 %")
	prepare("onde",Vector2(3,0))
	b.y = 0.8
	combat.cast(a,"onde",Vector2.RIGHT)
	advance(50)
	expect(b.hp==120,"Le saut évite la crête")
	prepare("poing",Vector2(2,0))
	combat.cast(a,"poing",Vector2.RIGHT)
	advance(12)
	expect(b.hp==106,"Gantelet")
	prepare("disque",Vector2(3,0))
	b.roll = 0.15
	combat.cast(a,"disque",Vector2.RIGHT)
	advance(24)
	expect(b.hp==120,"Roulade sous le palet")
	prepare("disque",Vector2(0,6))
	combat.cast(a,"disque",Vector2.DOWN)
	advance(30)
	expect(b.hp==109,"Palet")
	prepare("aiguille",Vector2(0,-20))
	combat.cast(a,"aiguille",Vector2.UP)
	advance(60)
	expect(b.hp==120,"Le pilier bloque le rayon")
	prepare("aiguille",Vector2(0,8))
	combat.cast(a,"aiguille",Vector2.DOWN)
	advance(40)
	expect(b.hp==100,"Rayon à la fin de la visée")
	prepare("roche",Vector2(5,0))
	for id in ["power","roche_count","roche_count","roche_count","roche_damage","roche_damage"]: draft.acquire(a,id)
	combat.cast(a,"roche",Vector2.RIGHT)
	advance(120)
	expect(b.hp==75,"Météore et Éruption : 32 + 13, sans doublons")
	prepare("foudre",Vector2(32,0))
	for id in ["haste","foudre_damage","foudre_damage","foudre_damage","foudre_damage","foudre_damage"]: draft.acquire(a,id)
	for i in 3: combat.cast(a,"foudre",Vector2.RIGHT)
	expect(combat.hazards.size()==1,"Orage hors champ au troisième lancement")
	b.pos += Vector2.DOWN*3
	advance(82)
	expect(b.hp==120,"Orage esquivé")
	prepare("aura",Vector2(6,0))
	combat.cast(a,"aura",Vector2.RIGHT)
	a.pos = Vector2(5,0)
	advance(19)
	expect(b.hp==115,"Aura mobile")
	prepare("mine",Vector2(0,1))
	combat.cast(a,"mine",Vector2.RIGHT)
	combat.cast(a,"mine",Vector2.RIGHT)
	advance(60)
	expect(b.hp==110,"Délai commun des flaques")
	prepare("lune",Vector2(2.4,0))
	combat.begin(1.0/60)
	combat.satellite(a)
	combat.satellite(a)
	expect(b.hp==111,"Satellite sans double touche")
	prepare("nova",Vector2(2,0))
	combat.cast(a,"nova",Vector2.RIGHT)
	advance(75)
	expect(b.hp==105 and is_equal_approx(b.pos.x,2.5),"Nova et recul")
	prepare("onde",Vector2(4,0))
	a.class_id = 0
	a.combo = 0
	for i in 3: combat.cast(a,"onde",Vector2.RIGHT)
	expect(combat.hazards.size()==5,"Résonance")
	prepare("poing",Vector2(1,0))
	a.class_id = 1
	a.hp = 90
	combat.cast(a,"poing",Vector2.RIGHT)
	advance(40)
	expect(a.hp==95,"Soif de bataille")
	prepare("aiguille",Vector2(0,8))
	a.class_id = 2
	combat.roll_effects(a,0.1)
	combat.cast(a,"aiguille",Vector2.DOWN)
	advance(40)
	expect(b.hp==85 and a.ambush==0,"Sortie de l’ombre")
	prepare("egide",Vector2(-1,0))
	a.class_id = 3
	combat.cast(a,"egide",Vector2.RIGHT)
	advance(40)
	expect(b.hp<120 and b.pos.x < -1 and is_equal_approx(combat.armor(a),0.9),"Mur vivant")
	prepare("disque",Vector2(0,6))
	a.class_id = 4
	combat.cast(a,"disque",Vector2.DOWN)
	expect(combat.hazards[0].left==draft.spells.disque.params.bounces+1,"Ricochet du rôdeur")
	combat.hazards[0].bounced = true
	advance(30)
	expect(b.hp==106,"Dégâts après rebond")
	quit(1 if failures>0 else 0)
