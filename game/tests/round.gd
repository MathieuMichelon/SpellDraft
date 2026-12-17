extends SceneTree
const RoundModel = preload("res://ffa/round.gd")
func _init():
    var m = RoundModel.new()
    var draws = {}
    for i in range(100):
        m.start(i)
        var used = {}
        for x in m.roster: used[x.slot] = true
        assert(used.size()==5)
        m.deaths({0:1})
        assert(m.roster[1].level==2 and m.roster[1].choices==1)
        assert(m.tick(3.9).is_empty())
        assert(m.tick(.11)==[0])
        draws[m.roster[0].slot]=true
        m.deaths({0:1})
        assert(m.roster[0].lives==2)
    assert(draws.size()==5)
    m.start(1)
    assert(m.harvest(0,"ore:0") and not m.harvest(1,"ore:0"))
    assert(m.harvest(0,"mob:0") and m.harvest(0,"mob:1"))
    assert(m.roster[0].choices==1)
    assert(not m.harvest(0,"core:0"))
    m.tick(45)
    assert(m.harvest(0,"core:0") and m.harvest(0,"ore:0"))
    m.deaths({0:2,1:2})
    assert(m.tick(4,[0,1,2]).size()==2)
    assert(m.roster[0].slot!=m.roster[1].slot and m.roster[0].slot>=3)
    assert(m.roster[0].choices==2 and m.roster[0].xp==50)
    m.start(2)
    for i in range(3):
        m.deaths({0:4,1:4,2:4,3:4})
        m.tick(4)
        m.tick(3)
    assert(m.ended and m.winners==[4] and m.roster[4].kills==12)
    m.start(3)
    m.grant(1,90)
    m.roster[1].growth=1
    m.grant(1,100)
    assert(m.roster[1].level==3 and m.roster[1].choices==2)
    m.tick(600)
    assert(m.winners==[1])
    m.start(4)
    for p in m.roster: p.lives=1
    m.deaths({0:1,1:0,2:0,3:0,4:0})
    assert(m.ended and m.winners.size()==5)
    m.rule.ore_enabled=false
    m.start(5)
    assert(m.resources.size()==30)
    m.rule.ore_enabled=true
    m.rule.mobs_enabled=false
    m.start(6)
    assert(m.resources.size()==11)
    print("FFA OK | 100 graines, XP, vies, tirages, farm, egalites et chrono")
    quit()
