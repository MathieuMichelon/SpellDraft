extends SceneTree
const RoundModel = preload("res://ffa/round.gd")

func _init():
	var m = RoundModel.new()
	for i in 100:
		m.start(i)
		var used = {}
		for x in m.roster: used[x.slot] = true
		assert(used.size()==5)
		m.deaths({0:1})
		assert(m.roster[1].level==2 and m.roster[1].choices==1)
		assert(m.roster[0].dead and not m.harvest(0,"ore:0"))
	m.start(1)
	assert(m.harvest(0,"ore:0") and not m.harvest(1,"ore:0"))
	assert(m.harvest(0,"mob:0") and m.harvest(0,"mob:1"))
	assert(m.roster[0].choices==1)
	assert(not m.harvest(0,"core:0"))
	m.clock = 45
	assert(m.harvest(0,"core:0") and m.harvest(0,"ore:0"))
	assert(m.roster[0].choices==2 and m.roster[0].xp==50)
	m.start(2)
	for i in 5:
		for p in m.roster: p.hp = 80
		var batch = {0:4,1:4,2:4,3:4}
		m.deaths(batch)
		m.finish_if_needed(batch)
		if i<4: m.begin_round()
	assert(m.ended and m.winners==[4] and m.roster[4].kills==20)
	m.start(3)
	for p in m.roster: p.hp = 80
	m.grant(1,90)
	m.roster[1].growth=1
	m.grant(1,100)
	assert(m.roster[1].level==3 and m.roster[1].choices==2)
	m.clock = 119.9
	m.finish_if_needed({})
	assert(not m.round_over)
	m.clock = 120
	m.finish_if_needed({})
	assert(m.results.back().winners==[1])
	m.start(4)
	var tied = {0:1,1:0,2:0,3:0,4:0}
	m.deaths(tied)
	m.finish_if_needed(tied)
	assert(m.results.back().winners.size()==5)
	print("FFA OK | 100 graines, XP, rounds, égalités et chrono")
	quit()
